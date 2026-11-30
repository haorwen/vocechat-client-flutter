import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/privacy/email_privacy_provider.dart';
import '../../../core/storage/server_store.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/safe_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/loading_capsule.dart';
import '../../../shared/widgets/voce_avatar.dart';
import '../../auth/application/auth_controller.dart';
import '../../channels/data/group_api.dart';
import '../../profile/presentation/user_profile_card.dart';
import '../../profile/presentation/user_profile_actions.dart';
import '../application/contact_actions.dart';
import '../application/contacts_provider.dart';
import '../application/presence_provider.dart';
import '../application/user_directory_provider.dart';
import 'contact_search_dialog.dart';

class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  int? _selectedUid;
  bool _creatingInvite = false;

  Future<void> _invite() async {
    final auth = ref.read(authControllerProvider).valueOrNull;
    if (_creatingInvite ||
        auth is! AuthStateAuthenticated ||
        (!auth.user.isAdmin &&
            ref.read(contactPolicyProvider).invitationsRestricted)) {
      return;
    }
    final session = ref.read(emailPrivacyProvider).session;
    final l = AppL10n.of(context);
    setState(() => _creatingInvite = true);
    try {
      final link = await ref.read(groupApiProvider).createInviteLink();
      if (!mounted || session != ref.read(emailPrivacyProvider).session) return;
      final copy = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l.contactsInvite),
          content: SelectableText(link),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l.actionClose),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l.chatActionCopy),
            ),
          ],
        ),
      );
      if (copy != true ||
          !mounted ||
          session != ref.read(emailPrivacyProvider).session) {
        return;
      }
      await Clipboard.setData(ClipboardData(text: link));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.inviteLinkCopied)),
        );
      }
    } catch (_) {
      if (mounted && session == ref.read(emailPrivacyProvider).session) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.contactsInviteFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _creatingInvite = false);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final isWide = constraints.maxWidth >= 700;
      final l = AppL10n.of(context);
      final directory = ref.watch(contactsProvider);
      final privacy = ref.watch(emailPrivacyProvider);
      final policy = ref.watch(contactPolicyProvider);
      final auth = ref.watch(authControllerProvider).valueOrNull;
      final isAdmin = auth is AuthStateAuthenticated && auth.user.isAdmin;
      final remarks = ref.watch(contactRemarksProvider);
      final asyncContacts = policy.verificationEnabled && !isAdmin
          ? ref.watch(contactRelationshipsProvider).whenData((relationships) {
              final contacts = {
                for (final entry in relationships.values)
                  if (entry.status == ContactStatus.added)
                    entry.user.uid: entry.user,
                for (final user
                    in directory.valueOrNull ?? const <ContactInfo>[])
                  if (user.isAdmin) user.uid: user,
              };
              return contacts.values.toList()
                ..sort((a, b) => a.name.compareTo(b.name));
            })
          : directory;

      Widget listPanel = Container(
        width: isWide ? 268 : double.infinity,
        decoration: BoxDecoration(
          color: AppTokens.surface,
          border: isWide
              ? Border(
                  right: BorderSide(color: AppTokens.gray200, width: 1),
                )
              : null,
        ),
        child: Column(
          children: [
            _ContactsHeader(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              onSearch: policy.searchEnabled || isAdmin
                  ? () => showContactSearch(context)
                  : null,
              showInvite: auth is AuthStateAuthenticated &&
                  (isAdmin || !policy.invitationsRestricted),
              onInvite: _creatingInvite ? null : _invite,
            ),
            Expanded(
              child: asyncContacts.when(
                loading: () => Center(
                  child: LoadingCapsule(label: l.contactsLoading),
                ),
                error: (e, _) =>
                    Center(child: Text(safeText(l.errorPrefix(e.toString())))),
                data: (allContacts) {
                  final q = _query.trim().toLowerCase();
                  final filtered = q.isEmpty
                      ? allContacts
                      : allContacts
                          .where((c) =>
                              c.name.toLowerCase().contains(q) ||
                              (!privacy.redact &&
                                  c.email.toLowerCase().contains(q)) ||
                              (remarks[c.uid]?.toLowerCase().contains(q) ??
                                  false) ||
                              c.uid.toString() == q ||
                              '#${c.uid}' == q)
                          .toList();

                  final bots = filtered.where((c) => c.bot).toList();
                  final contacts =
                      filtered.where((c) => !bots.contains(c)).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(
                        l.contactsEmpty,
                        style:
                            TextStyle(color: AppTokens.gray500, fontSize: 13),
                      ),
                    );
                  }

                  return ListView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    children: [
                      if (bots.isNotEmpty) ...[
                        _SectionLabel(l.contactsSectionBot(bots.length)),
                        ...bots.map((c) => _ContactTile(
                              contact: privacy.redact ? c.withEmail(null) : c,
                              isBot: true,
                              isSelected: isWide && _selectedUid == c.uid,
                              onTap: () => _onContactTap(context, c, isWide),
                            )),
                        const SizedBox(height: 4),
                      ],
                      if (contacts.isNotEmpty) ...[
                        _SectionLabel(
                            l.contactsSectionContact(contacts.length)),
                        ...contacts.map((c) => _ContactTile(
                              contact: privacy.redact ? c.withEmail(null) : c,
                              isBot: false,
                              isSelected: isWide && _selectedUid == c.uid,
                              onTap: () => _onContactTap(context, c, isWide),
                            )),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      );

      if (!isWide) {
        return listPanel;
      }

      // Wide: side-by-side panel with profile/empty placeholder.
      final selectedContact = asyncContacts.valueOrNull
          ?.where((c) => c.uid == _selectedUid)
          .firstOrNull;
      return Row(
        children: [
          listPanel,
          Expanded(
            child: selectedContact != null
                ? _ContactProfile(
                    key: ValueKey(selectedContact.uid),
                    contact: privacy.redact
                        ? selectedContact.withEmail(null)
                        : selectedContact,
                  )
                : const _ContactsEmptyState(),
          ),
        ],
      );
    });
  }

  void _onContactTap(BuildContext context, ContactInfo c, bool isWide) {
    if (isWide) {
      setState(() => _selectedUid = c.uid);
    } else {
      showUserProfileOverlay(context, uid: c.uid);
    }
  }
}

// ---------------------------------------------------------------------------
// _ContactsHeader — pill search + add button.
// ---------------------------------------------------------------------------

class _ContactsHeader extends StatelessWidget {
  const _ContactsHeader({
    required this.controller,
    required this.onChanged,
    required this.onSearch,
    required this.showInvite,
    required this.onInvite,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSearch;
  final bool showInvite;
  final VoidCallback? onInvite;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border(
          bottom: BorderSide(color: AppTokens.gray200, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppTokens.gray100,
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                textAlignVertical: TextAlignVertical.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTokens.gray700,
                ),
                decoration: InputDecoration(
                  hintText: l.contactsSearch,
                  hintStyle: TextStyle(
                    color: AppTokens.gray400,
                    fontSize: 14,
                  ),
                  prefixIcon:
                      Icon(Icons.search, size: 18, color: AppTokens.gray400),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 36, minHeight: 0),
                  border: InputBorder.none,
                  isCollapsed: true,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          if (onSearch != null)
            IconButton(
              icon: Icon(Icons.person_search_outlined,
                  size: 22, color: AppTokens.gray500),
              onPressed: onSearch,
              tooltip: l.contactsFindUser,
            ),
          if (showInvite)
            IconButton(
              icon: Icon(Icons.person_add_alt_1,
                  size: 22, color: AppTokens.gray500),
              onPressed: onInvite,
              tooltip: l.contactsInvite,
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _SectionLabel — uppercase BOT - 3 / CONTACT - 47 label rows.
// ---------------------------------------------------------------------------

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTokens.gray500,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _ContactTile — Figma "Contacts / Item" with 32px avatar.
// Bots show a robot indicator overlay; people show a green status dot.
// ---------------------------------------------------------------------------

class _ContactTile extends ConsumerWidget {
  const _ContactTile({
    required this.contact,
    required this.isBot,
    required this.isSelected,
    required this.onTap,
  });

  final ContactInfo contact;
  final bool isBot;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bg = isSelected ? AppTokens.selected : Colors.transparent;

    // Resolve the avatar URL from the user directory + active server.
    final userDir = ref.watch(userDirectoryProvider).valueOrNull ?? const {};
    final serverState = ref.watch(serverStoreProvider).valueOrNull;
    final baseUrl = serverState?.servers
            .where((s) => s.id == serverState.currentServerId)
            .firstOrNull
            ?.baseUrl ??
        '';
    String? avatarUrl;
    final avatarTime =
        userDir[contact.uid]?.avatarUpdatedAt ?? contact.avatarUpdatedAt ?? 0;
    if (avatarTime > 0 && baseUrl.isNotEmpty) {
      avatarUrl =
          '$baseUrl/api/resource/avatar?uid=${contact.uid}&t=$avatarTime';
    }

    final showStatus = ref.watch(showOnlineStatusProvider);
    final presence = ref.watch(presenceProvider);
    final isOnline = presence[contact.uid] ?? false;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        hoverColor: AppTokens.hover,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showUserProfileOverlay(context, uid: contact.uid),
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      VoceAvatar(
                        name: safeText(contact.name),
                        imageUrl: avatarUrl,
                        size: 32,
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: isBot
                            ? Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: AppTokens.gray100,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: AppTokens.surface, width: 1.5),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.smart_toy_outlined,
                                  size: 8,
                                  color: AppTokens.gray600,
                                ),
                              )
                            : showStatus
                                ? Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: isOnline
                                          ? AppTokens.successDot
                                          : AppTokens.gray400,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: AppTokens.surface, width: 2),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  safeText(contact.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppTokens.gray600 : AppTokens.gray700,
                    height: 20 / 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _ContactProfile — right-pane profile preview (mirrors Figma "Profile" card).
// ---------------------------------------------------------------------------

class _ContactProfile extends ConsumerWidget {
  const _ContactProfile({super.key, required this.contact});

  final ContactInfo contact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userDir = ref.watch(userDirectoryProvider).valueOrNull ?? const {};
    final serverState = ref.watch(serverStoreProvider).valueOrNull;
    final baseUrl = serverState?.servers
            .where((s) => s.id == serverState.currentServerId)
            .firstOrNull
            ?.baseUrl ??
        '';
    final avatarTime =
        userDir[contact.uid]?.avatarUpdatedAt ?? contact.avatarUpdatedAt ?? 0;
    final avatarUrl = avatarTime > 0 && baseUrl.isNotEmpty
        ? '$baseUrl/api/resource/avatar?uid=${contact.uid}&t=$avatarTime'
        : null;

    return Container(
      color: AppTokens.surface,
      alignment: Alignment.center,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VoceAvatar(
              name: safeText(contact.name),
              imageUrl: avatarUrl,
              size: 80,
            ),
            const SizedBox(height: 12),
            Text(
              safeText(contact.name),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTokens.gray800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              safeText(contact.email).trim().isEmpty
                  ? '#${contact.uid}'
                  : '@${safeText(contact.email).split('@').first}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: AppTokens.gray400,
                height: 20 / 14,
              ),
            ),
            const SizedBox(height: 24),
            UserProfileActions(
              uid: contact.uid,
              email: contact.email,
              isAdmin: contact.isAdmin,
              isBot: contact.bot,
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactsEmptyState extends StatelessWidget {
  const _ContactsEmptyState();

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return Container(
      color: AppTokens.surface,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTokens.primary50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person_outline,
                size: 30, color: AppTokens.primary500),
          ),
          const SizedBox(height: 16),
          Text(
            l.contactsSelectTitle,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTokens.gray700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.contactsSelectSubtitle,
            style: TextStyle(
              fontSize: 13,
              color: AppTokens.gray500,
            ),
          ),
        ],
      ),
    );
  }
}
