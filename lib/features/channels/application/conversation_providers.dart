import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/utils/app_log.dart';
import '../../auth/application/auth_controller.dart';
import '../../messages/data/message_api.dart';
import '../../messages/data/message_cache.dart';
import '../../messages/application/read_index_provider.dart';
import '../../messages/domain/message_models.dart';
import '../../messages/domain/history_reconciliation.dart';

part 'conversation_providers.g.dart';

// ---------------------------------------------------------------------------
// ConversationKey — discriminated union for channel vs DM
// ---------------------------------------------------------------------------

sealed class ConversationKey {
  const ConversationKey();
}

class GroupConversationKey extends ConversationKey {
  const GroupConversationKey(this.gid);
  final int gid;

  @override
  bool operator ==(Object other) =>
      other is GroupConversationKey && other.gid == gid;

  @override
  int get hashCode => Object.hash('group', gid);
}

class UserConversationKey extends ConversationKey {
  const UserConversationKey(this.uid);
  final int uid;

  @override
  bool operator ==(Object other) =>
      other is UserConversationKey && other.uid == uid;

  @override
  int get hashCode => Object.hash('user', uid);
}

// ---------------------------------------------------------------------------
// ConversationItem — unified channel/DM representation for the list
// ---------------------------------------------------------------------------

class ConversationItem {
  const ConversationItem({
    required this.key,
    required this.name,
    required this.isChannel,
    this.lastMid,
    this.lastAt,
    this.lastPreview,
    this.lastFromUid,
  });

  final ConversationKey key;
  final String name;
  final bool isChannel;

  /// mid of the most recent message in this conversation (null if none).
  final int? lastMid;

  /// `created_at` (unix ms) of the most recent message.
  final int? lastAt;

  /// Short preview text derived from the latest message.
  final String? lastPreview;

  /// Sender uid of the latest message.
  final int? lastFromUid;

  ConversationItem copyWith({
    int? lastMid,
    int? lastAt,
    String? lastPreview,
    int? lastFromUid,
  }) =>
      ConversationItem(
        key: key,
        name: name,
        isChannel: isChannel,
        lastMid: lastMid ?? this.lastMid,
        lastAt: lastAt ?? this.lastAt,
        lastPreview: lastPreview ?? this.lastPreview,
        lastFromUid: lastFromUid ?? this.lastFromUid,
      );

  Map<String, dynamic> toJson() {
    return {
      'kind': key is GroupConversationKey ? 'group' : 'user',
      'id': key is GroupConversationKey
          ? (key as GroupConversationKey).gid
          : (key as UserConversationKey).uid,
      'name': name,
      'isChannel': isChannel,
      'lastMid': lastMid,
      'lastAt': lastAt,
      'lastPreview': lastPreview,
      'lastFromUid': lastFromUid,
    };
  }

  static ConversationItem? fromJson(Map<String, dynamic> j) {
    final kind = j['kind'] as String?;
    final id = (j['id'] as num?)?.toInt();
    if (kind == null || id == null) return null;
    final ConversationKey key =
        kind == 'group' ? GroupConversationKey(id) : UserConversationKey(id);
    return ConversationItem(
      key: key,
      name: j['name'] as String? ?? 'Unknown',
      isChannel: j['isChannel'] as bool? ?? (kind == 'group'),
      lastMid: (j['lastMid'] as num?)?.toInt(),
      lastAt: (j['lastAt'] as num?)?.toInt(),
      lastPreview: j['lastPreview'] as String?,
      lastFromUid: (j['lastFromUid'] as num?)?.toInt(),
    );
  }
}

// ---------------------------------------------------------------------------
// GroupInfo / UserInfo — minimal JSON shapes for list endpoints
// ---------------------------------------------------------------------------

class _GroupInfo {
  const _GroupInfo({required this.gid, required this.name});
  final int gid;
  final String name;

  factory _GroupInfo.fromJson(Map<String, dynamic> j) => _GroupInfo(
        gid: (j['gid'] as num).toInt(),
        name: j['name'] as String? ?? 'Unnamed',
      );
}

class _UserInfo {
  const _UserInfo({required this.uid, required this.name});
  final int uid;
  final String name;

  factory _UserInfo.fromJson(Map<String, dynamic> j) => _UserInfo(
        uid: (j['uid'] as num).toInt(),
        name: j['name'] as String? ?? 'Unknown',
      );
}

// ---------------------------------------------------------------------------
// Preview helper — convert a ChatMessage into a 1-line preview string
// ---------------------------------------------------------------------------

String _previewFor(ChatMessage msg) {
  // Reactions (like/edit/delete sidecars) are never displayable on their own.
  // They should never reach here after enrichment filters them out, but guard
  // anyway so a stray one can't surface as "[Reaction]" in the list.
  if (msg.detail is ReactionMessageDetail) return '';

  // Use displayContent/displayContentType so an edited message previews with
  // its EDITED text, matching exactly what the chat body renders (which also
  // reads these getters). Reading raw detail.content would desync the preview
  // from the detail screen after an edit.
  final ct = msg.displayContentType;
  if (ct == 'text/plain' || ct == 'text/markdown') {
    return msg.displayContent.replaceAll('\n', ' ').trim();
  }
  if (ct == 'vocechat/file') return '[File]';
  if (ct == 'vocechat/audio') return '[Voice]';
  if (ct == 'vocechat/archive') return '[Archive]';
  if (ct.startsWith('image/')) return '[Image]';
  return '[${ct.split('/').last}]';
}

// ---------------------------------------------------------------------------
// conversationsRefreshing — surface a "refresh in flight" boolean to the UI
// so it can show the translucent loading capsule over cached data.
// ---------------------------------------------------------------------------

@Riverpod(keepAlive: true)
class ConversationsRefreshing extends _$ConversationsRefreshing {
  @override
  bool build() => false;

  // ignore: use_setters_to_change_properties
  void set(bool value) => state = value;
}

// ---------------------------------------------------------------------------
// Conversations notifier — exposes the chat list and lets SSE patch it.
//
// Cold-start sequence:
//   1. Read cached snapshot from MessageCache (single sqlite query).
//      → emit immediately so the UI paints with no spinner.
//   2. Kick a background refresh that hits /api/group, /api/user, and
//      per-conversation history. When it returns we overlay the new state
//      and persist it. Errors leave the cached snapshot in place.
// ---------------------------------------------------------------------------

@Riverpod(keepAlive: true)
class Conversations extends _$Conversations {
  MessageCache? _cache;
  int _generation = 0;

  /// Pending SSE-driven patches keyed by conversation. We coalesce bursts
  /// (e.g. SSE replay on reconnect) into a single state update per frame
  /// so the chat list doesn't rebuild dozens of times in one tick.
  final Map<ConversationKey, ChatMessage> _pendingPatches = {};
  bool _patchScheduled = false;

  /// Single-flight guard: pull-to-refresh, SSE "unknown conversation"
  /// triggers, and delete echoes can all request a refresh in the same
  /// window. Running them concurrently multiplies the getHistory fan-out
  /// and makes the refreshing flag flap; instead everyone shares one run.
  Future<void>? _refreshInFlight;

  // A roster request started before channel creation must not remove the new
  // local entry when its older snapshot arrives.
  int _rosterRevision = 0;

  /// Conversation keys that arrived via SSE but were NOT present in the
  /// roster even after a refresh. Without this set, every further message
  /// from such a conversation retriggers a full refresh — an endless
  /// refresh loop that keeps the "updating" capsule on screen forever.
  final Set<ConversationKey> _unresolvedRosterKeys = {};

  @override
  Future<List<ConversationItem>> build() async {
    final generation = ++_generation;
    _refreshInFlight = null;
    _pendingPatches.clear();
    _persistTimer?.cancel();
    ref.onDispose(() {
      ++_generation;
      _persistTimer?.cancel();
      _pendingPersistItems = null;
      _pendingPersistCache = null;
    });
    // This notifier can be rebuilt mid-refresh (server switch invalidates
    // messageCacheProvider; "clear cache" invalidates us directly). The old
    // instance's `finally` can no longer touch providers through its dead
    // ref, which would leave the refreshing flag latched to `true` — the
    // "stuck updating capsule" bug. Reset it as the new instance spins up.
    // Deferred to a microtask because mutating another provider synchronously
    // inside build() is not allowed.
    Future.microtask(() => _setRefreshing(false));
    bootLog('20 Conversations.build: await messageCacheProvider');
    final cache = await ref.watch(messageCacheProvider.future);
    if (generation != _generation) return const [];
    _cache = cache;

    // Step 1: paint from disk.
    bootLog('21 Conversations.build: readConversations from disk');
    final cachedRaw = await cache.readConversations();
    if (generation != _generation) return const [];
    List<ConversationItem>? cached;
    if (cachedRaw != null && cachedRaw.isNotEmpty) {
      cached = cachedRaw
          .map(ConversationItem.fromJson)
          .whereType<ConversationItem>()
          .toList();
    }

    if (cached != null && cached.isNotEmpty) {
      bootLog(
          '22 Conversations.build: returning ${cached.length} cached items');
      // Schedule refresh, return cached state.
      _scheduleRefresh(cache);
      // Apply any SSE patches that arrived while we were reading from disk.
      Future.microtask(_drainPendingPatches);
      return _sorted(cached);
    }

    // Step 2: no cache — fetch the base roster (groups + users) and return
    // immediately so the UI paints. Preview enrichment (per-conversation
    // getHistory fan-out) continues in the background and pushes incremental
    // state updates. On low-end devices over a slow network, this turns a
    // multi-second freeze into a sub-second paint.
    bootLog('23 Conversations.build: no cache, awaiting _fetchBaseRoster');
    final base = await _fetchBaseRoster();
    if (generation != _generation) return const [];
    bootLog(
        '24 Conversations.build: _fetchBaseRoster returned ${base.length} items');
    if (base.isNotEmpty) {
      // Persist the un-enriched roster synchronously so a kill-and-relaunch
      // before enrichment finishes still gets cached names on next start.
      // Bypass the 400ms debounce — on a cleared cache the user is more
      // likely to bounce the app, and we must not lose this first write.
      _persist(cache, base, immediate: true);
      // Defer enrichment past first paint. `Future.microtask` runs before
      // build() resolves to Riverpod, so a 50+ workspace would saturate the
      // connection pool and starve the basic UI render. A short delay lets
      // the chat list paint first, then enrichment streams in.
      Future.delayed(const Duration(milliseconds: 50), () {
        if (generation != _generation) return;
        _enrichPreviews(cache, base);
      });
    }
    // Drain SSE patches that piled up during _fetchBaseRoster.
    Future.microtask(_drainPendingPatches);
    return _sorted(base);
  }

  /// Public: ask the notifier to re-pull the list from the network without
  /// dropping the current state.
  Future<void> refresh() async {
    final generation = _generation;
    final MessageCache cache =
        _cache ?? await ref.read(messageCacheProvider.future);
    if (generation != _generation) return;
    _cache = cache;
    await _refreshFromNetwork(cache);
  }

  /// Publish a successfully created channel immediately, including empty
  /// channels, without waiting for an existing roster/history refresh.
  Future<void> addCreatedChannel(
      {required int gid, required String name}) async {
    await future;
    final current = state.requireValue;
    final key = GroupConversationKey(gid);
    _rosterRevision++;
    if (current.any((item) => item.key == key)) return;
    final next = _sorted([
      ...current,
      ConversationItem(key: key, name: name, isChannel: true),
    ]);
    state = AsyncData(next);
    if (_cache != null) _persist(_cache!, next);
  }

  /// Remove a conversation from the local list (hide session / leave channel).
  /// Does NOT call any server API — the caller is responsible for that.
  void hideConversation(ConversationKey key) {
    final current = state.valueOrNull ?? [];
    final filtered = current.where((c) => c.key != key).toList();
    state = AsyncData(filtered);
    if (_cache != null) _persist(_cache!, filtered);
  }

  Future<void> _refreshFromNetwork(MessageCache cache) {
    // Single-flight: concurrent triggers (pull-to-refresh + SSE unknown-key
    // + delete echo) await the same run instead of stacking fan-outs and
    // flapping the refreshing capsule.
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;
    final generation = _generation;
    final run = _doRefreshFromNetwork(cache).whenComplete(() {
      if (generation == _generation) _refreshInFlight = null;
    });
    _refreshInFlight = run;
    return run;
  }

  void _scheduleRefresh(MessageCache cache) {
    final generation = _generation;
    Future.microtask(() {
      if (generation == _generation) _refreshFromNetwork(cache);
    });
  }

  /// Set the shared "refresh in flight" flag, tolerating a disposed ref.
  /// This notifier is keepAlive but still rebuilds on server switch / cache
  /// clear; a refresh that spans that rebuild must not crash — and, more
  /// importantly, must not strand the capsule in the visible state.
  void _setRefreshing(bool value) {
    try {
      ref.read(conversationsRefreshingProvider.notifier).set(value);
    } catch (_) {
      // ref already disposed — the new notifier instance resets the flag.
    }
  }

  Future<void> _doRefreshFromNetwork(MessageCache cache) async {
    final generation = _generation;
    _setRefreshing(true);
    try {
      final revision = _rosterRevision;
      final base = await _fetchBaseRoster();
      if (generation != _generation) return;
      if (revision != _rosterRevision) return;
      if (base.isEmpty) return;
      // Merge roster with current state, preserving existing previews while
      // network catches up. This gives the UI a fresh name/membership list
      // in 1 RTT, before any history fan-out completes.
      final current = state.valueOrNull ?? const <ConversationItem>[];
      final byKey = {for (final c in current) c.key: c};
      final merged = base.map((item) {
        final existing = byKey[item.key];
        if (existing == null) return item;
        return item.copyWith(
          lastMid: existing.lastMid,
          lastAt: existing.lastAt,
          lastPreview: existing.lastPreview,
          lastFromUid: existing.lastFromUid,
        );
      }).toList();
      // Keys the roster now knows about are no longer "unresolved" — a
      // future unknown-key SSE message for them may retrigger a refresh.
      _unresolvedRosterKeys.removeWhere((k) => merged.any((c) => c.key == k));
      final sorted = _sorted(merged);
      state = AsyncData(sorted);
      _persist(cache, sorted);

      // The roster is on screen — drop the capsule NOW. The per-conversation
      // preview fan-out below can take tens of seconds on a large workspace
      // (N conversations / 3 concurrent, each up to the 30s receive timeout);
      // keeping the capsule up for all of it reads as "stuck updating".
      // Enriched previews drip into the list silently instead.
      _setRefreshing(false);

      // Background enrichment — preview updates flow incrementally.
      await _enrichPreviews(cache, base);
    } catch (_) {
      // ignore — cached state stays valid
    } finally {
      if (generation == _generation) _setRefreshing(false);
    }
  }

  /// Single round-trip to fetch group + user roster. Cheap (2 requests, no
  /// per-conversation fan-out) so cold-start can paint after this returns.
  Future<List<ConversationItem>> _fetchBaseRoster() async {
    final dio = ref.read(dioProvider);
    final List<ConversationItem> base = [];

    try {
      final groupResp = await dio.get('/api/group');
      final groups = (groupResp.data as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(_GroupInfo.fromJson)
          .toList();
      for (final g in groups) {
        base.add(ConversationItem(
          key: GroupConversationKey(g.gid),
          name: g.name,
          isChannel: true,
        ));
      }
    } on DioException {
      // offline: fall through with whatever we have
    }

    try {
      final userResp = await dio.get('/api/user');
      final users = (userResp.data as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(_UserInfo.fromJson)
          .toList();
      for (final u in users) {
        base.add(ConversationItem(
          key: UserConversationKey(u.uid),
          name: u.name,
          isChannel: false,
        ));
      }
    } on DioException {
      // offline: fall through
    }

    return base;
  }

  /// Validate cached history on refresh, including missed clear broadcasts.
  /// Keep cached edited content when its mid still exists on the server.
  Future<void> _enrichPreviews(
      MessageCache cache, List<ConversationItem> base) async {
    if (base.isEmpty) return;
    final generation = _generation;
    final api = ref.read(messageApiProvider);
    const historyLimit = 20;
    final pending = <ConversationKey, ConversationItem>{};
    final requestBoundaries = <ConversationKey, int>{};
    Timer? flushTimer;

    void flush() {
      flushTimer?.cancel();
      flushTimer = null;
      if (generation != _generation || pending.isEmpty) return;
      final current = state.valueOrNull;
      if (current == null) return;
      final byKey = {for (final c in current) c.key: c};
      for (final entry in pending.entries) {
        final currentMid = byKey[entry.key]?.lastMid ?? 0;
        // A live message delivered during HTTP must win over an older page,
        // including an empty response from just before the message was sent.
        if (currentMid > (requestBoundaries[entry.key] ?? 0) &&
            currentMid > (entry.value.lastMid ?? 0)) {
          continue;
        }
        byKey[entry.key] = entry.value;
      }
      pending.clear();
      final sorted = _sorted(byKey.values.toList());
      state = AsyncData(sorted);
      _persist(cache, sorted);
    }

    int idx = 0;
    Future<void> worker() async {
      while (generation == _generation && idx < base.length) {
        final item = base[idx++];
        final target = switch (item.key) {
          GroupConversationKey(gid: final gid) => MessageTarget.group(gid: gid),
          UserConversationKey(uid: final uid) => MessageTarget.user(uid: uid),
        };
        try {
          final cached = await cache.read(target);
          if (generation != _generation) return;
          final throughMid =
              cached.fold<int>(0, (mid, m) => m.mid > mid ? m.mid : mid);
          requestBoundaries[item.key] = state.valueOrNull
                  ?.where((c) => c.key == item.key)
                  .firstOrNull
                  ?.lastMid ??
              0;
          final history = await api.getHistory(target, limit: historyLimit);
          if (generation != _generation) return;
          final missing = missingHistoryMids(cached, history,
              limit: historyLimit, throughMid: throughMid);
          for (final mid in missing) {
            await cache.deleteMid(target, mid);
            if (generation != _generation) return;
          }
          final serverLast = history
              .where((m) => m.detail is! ReactionMessageDetail)
              .firstOrNull;
          final cachedLast = cached
              .where((m) => m.mid > 0 && !missing.contains(m.mid))
              .firstOrNull;
          final last = serverLast == null
              ? cachedLast
              : cached.where((m) => m.mid == serverLast.mid).firstOrNull ??
                  serverLast;
          // Reconstruct empty previews: copyWith deliberately retains nulls.
          pending[item.key] = ConversationItem(
            key: item.key,
            name: item.name,
            isChannel: item.isChannel,
            lastMid: last?.mid,
            lastAt: last?.createdAt,
            lastPreview: last == null ? null : _previewFor(last),
            lastFromUid: last?.fromUid,
          );
          flushTimer ??= Timer(const Duration(milliseconds: 120), flush);
        } on DioException {
          // A failed request says nothing about server history; keep cache.
        }
      }
    }

    try {
      await Future.wait(List.generate(3, (_) => worker()));
    } finally {
      flush();
      flushTimer?.cancel();
    }
  }

  void _persist(MessageCache cache, List<ConversationItem> items,
      {bool immediate = false}) {
    // Coalesce bursts of state updates (SSE replay, preview enrichment) into
    // a single DB write. Each write triggers a jsonEncode pass (isolated via
    // compute, but still allocates) so it pays to skip redundant ones.
    //
    // `immediate` bypasses the debounce — used by the cold-start no-cache
    // path so the very first persist lands on disk even if the user kills
    // the app within the debounce window.
    _pendingPersistItems = items;
    _pendingPersistCache = cache;
    _persistTimer?.cancel();
    if (immediate) {
      _flushPersist();
      return;
    }
    _persistTimer = Timer(_persistDebounce, _flushPersist);
  }

  static const Duration _persistDebounce = Duration(milliseconds: 400);
  Timer? _persistTimer;
  List<ConversationItem>? _pendingPersistItems;
  MessageCache? _pendingPersistCache;

  void _flushPersist() {
    _persistTimer = null;
    final items = _pendingPersistItems;
    final cache = _pendingPersistCache;
    _pendingPersistItems = null;
    _pendingPersistCache = null;
    if (items == null || cache == null) return;
    cache.writeConversations(items.map((e) => e.toJson()).toList());
  }

  /// Apply a freshly received chat message: patch the matching conversation
  /// item with its preview + timestamp and re-sort.
  ///
  /// Coalesces bursts into a single per-frame state update — SSE catch-up
  /// can replay dozens of messages in one tick, and rebuilding the entire
  /// chat list per message visibly hitches the UI.
  void applyIncomingMessage(ChatMessage msg) {
    // Reactions are sidecar events: they don't bump the conversation preview
    // or recency. Match the web client which routes reaction messages to the
    // reaction slice but not the chat list.
    if (msg.detail is ReactionMessageDetail) return;

    // DM session id is always the OTHER user's uid:
    //   - outgoing  → msg.target.uid is the peer
    //   - incoming  → msg.target.uid is OURSELF; the peer is msg.fromUid
    // Mirrors web `chat.handler.ts`: `id = self ? target.uid : from_uid`.
    final authState = ref.read(authControllerProvider).valueOrNull;
    final currentUid =
        authState is AuthStateAuthenticated ? authState.user.uid : null;

    final targetKey = msg.target.map<ConversationKey>(
      user: (t) {
        final peerUid = currentUid != null && msg.fromUid != currentUid
            ? msg.fromUid
            : t.uid;
        return UserConversationKey(peerUid);
      },
      group: (t) => GroupConversationKey(t.gid),
    );

    final existing = _pendingPatches[targetKey];
    if (existing == null || msg.mid > existing.mid) {
      _pendingPatches[targetKey] = msg;
    }

    if (_patchScheduled) return;
    _patchScheduled = true;
    Future.microtask(_flushPendingPatches);
  }

  void _flushPendingPatches() {
    _patchScheduled = false;
    if (_pendingPatches.isEmpty) return;

    final current = state.valueOrNull;
    if (current == null) {
      // Still bootstrapping (build() hasn't resolved yet). DO NOT re-schedule
      // a microtask here — microtasks have priority over normal events, and
      // a self-rescheduling loop while the network roster is being awaited
      // will starve the event loop indefinitely (UI freezes, the awaited
      // dio response never gets delivered, build() never resolves → infinite
      // microtask spin). Leave the patches queued; the bootstrap path calls
      // `_drainPendingPatches()` once `state` is populated.
      return;
    }

    final patches = Map.of(_pendingPatches);
    _pendingPatches.clear();

    bool needsRefresh = false;
    final next = List<ConversationItem>.from(current);

    for (final entry in patches.entries) {
      final targetKey = entry.key;
      final msg = entry.value;
      final idx = next.indexWhere((c) => c.key == targetKey);
      if (idx < 0) {
        // Unknown conversation. Only refresh for keys we haven't already
        // tried to resolve — if a previous refresh came back WITHOUT this
        // key (deactivated user, hidden bot, channel we can't list), every
        // subsequent message from it would otherwise re-fire a full roster
        // refresh, pinning the "updating" capsule on screen indefinitely.
        if (_unresolvedRosterKeys.add(targetKey)) {
          needsRefresh = true;
        }
        continue;
      }
      final old = next[idx];
      if (old.lastMid != null && msg.mid <= old.lastMid!) continue;
      next[idx] = old.copyWith(
        lastMid: msg.mid,
        lastAt: msg.createdAt,
        lastPreview: _previewFor(msg),
        lastFromUid: msg.fromUid,
      );
    }

    final sorted = _sorted(next);
    state = AsyncData(sorted);

    final cache = _cache;
    if (cache != null) _persist(cache, sorted);

    if (needsRefresh) {
      // Unknown conversation appeared (e.g. brand-new DM). Ask the network
      // for a fresh roster — non-blocking.
      final c = _cache;
      if (c != null) {
        _scheduleRefresh(c);
      }
    }
  }

  /// Called by `build()` once `state` is populated, to apply any patches
  /// that arrived during bootstrap. Idempotent.
  void _drainPendingPatches() {
    if (_pendingPatches.isEmpty) return;
    if (_patchScheduled) return;
    _patchScheduled = true;
    Future.microtask(_flushPendingPatches);
  }

  /// Apply an edit echo: when the last message of a conversation is edited,
  /// refresh its preview text. If the edited message isn't the head of the
  /// conversation, this is a no-op (older messages don't drive the preview).
  ///
  /// [fromUid] is the uid of the user who authored the edit (i.e. the
  /// originator of the reaction message). For DMs, this is required to
  /// resolve which conversation the edit belongs to.
  void applyEditEcho(
    MessageTarget target,
    int editedMid,
    String newContent, {
    required int fromUid,
  }) {
    final current = state.valueOrNull;
    if (current == null) return;
    final targetKey = _conversationKeyFor(target, fromUid);
    final idx = current.indexWhere((c) => c.key == targetKey);
    if (idx < 0) return;
    final item = current[idx];
    if (item.lastMid != editedMid) return; // not the visible preview
    final next = List<ConversationItem>.from(current);
    next[idx] = item.copyWith(
      lastPreview: newContent.replaceAll('\n', ' ').trim(),
    );
    state = AsyncData(next);
    final cache = _cache;
    if (cache != null) _persist(cache, next);
  }

  /// Apply a delete echo: if the deleted message drives the conversation
  /// preview, kick a background refresh so we get the next-most-recent
  /// message. Otherwise no-op.
  void applyDeleteEcho(
    MessageTarget target,
    int deletedMid, {
    required int fromUid,
  }) {
    final current = state.valueOrNull;
    if (current == null) return;
    final targetKey = _conversationKeyFor(target, fromUid);
    final idx = current.indexWhere((c) => c.key == targetKey);
    if (idx < 0) return;
    final item = current[idx];
    if (item.lastMid != deletedMid) return;
    // The preview row was deleted — fall back to a refresh which re-pulls the
    // last message via getHistory(limit:1). Non-blocking.
    final cache = _cache;
    if (cache == null) return;
    _scheduleRefresh(cache);
  }

  ConversationKey _conversationKeyFor(MessageTarget target, int fromUid) {
    final authState = ref.read(authControllerProvider).valueOrNull;
    final currentUid =
        authState is AuthStateAuthenticated ? authState.user.uid : null;
    return target.map<ConversationKey>(
      user: (t) {
        // DM peer resolution mirrors `applyIncomingMessage`:
        //   - outgoing  → t.uid is the peer (we're the originator)
        //   - incoming  → t.uid is OURSELF; the peer is fromUid
        final peerUid =
            currentUid != null && fromUid != currentUid ? fromUid : t.uid;
        return UserConversationKey(peerUid);
      },
      group: (t) => GroupConversationKey(t.gid),
    );
  }

  static List<ConversationItem> _sorted(List<ConversationItem> items) {
    final sorted = List<ConversationItem>.from(items);
    sorted.sort((a, b) {
      // Items with messages first, sorted by recency desc.
      // Items without messages last, sorted by name asc.
      final aHas = a.lastAt != null;
      final bHas = b.lastAt != null;
      if (aHas && bHas) return b.lastAt!.compareTo(a.lastAt!);
      if (aHas) return -1;
      if (bHas) return 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return sorted;
  }
}

// ---------------------------------------------------------------------------
// unreadInfo — derive a conversation's unread count + @-mention flag from the
// locally cached messages and the read-index markers. Mirrors the web client's
// `getUnreadCount`: count messages newer than the read marker that we didn't
// send ourselves, and flag whether any of them mention us.
//
// Keyed by ConversationKey (family). Re-evaluates when:
//   - the read marker for this conversation changes (ref.watch readIndex), or
//   - this conversation's lastMid advances (a new message arrived) — sliced
//     via conversationsProvider.select so unrelated list churn doesn't refire.
// ---------------------------------------------------------------------------

typedef UnreadInfo = ({int count, bool mention});

@riverpod
Future<UnreadInfo> unreadInfo(Ref ref, ConversationKey key) async {
  // Resolve our own uid so we can exclude self-sent messages and detect
  // mentions of ourselves.
  final authState = ref.watch(authControllerProvider).valueOrNull;
  final currentUid =
      authState is AuthStateAuthenticated ? authState.user.uid : 0;

  // Re-run when this conversation's latest mid advances. Watching the whole
  // list would refire on every unrelated preview update.
  final lastMid = ref.watch(
    conversationsProvider.select(
      (async) => async.valueOrNull
          ?.firstWhere(
            (c) => c.key == key,
            orElse: () => const ConversationItem(
                key: GroupConversationKey(-1), name: '', isChannel: true),
          )
          .lastMid,
    ),
  );
  // Nothing in the conversation yet → nothing unread.
  if (lastMid == null || lastMid <= 0) return (count: 0, mention: false);

  final readState = await ref.watch(readIndexProvider.future);

  final (MessageTarget target, int? readMidOrNull) = switch (key) {
    GroupConversationKey(gid: final gid) => (
        MessageTarget.group(gid: gid),
        readState.readGroupOrNull(gid),
      ),
    UserConversationKey(uid: final uid) => (
        MessageTarget.user(uid: uid),
        readState.readUserOrNull(uid),
      ),
  };

  // No baseline yet — the server omits read_index for conversations the user
  // has never read, so on first entry we'd otherwise count the whole cached
  // history as unread. Adopt the current head as the baseline (local only;
  // the server gets the real read-report when the user opens the chat) and
  // show no badge.
  if (readMidOrNull == null) {
    final notifier = ref.read(readIndexProvider.notifier);
    switch (key) {
      case GroupConversationKey(gid: final gid):
        notifier.baselineGroup(gid, lastMid);
      case UserConversationKey(uid: final uid):
        notifier.baselineUser(uid, lastMid);
    }
    return (count: 0, mention: false);
  }

  final int readMid = readMidOrNull;

  // Already read up to the head → no badge (cheap short-circuit, avoids a DB
  // hit for the common all-read case).
  if (readMid >= lastMid) return (count: 0, mention: false);

  final cache = await ref.watch(messageCacheProvider.future);
  return cache.unreadSince(
    target,
    sinceMid: readMid,
    excludeFromUid: currentUid,
    mentionUid: currentUid,
  );
}
