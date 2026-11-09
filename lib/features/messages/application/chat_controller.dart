import '../../../core/background/background_lifecycle.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/sse_client.dart';
import '../../../core/utils/app_log.dart';
import '../../../features/auth/application/auth_controller.dart';
import 'burn_after_read_provider.dart';
import '../../contacts/application/user_directory_provider.dart';
import '../data/message_api.dart';
import '../data/attachment_preparer.dart';
import '../data/message_cache.dart';
import '../domain/message_models.dart';
import '../domain/history_reconciliation.dart';
import '../domain/message_status.dart';

part 'chat_controller.g.dart';

// ---------------------------------------------------------------------------
// ChatController — manages message list for one target (user or group)
// ---------------------------------------------------------------------------

@Riverpod(keepAlive: true)
class ChatController extends _$ChatController {
  static const _initialLimit = 50;
  Timer? _expiryTimer;
  Future<void>? _loadingMoreTask;
  Future<void>? _refreshTask;
  bool _refreshAgain = false;
  bool _refreshAfterBuild = false;
  int? _recoveryFloorMid;
  final Set<int> _deletedMids = {};
  bool _hasMore = true;
  int? _historyBeforeMid;
  int _generation = 0;
  // Riverpod retains previous AsyncValue data during dependency reloads.
  // Track this account's rows separately so a new cache cannot merge them.
  List<ChatMessage>? _messages;

  // A local row follows the latest server mid known when it was inserted.
  // New confirmed messages can then pass it without relying on device clocks.
  final Map<int, int> _localOrderAnchors = {};

  List<ChatMessage> _withLocalOrderAnchors(List<ChatMessage> messages) {
    final latestMid =
        messages.fold<int>(0, (mid, m) => m.mid > mid ? m.mid : mid);
    return messages.map((m) {
      if (m.mid >= 0) {
        return m.localOrderAnchor == null
            ? m
            : m.copyWith(localOrderAnchor: null);
      }
      final anchor = _localOrderAnchors.putIfAbsent(
          m.mid, () => m.localOrderAnchor ?? latestMid);
      return m.localOrderAnchor == anchor
          ? m
          : m.copyWith(localOrderAnchor: anchor);
    }).toList();
  }

  void _publish(List<ChatMessage> messages) {
    final anchored = _withLocalOrderAnchors(messages);
    _messages = anchored;
    state = AsyncData(anchored);
  }

  List<ChatMessage> _restoreCachedRows(List<ChatMessage> rows) {
    final confirmedLocalIds = {
      for (final m in [...rows, ...?_messages])
        if (m.mid > 0 && _localIdOf(m) != null)
          (m.fromUid, _localIdOf(m), m.displayContentType),
    };
    final restored = <ChatMessage>[];
    for (final m in rows) {
      if (m.mid < 0) {
        // Older caches could retain the placeholder after an acknowledgement:
        // snapshot writes upsert rows rather than replacing the conversation.
        if (_localIdOf(m) != null &&
            confirmedLocalIds
                .contains((m.fromUid, _localIdOf(m), m.displayContentType))) {
          _cache?.deleteMid(target, m.mid);
          continue;
        }
        // Cached rows have no active request in this controller generation.
        // Keep any current send's status if it started while reading the cache.
        _statuses.putIfAbsent(m.mid, () => MessageSendStatus.failed);
        _localOrderAnchors.putIfAbsent(
            m.mid,
            () =>
                m.localOrderAnchor ??
                // Legacy rows have no stored anchor. Infer their position
                // once from timestamps, then persist the resulting server mid.
                rows.fold<int>(0, (anchor, row) {
                  return row.mid > anchor && row.createdAt <= m.createdAt
                      ? row.mid
                      : anchor;
                }));
      }
      restored.add(m);
    }
    return _withLocalOrderAnchors(restored);
  }

  int? _outgoingExpiresIn() {
    final settings = ref.read(burnAfterReadProvider);
    final seconds = target.map(
      user: (t) => settings.userExpiresIn(t.uid),
      group: (t) {
        final personal = settings.groupExpiresIn(t.gid);
        final channel = ref
                .read(groupDirectoryProvider)
                .valueOrNull?[t.gid]
                ?.autoDeleteAfter ??
            0;
        if (personal > 0 && channel > 0) {
          return personal < channel ? personal : channel;
        }
        return personal > 0 ? personal : channel;
      },
    );
    return seconds > 0 ? seconds : null;
  }

  void _scheduleExpiry(List<ChatMessage>? messages) {
    _expiryTimer?.cancel();
    int? earliest;
    for (final message in messages ?? const <ChatMessage>[]) {
      final deadline = _expiryDeadline(message);
      if (deadline != null && (earliest == null || deadline < earliest)) {
        earliest = deadline;
      }
    }
    if (earliest == null) return;
    final delay = earliest - DateTime.now().millisecondsSinceEpoch;
    _expiryTimer =
        Timer(Duration(milliseconds: delay > 0 ? delay : 0), _expireMessages);
  }

  void _expireMessages() {
    final current = _messages;
    if (current == null) return;
    final next = _withoutExpired(current);
    if (next.length != current.length) {
      _publish(next);
      _persist();
    }
    _scheduleExpiry(next);
  }

  List<ChatMessage> _withoutExpired(List<ChatMessage> messages) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return messages.where((m) {
      final deadline = _expiryDeadline(m);
      if (deadline == null || deadline > now) return true;
      _seenMids.remove(m.mid);
      _statuses.remove(m.mid);
      _localAttachments.remove(m.mid);
      _pendingFiles.remove(m.mid);
      _progress.remove(m.mid);
      _localOrderAnchors.remove(m.mid);
      _cache?.deleteMid(target, m.mid);
      return false;
    }).toList();
  }

  int? _expiryDeadline(ChatMessage message) => message.expiryDeadline(
      includeUnsent: _statuses[message.mid] == MessageSendStatus.failed);

  /// UI-only send status keyed by mid (negative for optimistic, then real mid).
  final Map<int, MessageSendStatus> _statuses = {};

  /// Local attachment bytes for optimistic file/voice rows, keyed by the
  /// row's current mid. Lets the UI render a preview from memory before the
  /// upload finishes. Migrated tempMid → realMid on confirm, dropped once the
  /// server row (with a real resource URL) lands so we stop holding the bytes.
  final Map<int, Uint8List> _localAttachments = {};

  /// Pending file uploads kept for retry, keyed by tempMid. Holds the raw bytes
  /// + metadata so [retrySend] can re-run the upload without re-picking.
  final Map<int, _PendingFile> _pendingFiles = {};

  /// Upload progress (0.0–1.0) for in-flight file rows, keyed by the row's
  /// current mid. Present only while uploading; cleared on confirm/failure.
  final Map<int, double> _progress = {};

  /// Set of mids currently in [state] for O(1) dedup. Kept in sync with state.
  final Set<int> _seenMids = <int>{};

  /// Messages that arrived via SSE before [build] finished its history fetch.
  final List<ChatMessage> _pendingIncoming = [];

  /// Cached cache instance once resolved (kept here so hot writes don't have
  /// to await it every time).
  MessageCache? _cache;

  /// Burst-coalescing buffer: SSE catch-up can replay dozens of messages in
  /// one tick. We accumulate them and flush once per microtask so the chat
  /// list rebuilds at most once per frame.
  final List<ChatMessage> _pendingApply = [];
  bool _applyScheduled = false;

  /// Expose statuses for the UI layer.
  Map<int, MessageSendStatus> get statuses => Map.unmodifiable(_statuses);

  /// Return the send status for a given mid (null if unknown / from others).
  MessageSendStatus? statusFor(int mid) => _statuses[mid];

  /// Restored attachments have no upload bytes; they can only be deleted.
  bool canRetrySend(int mid) {
    if (_statuses[mid] != MessageSendStatus.failed) return false;
    if (_pendingFiles.containsKey(mid)) return true;
    for (final m in _messages ?? const <ChatMessage>[]) {
      if (m.mid != mid) continue;
      final detail = m.detail;
      return detail is NormalMessageDetail &&
          (detail.contentType == 'text/plain' ||
              detail.contentType == 'text/markdown');
    }
    return false;
  }

  /// Local bytes for an optimistic file row (null once uploaded/confirmed or
  /// for messages from the server). Used by the UI to preview before upload.
  Uint8List? localBytesFor(int mid) => _localAttachments[mid];

  /// Upload progress (0.0–1.0) for an in-flight file row, or null when not
  /// uploading. Drives the percent overlay on the optimistic image bubble.
  double? progressFor(int mid) => _progress[mid];

  /// Public entry point so external listeners (e.g. the global SSE
  /// dispatcher) can feed an incoming message directly.
  ///
  /// Coalesces bursts: SSE replay on reconnect can deliver dozens of
  /// messages back-to-back, and emitting state per message hitches the UI.
  ///
  /// Multi-device note: messages authored by the current user MUST NOT be
  /// dropped here just because `fromUid == currentUid`. The same account
  /// can be logged in on web + mobile + desktop simultaneously; a message
  /// sent from another client must still appear locally. We rely on
  /// [_flushPendingApply] to merge with any optimistic row (same target +
  /// content, negative temp mid) so a local `sendText` echo upgrades the
  /// placeholder instead of duplicating it.
  void applyIncomingMessage(ChatMessage msg) {
    // Reactions are sidecar events on existing messages, not their own row.
    // They're handled by MessageDispatcher → ReactionsNotifier.
    if (msg.detail is ReactionMessageDetail) return;

    final currentUid = _currentUid();

    // DM session id is always the OTHER user's uid:
    //   - outgoing  → msg.target.uid is the peer
    //   - incoming  → msg.target.uid is OURSELF; the peer is msg.fromUid
    // Mirrors web `chat.handler.ts`: `id = self ? target.uid : from_uid`.
    final matches = msg.target.map(
      user: (t) => target.map(
        user: (tt) {
          final peerUid = currentUid != null && msg.fromUid != currentUid
              ? msg.fromUid
              : t.uid;
          return tt.uid == peerUid;
        },
        group: (_) => false,
      ),
      group: (t) =>
          target.map(user: (_) => false, group: (tt) => tt.gid == t.gid),
    );
    if (!matches) return;

    final current = _messages;
    if (current == null) {
      _pendingIncoming.add(msg);
      return;
    }

    _pendingApply.add(msg);
    if (_applyScheduled) return;
    _applyScheduled = true;
    Future.microtask(_flushPendingApply);
  }

  void _flushPendingApply() {
    _applyScheduled = false;
    if (_pendingApply.isEmpty) return;

    final current = _messages;
    if (current == null) {
      // Still bootstrapping (build() hasn't resolved yet). DO NOT
      // self-reschedule — microtasks have priority over normal events, and a
      // self-reschedule loop while build() awaits the network/disk will
      // starve the event loop indefinitely. Leave items in _pendingApply;
      // build()'s own `_drainPending` call will absorb them once state lands.
      return;
    }

    final batch = List<ChatMessage>.from(_pendingApply);
    _pendingApply.clear();

    final next = _mergeIncoming(current, batch);
    if (listEquals(next, current)) return;
    _publish(next);
    _persist();
  }

  List<ChatMessage> _mergeIncoming(
      List<ChatMessage> current, List<ChatMessage> batch,
      {bool matchOptimistic = true}) {
    final currentUid = _currentUid();

    // Merge against the rows themselves so cache, history and repeated live
    // events share the same deduplication and optimistic confirmation rules.
    final updated = List<ChatMessage>.from(current);
    for (final m in batch) {
      if (m.detail is ReactionMessageDetail || _deletedMids.contains(m.mid)) {
        continue;
      }
      final existingIndex = updated.indexWhere((row) => row.mid == m.mid);
      if (m.mid > 0 && existingIndex >= 0) {
        // HTTP acknowledgements only return a mid. Keep the authoritative
        // SSE timestamp/expiry even when that mid was already confirmed.
        updated[existingIndex] = m.copyWith(
          editedContent: updated[existingIndex].editedContent,
          editedContentType: updated[existingIndex].editedContentType,
        );
        continue;
      }

      // Optimistic-merge path: this is OUR send, echoed back via SSE. Find
      // a same-target placeholder row (negative mid, same content, status
      // sending/sent) and replace it in place so we don't duplicate.
      bool mergedInPlace = false;
      if ((matchOptimistic || _localIdOf(m) != null) &&
          currentUid != null &&
          m.fromUid == currentUid &&
          m.mid > 0) {
        final idx = _findOptimisticMatch(updated, m, currentUid);
        if (idx >= 0) {
          final placeholder = updated[idx];
          final placeholderMid = placeholder.mid;
          _acknowledgeOrder(placeholder, m.mid, updated);
          updated[idx] = m;
          if (placeholderMid < 0) {
            _statuses.remove(placeholderMid);
            _statuses[m.mid] = MessageSendStatus.sent;
            // The server row carries a real resource path now; drop the local
            // preview bytes + pending-retry entry + progress for the placeholder.
            _localAttachments.remove(placeholderMid);
            _pendingFiles.remove(placeholderMid);
            _progress.remove(placeholderMid);
            _cache?.deleteMid(target, placeholderMid);
          }
          mergedInPlace = true;
        }
      }

      if (!mergedInPlace) updated.add(m);
    }
    final next = _sortedNewestFirst(updated);
    _seenMids
      ..clear()
      ..addAll(next.where((m) => m.mid > 0).map((m) => m.mid));
    return next;
  }

  /// Find the index of an optimistic placeholder row that [echo] should
  /// replace. Match criteria, in order:
  ///   1. Same author (already filtered by caller).
  ///   2. Negative mid (placeholder; real rows have positive mids).
  ///   3. The sender-generated local_id echoed in properties must match.
  ///      Content/reply matching is only used for legacy rows without an id.
  /// Returns -1 if no candidate found.
  int _findOptimisticMatch(
      List<ChatMessage> rows, ChatMessage echo, int currentUid) {
    final echoContent = echo.displayContent;
    final echoContentType = echo.displayContentType;
    final echoReplyMid = switch (echo.detail) {
      ReplyMessageDetail(mid: final m) => m,
      _ => null,
    };
    final echoLocalId = _localIdOf(echo);

    for (int i = 0; i < rows.length; i++) {
      final r = rows[i];
      if (r.mid >= 0) continue;
      if (r.fromUid != currentUid) continue;
      if (r.displayContentType != echoContentType) continue;
      if (echoLocalId != null) {
        if (_localIdOf(r) != echoLocalId) continue;
        return i;
      }
      // A message sent from another device with the same text is a distinct
      // send. It cannot acknowledge one of this client's identified rows.
      if (_localIdOf(r) != null) continue;
      if (r.displayContent != echoContent) continue;
      final rReplyMid = switch (r.detail) {
        ReplyMessageDetail(mid: final m) => m,
        _ => null,
      };
      if (rReplyMid != echoReplyMid) continue;
      return i;
    }
    return -1;
  }

  /// Extract the `local_id` property (sender-generated dedup key) from a
  /// message, if present.
  static int? _localIdOf(ChatMessage m) {
    final props = switch (m.detail) {
      NormalMessageDetail(properties: final p) => p,
      ReplyMessageDetail(properties: final p) => p,
      _ => null,
    };
    return (props?['local_id'] as num?)?.toInt();
  }

  @override
  Future<List<ChatMessage>> build(MessageTarget target) async {
    final generation = ++_generation;
    _cache = null;
    _messages = null;
    _loadingMoreTask = null;
    _refreshTask = null;
    _refreshAgain = false;
    _refreshAfterBuild = false;
    _recoveryFloorMid = null;
    _deletedMids.clear();
    _hasMore = true;
    _historyBeforeMid = null;
    // The cache dependency changes when switching accounts. Previous rows
    // must not become the base for the new account's initial history merge.
    state = const AsyncLoading();
    _pendingIncoming.clear();
    _pendingApply.clear();
    _seenMids.clear();
    _statuses.clear();
    _localAttachments.clear();
    _pendingFiles.clear();
    _progress.clear();
    _localOrderAnchors.clear();
    listenSelf((_, next) => _scheduleExpiry(next.valueOrNull));
    final lifecycle = AppLifecycleListener(onResume: _expireMessages);
    ref.onDispose(() {
      ++_generation;
      _expiryTimer?.cancel();
      _pendingIncoming.clear();
      _pendingApply.clear();
      lifecycle.dispose();
    });

    // The dispatcher still persists messages while backgrounded. Rebuild
    // once on resume instead of merging/repainting every mounted chat.
    ref.listen(androidBackgroundedProvider, (previous, background) {
      if (previous == true && !background) ref.invalidateSelf();
    });

    // Subscribe to SSE for live updates.
    ref.listen(sseEventsProvider, (_, next) {
      next.whenData((event) {
        if (ref.read(androidBackgroundedProvider)) return;
        if (event is ChatEventConnectionOpened) {
          _recoveryFloorMid = _recentHistoryFloor(_messages);
        } else if (event is ChatEventReady) {
          final cache = _cache;
          if (cache == null || _messages == null) {
            _refreshAfterBuild = true;
          } else {
            unawaited(_backgroundRefresh(cache, recoverGap: true));
          }
        } else if (event is ChatEventChat) {
          applyIncomingMessage(event.message);
        }
      });
    });

    // Resolve cache (single-shot await — provider is keepAlive).
    final cache = await ref.watch(messageCacheProvider.future);
    if (generation != _generation) return const [];
    _cache = cache;

    // 1. Seed from disk (single async query — sqlite is fast).
    // Reaction-type messages (edit/delete/like echoes) may have leaked into
    // the cache from earlier builds; strip them on read so they never reach
    // the chat list as "unsupported" rows.
    final cachedRaw = await cache.read(target);
    if (generation != _generation) return const [];
    final cached = _withoutExpired(_restoreCachedRows(cachedRaw))
        .where((m) => m.detail is! ReactionMessageDetail)
        .toList(growable: false);
    _seenMids
      ..clear()
      ..addAll(cached.where((m) => m.mid > 0).map((m) => m.mid));
    if (cached.isNotEmpty) {
      // Publish cached state immediately, then refresh from network in the
      // background. The state is observably "data" so the UI can show it
      // right away; the network fetch will overlay newer items via SSE +
      // pagination as needed.
      final drained = _drainPending(cached);
      _recoveryFloorMid ??= _recentHistoryFloor(cached);
      _publish(drained);
      unawaited(_backgroundRefresh(cache, recoverGap: true));
      _refreshAfterBuild = false;
      // Persist restored anchors and remove filtered rows from the snapshot.
      if (!listEquals(cachedRaw, _messages)) {
        _persist();
      }
      return _messages!;
    }

    // 2. No cache: fetch history from server.
    final messagesRaw = await _loadHistory();
    if (generation != _generation) return const [];
    final messages = _withoutExpired(messagesRaw)
        .where((m) => m.detail is! ReactionMessageDetail)
        .toList(growable: false);
    _seenMids.addAll(messages.where((m) => m.mid > 0).map((m) => m.mid));

    // Drain pending SSE messages that arrived during the await.
    final merged = _drainPending(messages);
    _messages = _withLocalOrderAnchors(merged);
    if (merged.isNotEmpty) _persist();
    if (_refreshAfterBuild) {
      _refreshAfterBuild = false;
      unawaited(_backgroundRefresh(cache, recoverGap: true));
    }
    return _messages!;
  }

  int? _recentHistoryFloor(List<ChatMessage>? rows) {
    int? floor;
    for (final row in (rows ?? const <ChatMessage>[])
        .where((row) => row.mid > 0)
        .take(_initialLimit)) {
      if (floor == null || row.mid < floor) floor = row.mid;
    }
    return floor;
  }

  /// Repair the visible history after ready, including gaps left by older
  /// clients' send-driven cursors or a bounded server replay. Coalesce requests
  /// but run again if another connection becomes ready during an older fetch.
  Future<void> _backgroundRefresh(MessageCache cache,
      {bool recoverGap = false}) {
    final active = _refreshTask;
    if (active != null) {
      if (recoverGap) _refreshAgain = true;
      return active;
    }
    final generation = _generation;
    final task = _refreshHistory(generation, recoverGap: recoverGap);
    _refreshTask = task;
    return task.whenComplete(() {
      if (generation != _generation) return;
      _refreshTask = null;
      if (_refreshAgain) {
        _refreshAgain = false;
        unawaited(_backgroundRefresh(cache, recoverGap: true));
      }
    });
  }

  Future<void> _refreshHistory(int generation,
      {required bool recoverGap}) async {
    final floor = recoverGap
        ? (_recoveryFloorMid ?? _recentHistoryFloor(_messages))
        : null;
    int? beforeMid;
    try {
      while (generation == _generation) {
        final known = _messages ?? const <ChatMessage>[];
        final throughMid =
            known.fold<int>(0, (mid, m) => m.mid > mid ? m.mid : mid);
        final freshRaw = await ref
            .read(messageApiProvider)
            .getHistory(target, beforeMid: beforeMid, limit: _initialLimit);
        if (generation != _generation) return;
        final missing = missingHistoryMids(known, freshRaw,
            limit: _initialLimit, throughMid: throughMid, beforeMid: beforeMid);
        // Only a successful response is authoritative. Network errors keep
        // offline history; empty/short pages remove records deleted offline.
        for (final mid in missing) {
          await _cache?.deleteMid(target, mid);
          if (generation != _generation) return;
        }
        if (missing.isNotEmpty) {
          _deletedMids.addAll(missing);
          _publish((_messages ?? const <ChatMessage>[])
              .where((m) => !missing.contains(m.mid))
              .toList());
          _persist();
        }
        if (freshRaw.isEmpty) return;
        final fresh = freshRaw
            .where((m) => m.detail is! ReactionMessageDetail)
            .toList(growable: false);
        final current = _messages ?? const <ChatMessage>[];
        final next = _mergeIncoming(current, fresh, matchOptimistic: false);
        if (!listEquals(next, current)) {
          _publish(next);
          _persist();
        }
        final mids = freshRaw.map((m) => m.mid).where((mid) => mid > 0);
        if (mids.isEmpty) return;
        final oldest = mids.reduce((a, b) => a < b ? a : b);
        if (!recoverGap ||
            floor == null ||
            oldest <= floor ||
            freshRaw.length < _initialLimit ||
            (beforeMid != null && oldest >= beforeMid)) {
          return;
        }
        beforeMid = oldest;
      }
    } catch (error) {
      if (generation != _generation) return;
      AppLog.w(LogTag.chat, () => 'History recovery deferred: $error');
    }
  }

  // ---------------------------------------------------------------------------
  // edit / delete / reply
  // ---------------------------------------------------------------------------

  /// Edit a previously-sent text/markdown message authored by the current user.
  /// On success the row is mutated in place and persisted; the server will also
  /// fan out an edit-reaction event, but [applyEditEcho] is idempotent.
  Future<void> editText(int mid, String newText,
      {bool markdown = false}) async {
    final generation = _generation;
    if (mid <= 0) return;
    final current = _messages;
    if (current == null) return;
    final idx = current.indexWhere((m) => m.mid == mid);
    if (idx < 0) return;

    final api = ref.read(messageApiProvider);
    if (markdown) {
      await api.editMessageMarkdown(mid, newText);
    } else {
      await api.editMessage(mid, newText);
    }
    if (generation != _generation) return;
    applyEditEcho(
      mid,
      newText,
      markdown ? 'text/markdown' : 'text/plain',
    );
  }

  /// Delete a message. On success the row is removed locally and persisted.
  /// Treats a 404 as already-deleted (still removes locally).
  Future<void> deleteMessage(int mid) async {
    final generation = _generation;
    if (mid <= 0) {
      if (_statuses[mid] == MessageSendStatus.failed) applyDeleteEcho(mid);
      return;
    }
    try {
      await ref.read(messageApiProvider).deleteMessage(mid);
    } on DioException catch (e) {
      final status = e.response?.statusCode ??
          (e.error is ApiException ? (e.error as ApiException).status : null);
      if (status != 404) rethrow;
      // 404 = already gone on the server; fall through to local removal so
      // our state catches up.
    }
    if (generation != _generation) return;
    applyDeleteEcho(mid);
  }

  /// Send a reply to [targetMid]. Optimistically inserts a reply row with a
  /// temp mid; replaces it with the server-confirmed mid on success.
  Future<void> sendReply(
    int targetMid,
    String text, {
    bool markdown = false,
    List<int>? mentions,
  }) async {
    final generation = _generation;
    if (targetMid <= 0) return;
    final currentUid = _currentUid() ?? -1;
    final tempMid = -DateTime.now().microsecondsSinceEpoch;
    final properties = <String, dynamic>{
      'local_id': -tempMid,
      if (mentions != null && mentions.isNotEmpty) 'mentions': mentions,
    };

    final optimistic = ChatMessage(
      mid: tempMid,
      fromUid: currentUid,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      target: target,
      detail: MessageDetail.reply(
        mid: targetMid,
        contentType: markdown ? 'text/markdown' : 'text/plain',
        content: text,
        properties: properties,
        expiresIn: _outgoingExpiresIn(),
      ),
    );

    final current = _messages ?? [];
    _statuses[tempMid] = MessageSendStatus.sending;
    _publish([optimistic, ...current]);

    try {
      final realMid = await ref.read(messageApiProvider).replyMessage(
          targetMid, text,
          markdown: markdown, mentions: mentions, localId: -tempMid);
      if (generation != _generation) return;

      _confirmSent(
          tempMid,
          optimistic.copyWith(
              mid: realMid, createdAt: DateTime.now().millisecondsSinceEpoch));
    } catch (_) {
      if (generation != _generation) return;
      _markSendFailed(tempMid);
      rethrow;
    }
  }

  /// Apply an edit echo (from SSE or local optimistic). Idempotent: re-applying
  /// the same edit is a no-op.
  void applyEditEcho(int targetMid, String content, String contentType) {
    final current = _messages;
    if (current == null) return;
    final idx = current.indexWhere((m) => m.mid == targetMid);
    if (idx < 0) return;
    final existing = current[idx];
    if (existing.editedContent == content &&
        existing.editedContentType == contentType) {
      return;
    }
    final updated = List<ChatMessage>.from(current);
    updated[idx] = existing.copyWith(
      editedContent: content,
      editedContentType: contentType,
    );
    _publish(updated);
    _persist();
  }

  /// Apply a delete echo (from SSE or local optimistic). Idempotent.
  void applyDeleteEcho(int targetMid) {
    _deletedMids.add(targetMid);
    final current = _messages;
    if (current == null) return;
    final idx = current.indexWhere((m) => m.mid == targetMid);
    if (idx < 0) return;
    final updated = List<ChatMessage>.from(current)..removeAt(idx);
    _publish(updated);
    _seenMids.remove(targetMid);
    _statuses.remove(targetMid);
    _localAttachments.remove(targetMid);
    _pendingFiles.remove(targetMid);
    _progress.remove(targetMid);
    _localOrderAnchors.remove(targetMid);
    _persist();
    _cache?.deleteMid(target, targetMid);
  }

  List<ChatMessage> _drainPending(List<ChatMessage> base) {
    // A send or live event may already have published state while disk or
    // history was loading. Merge into that latest state, never overwrite it.
    final history =
        _mergeIncoming(_messages ?? const [], base, matchOptimistic: false);
    final next =
        _mergeIncoming(history, [..._pendingIncoming, ..._pendingApply]);
    _pendingIncoming.clear();
    _pendingApply.clear();
    return next;
  }

  /// Single source of truth for chat-list ordering. The whole app (the
  /// `reverse:true` ListView, the date-separator logic, pagination cursors)
  /// assumes index 0 is the newest message. Every merge point — cache seed,
  /// background refresh, SSE flush, pagination — funnels its result through
  /// here so the list is *globally* ordered regardless of which source the
  /// rows came from. Without this, interleaving cache/history/SSE batches can
  /// land an older day's message below a newer one (e.g. a 5/28 row beneath
  /// 5/29).
  ///
  /// Ordering key, newest-first:
  ///   - Confirmed rows (positive, server-assigned `mid`) sort by `mid`
  ///     descending. `mid` is the server's monotonic sequence and the
  ///     authoritative order — it matches the cache layer's `ORDER BY mid DESC`
  ///     and is immune to clock skew between `created_at` values.
  ///   - Active sends remain at the newest end. Failed rows sit immediately
  ///     after the server mid known at insertion, below later server messages.
  List<ChatMessage> _sortedNewestFirst(List<ChatMessage> input) {
    final out = _withoutExpired(input);
    out.sort((a, b) {
      final aOptimistic = a.mid < 0;
      final bOptimistic = b.mid < 0;
      final aSending =
          aOptimistic && _statuses[a.mid] == MessageSendStatus.sending;
      final bSending =
          bOptimistic && _statuses[b.mid] == MessageSendStatus.sending;
      if (aSending != bSending) return aSending ? -1 : 1;
      if (aSending && bSending) {
        final time = b.createdAt.compareTo(a.createdAt);
        return time != 0 ? time : a.mid.compareTo(b.mid);
      }
      final aOrder = aOptimistic ? (_localOrderAnchors[a.mid] ?? 0) : a.mid;
      final bOrder = bOptimistic ? (_localOrderAnchors[b.mid] ?? 0) : b.mid;
      final order = bOrder.compareTo(aOrder);
      if (order != 0) return order;
      if (aOptimistic && bOptimistic) {
        final time = b.createdAt.compareTo(a.createdAt);
        return time != 0 ? time : a.mid.compareTo(b.mid);
      }
      // A local send follows its anchor, before the next server message.
      if (aOptimistic) return -1;
      if (bOptimistic) return 1;
      return b.mid.compareTo(a.mid);
    });
    return out;
  }

  void _acknowledgeOrder(
      ChatMessage placeholder, int realMid, List<ChatMessage> rows) {
    for (final row in rows) {
      if (row.mid < 0 &&
          row.mid != placeholder.mid &&
          (row.createdAt > placeholder.createdAt ||
              (row.createdAt == placeholder.createdAt &&
                  row.mid < placeholder.mid))) {
        final anchor = _localOrderAnchors[row.mid] ?? 0;
        if (realMid > anchor) _localOrderAnchors[row.mid] = realMid;
      }
    }
    _localOrderAnchors.remove(placeholder.mid);
  }

  void _confirmSent(int tempMid, ChatMessage confirmed) {
    _statuses.remove(tempMid);
    _statuses[confirmed.mid] = MessageSendStatus.sent;
    final current = _messages ?? const <ChatMessage>[];
    if (!current.any((m) => m.mid == tempMid)) return;
    _acknowledgeOrder(
        current.firstWhere((m) => m.mid == tempMid), confirmed.mid, current);
    // History or SSE may already carry the authoritative row. Preserve it,
    // remove the placeholder, and sort by server mid after HTTP confirmation.
    final rows = current.where((m) => m.mid != tempMid).toList();
    if (!rows.any((m) => m.mid == confirmed.mid)) rows.add(confirmed);
    final next = _sortedNewestFirst(rows);
    _seenMids.add(confirmed.mid);
    _publish(next);
    _persist();
    _cache?.deleteMid(target, tempMid);
  }

  void _persist() {
    final snapshot = _messages;
    if (snapshot != null) _cache?.scheduleWrite(target, snapshot);
  }

  int? _currentUid() {
    final authState = ref.read(authControllerProvider).valueOrNull;
    if (authState is AuthStateAuthenticated) return authState.user.uid;
    return null;
  }

  Future<List<ChatMessage>> _loadHistory({int? beforeMid}) async {
    try {
      return await ref
          .read(messageApiProvider)
          .getHistory(target, beforeMid: beforeMid, limit: _initialLimit);
    } catch (_) {
      // awaits live server; falls back to empty list when offline
      return [];
    }
  }

  /// Optimistically insert a sent message; flip status on server ack or failure.
  /// [mentions] (uids referenced via ` @{uid} ` tokens, group chats only) is
  /// carried in `properties.mentions` for both the optimistic row and the
  /// outgoing request.
  Future<void> sendText(
    String text, {
    List<int>? mentions,
    bool markdown = false,
  }) async {
    final generation = _generation;
    final currentUid = _currentUid() ?? -1;
    final tempMid = -DateTime.now().microsecondsSinceEpoch;
    final properties = <String, dynamic>{
      'local_id': -tempMid,
      if (mentions != null && mentions.isNotEmpty) 'mentions': mentions,
    };

    final optimistic = ChatMessage(
      mid: tempMid,
      fromUid: currentUid,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      target: target,
      detail: MessageDetail.normal(
        contentType: markdown ? 'text/markdown' : 'text/plain',
        content: text,
        properties: properties,
        expiresIn: _outgoingExpiresIn(),
      ),
    );

    final current = _messages ?? [];
    _statuses[tempMid] = MessageSendStatus.sending;
    _publish([optimistic, ...current]);
    AppLog.d(
      LogTag.chat,
      () =>
          '💬 sendText optimistic: tempMid=$tempMid uid=$currentUid count=${current.length + 1}',
    );

    try {
      final int realMid;
      if (markdown) {
        realMid = await ref
            .read(messageApiProvider)
            .sendMarkdown(target, text, mentions: mentions, localId: -tempMid);
      } else {
        realMid = await ref
            .read(messageApiProvider)
            .sendText(target, text, mentions: mentions, localId: -tempMid);
      }

      // Replace placeholder with server-confirmed mid.
      if (generation != _generation) return;
      _confirmSent(
          tempMid,
          optimistic.copyWith(
              mid: realMid, createdAt: DateTime.now().millisecondsSinceEpoch));
    } catch (_) {
      if (generation != _generation) return;
      _markSendFailed(tempMid);
    }
  }

  /// Optimistically insert an image/file message backed by local [bytes];
  /// upload + send in the background, then upgrade the placeholder to the
  /// server-confirmed mid + path. Mirrors [sendText]'s optimistic pattern but
  /// for `vocechat/file` content.
  Future<void> sendImage({
    required Uint8List bytes,
    required String filename,
    String? contentType,
  }) =>
      _sendAttachment(
        bytes: bytes,
        filename: filename,
        contentType: contentType,
      );

  /// Send audio recorded by the client as a voice message. Selecting an audio
  /// file still uses [sendImage] and preserves the ordinary attachment style.
  Future<void> sendVoiceMessage({
    required Uint8List bytes,
    required String filename,
  }) =>
      _sendAttachment(
        bytes: bytes,
        filename: filename,
        contentType: 'audio/mp4',
        isVoiceMessage: true,
      );

  Future<void> _sendAttachment({
    required Uint8List bytes,
    required String filename,
    String? contentType,
    bool isVoiceMessage = false,
  }) async {
    final generation = _generation;
    final currentUid = _currentUid() ?? -1;
    final tempMid = -DateTime.now().microsecondsSinceEpoch;
    // local_id doubles as the dedup key the server echoes back via X-Properties
    // (see _findOptimisticMatch). Use a stable positive int.
    final localId = -tempMid;

    final prepared = await AttachmentPreparer.prepare(
        bytes: bytes, filename: filename, contentType: contentType);
    if (generation != _generation) return;
    bytes = prepared.bytes;
    filename = prepared.filename;
    contentType = prepared.contentType;

    // Always resolve a concrete content_type: the optimistic row renders by
    // properties['content_type'], and a missing/empty value makes _isImage()
    // false → the image would wrongly render as a generic file card until the
    // server echo arrives. Infer from filename + magic bytes when not given.
    final resolvedType =
        contentType ?? MessageApi.inferContentType(filename, bytes: bytes);

    filename = MessageApi.resolveFilename(
      filename,
      bytes: bytes,
      contentType: resolvedType,
    );

    final dims = isVoiceMessage ? null : await _decodeImageSize(bytes);
    if (generation != _generation) return;

    final properties = <String, dynamic>{
      'name': filename,
      'content_type': resolvedType,
      'size': bytes.length,
      if (dims != null) 'width': dims.$1,
      if (dims != null) 'height': dims.$2,
      'local_id': localId,
    };

    final optimistic = ChatMessage(
      mid: tempMid,
      fromUid: currentUid,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      target: target,
      detail: MessageDetail.normal(
        contentType: isVoiceMessage ? 'vocechat/audio' : 'vocechat/file',
        // Placeholder content; the real {"path": ...} arrives via the echo.
        content: jsonEncode({'path': 'local:$localId'}),
        properties: properties,
        expiresIn: _outgoingExpiresIn(),
      ),
    );

    _localAttachments[tempMid] = bytes;
    _pendingFiles[tempMid] = _PendingFile(
      bytes: bytes,
      filename: filename,
      contentType: resolvedType,
      isVoiceMessage: isVoiceMessage,
      localId: localId,
      width: dims?.$1,
      height: dims?.$2,
    );

    final current = _messages ?? [];
    _statuses[tempMid] = MessageSendStatus.sending;
    _progress[tempMid] = 0.0;
    _publish([optimistic, ...current]);

    await _runFileUpload(tempMid, _pendingFiles[tempMid]!);
  }

  /// Shared attachment upload/confirm path, including retries of recordings.
  Future<void> _runFileUpload(int tempMid, _PendingFile pending) async {
    final generation = _generation;
    // Throttle progress emissions: byte-level callbacks fire very often and a
    // full state rebuild per byte would hitch the list. Only emit when the
    // rounded percentage advances.
    int lastPct = -1;
    void onProgress(int sent, int total) {
      if (generation != _generation) return;
      if (total <= 0) return;
      final ratio = sent / total;
      final pct = (ratio * 100).floor();
      if (pct == lastPct) return;
      lastPct = pct;
      // Cap optimistic progress at 0.99 — the row only flips to "sent" once the
      // follow-up send request returns, so never show a full 100% mid-flight.
      _progress[tempMid] = ratio.clamp(0.0, 0.99);
      final snap = _messages;
      if (snap != null) _publish(List.from(snap));
    }

    try {
      final result = await ref.read(messageApiProvider).uploadBytesAndSend(
            target,
            bytes: pending.bytes,
            filename: pending.filename,
            contentType: pending.contentType,
            isVoiceMessage: pending.isVoiceMessage,
            width: pending.width,
            height: pending.height,
            localId: pending.localId,
            onSendProgress: onProgress,
          );

      // Upgrade placeholder → confirmed. Swap content to the real server path
      // and DROP the local preview bytes + progress so the row now renders via
      // the network-backed _ImageBubble — identical to a received image
      // (tap-to-fullscreen, thumbnail, etc.). The brief thumbnail load is
      // covered by _ImageBubble's own spinner placeholder.
      if (generation != _generation) return;
      _statuses.remove(tempMid);
      _statuses[result.mid] = MessageSendStatus.sent;
      final after = _messages ?? [];
      final idx = after.indexWhere((m) => m.mid == tempMid);
      if (idx >= 0) {
        final placeholder = after[idx];
        final confirmed = placeholder.copyWith(
          mid: result.mid,
          createdAt: DateTime.now().millisecondsSinceEpoch,
          detail: MessageDetail.normal(
            contentType:
                pending.isVoiceMessage ? 'vocechat/audio' : 'vocechat/file',
            content: jsonEncode({'path': result.path}),
            properties: _propertiesOf(placeholder),
            expiresIn: _outgoingExpiresIn(),
          ),
        );
        _localAttachments.remove(tempMid);
        _pendingFiles.remove(tempMid);
        _progress.remove(tempMid);
        _confirmSent(tempMid, confirmed);
      }
      _progress.remove(tempMid);
    } catch (_) {
      if (generation != _generation) return;
      _markSendFailed(tempMid);
    }
  }

  void _markSendFailed(int tempMid) {
    final snapshot = _messages;
    // An SSE acknowledgement may already have replaced this placeholder.
    if (snapshot == null || !snapshot.any((m) => m.mid == tempMid)) return;
    _statuses[tempMid] = MessageSendStatus.failed;
    _progress.remove(tempMid);
    final next = _sortedNewestFirst(snapshot);
    _publish(next);
    _persist();
  }

  static Map<String, dynamic>? _propertiesOf(ChatMessage m) {
    return switch (m.detail) {
      NormalMessageDetail(properties: final p) => p,
      ReplyMessageDetail(properties: final p) => p,
      _ => null,
    };
  }

  /// Decode image pixel dimensions from raw bytes via dart:ui (no extra dep).
  /// Returns null for non-images / undecodable bytes.
  Future<(int, int)?> _decodeImageSize(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final w = frame.image.width;
      final h = frame.image.height;
      frame.image.dispose();
      codec.dispose();
      if (w <= 0 || h <= 0) return null;
      return (w, h);
    } catch (_) {
      return null;
    }
  }

  /// Retry a previously failed send identified by [tempMid].
  Future<void> retrySend(int tempMid) async {
    final generation = _generation;
    if (!canRetrySend(tempMid)) return;
    // File retry: re-run the upload from the cached bytes.
    final pendingFile = _pendingFiles[tempMid];
    if (pendingFile != null) {
      _statuses[tempMid] = MessageSendStatus.sending;
      _progress[tempMid] = 0.0;
      final snap = _messages;
      if (snap != null) _publish(List.from(snap));
      await _runFileUpload(tempMid, pendingFile);
      return;
    }

    final current = _messages ?? [];
    final msg = current.firstWhere(
      (m) => m.mid == tempMid,
      orElse: () => throw StateError('Message $tempMid not found'),
    );
    final detail = msg.detail;
    if (detail is! NormalMessageDetail) return;

    _statuses[tempMid] = MessageSendStatus.sending;
    final snapshot = _messages;
    if (snapshot != null) _publish(List.from(snapshot));

    try {
      final isMarkdown = detail.contentType == 'text/markdown';
      final localId = _localIdOf(msg);
      final mentions = (detail.properties?['mentions'] as List?)
          ?.whereType<num>()
          .map((uid) => uid.toInt())
          .toList();
      final int realMid;
      if (isMarkdown) {
        realMid = await ref.read(messageApiProvider).sendMarkdown(
            target, detail.content,
            mentions: mentions, localId: localId);
      } else {
        realMid = await ref.read(messageApiProvider).sendText(
            target, detail.content,
            mentions: mentions, localId: localId);
      }

      if (generation != _generation) return;
      _confirmSent(
          tempMid,
          msg.copyWith(
              mid: realMid, createdAt: DateTime.now().millisecondsSinceEpoch));
    } catch (_) {
      if (generation != _generation) return;
      _markSendFailed(tempMid);
    }
  }

  /// Fetch contiguous history so locating an old pin leaves no gaps in chat.
  Future<bool> ensureMessageLoaded(int mid,
      {bool Function()? shouldContinue}) async {
    final generation = _generation;
    while (generation == _generation && (shouldContinue?.call() ?? true)) {
      final rows = state.valueOrNull ?? const <ChatMessage>[];
      if (rows.any((m) => m.mid == mid)) return true;
      final oldest = rows.where((m) => m.mid > 0).fold<int?>(
          null, (value, m) => value == null || m.mid < value ? m.mid : value);
      if (mid <= 0 || oldest == null || oldest < mid || !_hasMore) return false;
      final before = _historyBeforeMid;
      await loadMore();
      if (generation != _generation || before == _historyBeforeMid) {
        // Empty pages, failures and non-advancing cursors must not spin.
        return false;
      }
    }
    return false;
  }

  /// Coalesce scrolling and pin-location requests for the same history page.
  Future<void> loadMore() {
    final active = _loadingMoreTask;
    if (active != null) return active;
    final generation = _generation;
    final task = _loadOlderMessages();
    _loadingMoreTask = task.whenComplete(() {
      if (generation == _generation) _loadingMoreTask = null;
    });
    return _loadingMoreTask!;
  }

  /// Load older messages (pull-up pagination).
  Future<void> _loadOlderMessages() async {
    final generation = _generation;
    if (!_hasMore) return;
    final current = _messages ?? [];
    if (current.isEmpty) return;

    final oldestMid = current.where((m) => m.mid > 0).fold<int?>(
        null, (prev, m) => prev == null || m.mid < prev ? m.mid : prev);
    if (oldestMid == null) return;
    final beforeMid =
        _historyBeforeMid != null && _historyBeforeMid! < oldestMid
            ? _historyBeforeMid!
            : oldestMid;
    try {
      // A failed request must remain retryable; only a successful empty page
      // means we have reached the start of the conversation.
      final olderRaw = await ref
          .read(messageApiProvider)
          .getHistory(target, beforeMid: beforeMid, limit: _initialLimit);
      if (generation != _generation) return;
      if (olderRaw.isEmpty) {
        _hasMore = false;
        return;
      }
      _historyBeforeMid = olderRaw.fold<int>(
          beforeMid, (mid, m) => m.mid > 0 && m.mid < mid ? m.mid : mid);
      final older = olderRaw
          .where((m) => m.detail is! ReactionMessageDetail)
          .toList(growable: false);
      if (older.isNotEmpty) {
        // Filter out any older messages already in state (the SSE replay /
        // history boundary can overlap). Track new mids in the dedup set.
        final fresh = <ChatMessage>[];
        for (final m in older) {
          if (m.mid > 0 && _seenMids.contains(m.mid)) continue;
          fresh.add(m);
          if (m.mid > 0) _seenMids.add(m.mid);
        }
        if (fresh.isNotEmpty) {
          // Older rows append at the tail, but re-sort the whole list so the
          // pagination boundary can't leave an out-of-order seam.
          final latest = _messages ?? const <ChatMessage>[];
          final next = _sortedNewestFirst([...latest, ...fresh]);
          _publish(next);
          _persist();
        }
      }
    } catch (_) {
      // awaits live server; falls back gracefully
    }
  }
}

/// Cached pending file upload for optimistic send + retry.
class _PendingFile {
  const _PendingFile({
    required this.bytes,
    required this.filename,
    required this.contentType,
    required this.isVoiceMessage,
    required this.localId,
    this.width,
    this.height,
  });

  final Uint8List bytes;
  final String filename;
  final String? contentType;
  final bool isVoiceMessage;
  final int localId;
  final int? width;
  final int? height;
}
