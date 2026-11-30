import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/privacy/email_privacy_provider.dart';
import '../../../core/storage/server_store.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/safe_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/voce_avatar.dart';
import '../../contacts/application/contact_actions.dart';
import '../../contacts/application/contacts_provider.dart';
import '../../contacts/application/user_directory_provider.dart';
import 'user_profile_actions.dart';

/// Opens a profile card for [uid] — mirrors the web reference's clickable
/// avatar popover (`components/Message/index.tsx` + `components/Profile`):
/// avatar, name, uid tag, email when known, and a Message action that opens
/// the DM. Shown as a centered card on wide layouts, a bottom sheet on
/// narrow ones.
Future<void> showUserProfileOverlay(BuildContext context, {required int uid}) {
  final isWide = MediaQuery.sizeOf(context).width >= 700;
  if (isWide) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.18),
      builder: (ctx) => Center(
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: _UserProfileCard(uid: uid),
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: _UserProfileCard(uid: uid, narrow: true),
    ),
  );
}

class _UserProfileCard extends ConsumerWidget {
  const _UserProfileCard({required this.uid, this.narrow = false});

  final int uid;
  final bool narrow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final userDir = ref.watch(userDirectoryProvider).valueOrNull ?? const {};
    final contacts = ref.watch(contactsProvider).valueOrNull ?? const [];
    final contact = contacts.where((c) => c.uid == uid).firstOrNull ??
        ref.watch(contactRelationshipsProvider).asData?.value[uid]?.user;
    final serverState = ref.watch(serverStoreProvider).valueOrNull;
    final baseUrl = serverState?.servers
            .where((s) => s.id == serverState.currentServerId)
            .firstOrNull
            ?.baseUrl ??
        '';

    final user = userDir[uid];
    final name = user?.name ?? contact?.name ?? l.chatUserFallback(uid);
    String? avatarUrl;
    final avatarTime = user?.avatarUpdatedAt ?? contact?.avatarUpdatedAt ?? 0;
    if (avatarTime > 0 && baseUrl.isNotEmpty) {
      avatarUrl = '$baseUrl/api/resource/avatar?uid=$uid&t=$avatarTime';
    }
    final email =
        ref.watch(emailPrivacyProvider).redact ? null : contact?.email;

    return Container(
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: narrow
            ? const BorderRadius.vertical(top: Radius.circular(16))
            : BorderRadius.circular(16),
        boxShadow: narrow
            ? const []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VoceAvatar(name: safeText(name), imageUrl: avatarUrl, size: 80),
          const SizedBox(height: 12),
          Text(
            safeText(name),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTokens.gray800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '#$uid',
            style: TextStyle(fontSize: 13, color: AppTokens.gray400),
          ),
          if (email != null && email.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              safeText(email),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: AppTokens.gray400),
            ),
          ],
          const SizedBox(height: 20),
          UserProfileActions(
            key: ValueKey(uid),
            uid: uid,
            email: email,
            isAdmin: contact?.isAdmin ?? false,
            isBot: contact?.bot ?? false,
            closeBeforeChat: true,
          ),
        ],
      ),
    );
  }
}
