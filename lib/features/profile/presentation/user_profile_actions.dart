import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/privacy/email_privacy_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/safe_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/voce_dialog.dart';
import '../../auth/application/auth_controller.dart';
import '../../channels/application/pending_chat_selection.dart';
import '../../contacts/application/contact_actions.dart';
import '../../messages/domain/message_models.dart';
import '../../voice/application/voice_controller.dart';
import '../../voice/presentation/voice_entry_button.dart';

enum _ProfileAction { add, remove, block, unblock, copyEmail, remark }

class UserProfileActions extends ConsumerStatefulWidget {
  const UserProfileActions({
    super.key,
    required this.uid,
    this.email,
    this.isBot = false,
    this.isAdmin = false,
    this.closeBeforeChat = false,
  });

  final int uid;
  final String? email;
  final bool isBot;
  final bool isAdmin;
  final bool closeBeforeChat;

  @override
  ConsumerState<UserProfileActions> createState() => _UserProfileActionsState();
}

class _UserProfileActionsState extends ConsumerState<UserProfileActions> {
  bool _working = false;

  void _openChat() {
    final router = GoRouter.of(context);
    final uid = widget.uid;
    final isWide = MediaQuery.sizeOf(context).width >= 700;
    if (widget.closeBeforeChat) Navigator.of(context).pop();
    if (isWide) {
      ref.read(pendingChatSelectionProvider.notifier).request('u-$uid');
      router.go('/home');
    } else {
      router.go('/home/chat/u-$uid');
    }
  }

  Future<void> _startCall() async {
    if (ref.read(voiceControllerProvider) != null) return;
    final messenger = ScaffoldMessenger.of(context);
    final failure = AppL10n.of(context).voiceStartFailed;
    final call = ref.read(voiceControllerProvider.notifier);
    final target = MessageTarget.user(uid: widget.uid);
    _openChat();
    try {
      await call.join(target);
    } catch (_) {
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(failure)));
      }
    }
  }

  Future<void> _perform(_ProfileAction action) async {
    if (_working) return;
    final l = AppL10n.of(context);
    final uid = widget.uid;
    final session = ref.read(emailPrivacyProvider).session;
    if (action == _ProfileAction.copyEmail) {
      final email = widget.email;
      if (email == null || ref.read(emailPrivacyProvider).redact) return;
      try {
        await Clipboard.setData(ClipboardData(text: email));
        if (mounted) _show(l.contactsEmailCopied);
      } catch (_) {
        if (mounted) _show(l.contactsUpdateFailed);
      }
      return;
    }

    setState(() => _working = true);
    try {
      if (action == _ProfileAction.remark) {
        var value = ref.read(contactRemarksProvider)[uid] ?? '';
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l.contactsEditRemark),
            content: TextFormField(
              initialValue: value,
              autofocus: true,
              maxLength: 64,
              onChanged: (text) => value = text,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l.actionCancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l.chatEditSave),
              ),
            ],
          ),
        );
        if (!mounted ||
            confirmed != true ||
            session != ref.read(emailPrivacyProvider).session) {
          return;
        }
        final remark = value.trim();
        await ref.read(contactActionsApiProvider).setRemark(uid, remark);
        if (mounted && session == ref.read(emailPrivacyProvider).session) {
          ref.read(contactRemarksProvider.notifier).apply(uid, remark);
        }
        return;
      }

      if (action == _ProfileAction.block || action == _ProfileAction.remove) {
        final block = action == _ProfileAction.block;
        final confirmed = await showVoceConfirm(
          context: context,
          title: block ? l.contactsBlock : l.contactsRemove,
          body: block ? l.contactsBlockConfirm : l.contactsRemoveConfirm,
          confirmLabel: block ? l.contactsBlock : l.contactsRemove,
          cancelLabel: l.actionCancel,
          danger: true,
        );
        if (confirmed != true) return;
      }
      if (!mounted || session != ref.read(emailPrivacyProvider).session) return;
      final contactAction = ContactAction.values.byName(action.name);
      await ref
          .read(contactActionsApiProvider)
          .updateStatus(uid, contactAction);
      if (!mounted || session != ref.read(emailPrivacyProvider).session) return;
      ref.invalidate(contactRelationshipsProvider);
      _show(l.contactsUpdated);
    } on DioException catch (error) {
      if (!mounted || session != ref.read(emailPrivacyProvider).session) return;
      _show(action == _ProfileAction.add && error.response?.statusCode == 403
          ? l.contactsAddDisabled
          : l.contactsUpdateFailed);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _show(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final auth = ref.watch(authControllerProvider).valueOrNull;
    if (auth is! AuthStateAuthenticated ||
        widget.uid <= 0 ||
        widget.uid == auth.user.uid) {
      return const SizedBox.shrink();
    }

    final policy = ref.watch(contactPolicyProvider);
    final privacy = ref.watch(emailPrivacyProvider);
    final relationships = ref.watch(contactRelationshipsProvider);
    final relationship = relationships.asData?.value[widget.uid];
    final status = relationship?.status;
    final canMessage =
        (policy.dmEnabled || auth.user.isAdmin || widget.isAdmin) &&
            status != ContactStatus.blocked;
    final showCall = canMessage &&
        !widget.isBot &&
        isVoiceCallingSupported &&
        ref.watch(agoraEnabledProvider).valueOrNull == true;
    final busy = showCall && ref.watch(voiceControllerProvider) != null;
    final canAdd = status == null &&
        relationships.asData != null &&
        !relationships.isLoading &&
        (policy.addEnabled || auth.user.isAdmin);
    final hasEmail = !privacy.redact && (widget.email?.isNotEmpty ?? false);
    final menu = <_ProfileAction, String>{
      if (status == ContactStatus.added && relationship?.user.isAdmin != true)
        _ProfileAction.remove: l.contactsRemove,
      if (relationships.asData != null)
        if (status == ContactStatus.blocked)
          _ProfileAction.unblock: l.contactsUnblock
        else
          _ProfileAction.block: l.contactsBlock,
      _ProfileAction.remark: l.contactsEditRemark,
      if (hasEmail) _ProfileAction.copyEmail: l.contactsCopyEmail,
    };
    final remark =
        ref.watch(contactRemarksProvider.select((v) => v[widget.uid]));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (remark != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(safeText(remark), textAlign: TextAlign.center),
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 4,
          children: [
            if (canMessage)
              FilledButton.tonalIcon(
                icon: const Icon(Icons.chat_bubble_outline, size: 16),
                label: Text(l.contactsMessage),
                onPressed: _openChat,
              ),
            if (showCall)
              OutlinedButton.icon(
                icon: const Icon(Icons.call_outlined, size: 16),
                label: Text(l.contactsCall),
                onPressed: busy ? null : _startCall,
              ),
            if (canAdd)
              OutlinedButton.icon(
                icon: const Icon(Icons.person_add_alt_1, size: 16),
                label: Text(l.contactsAdd),
                onPressed: _working ? null : () => _perform(_ProfileAction.add),
              ),
            PopupMenuButton<_ProfileAction>(
              enabled: !_working && !relationships.isLoading,
              tooltip: l.actionMore,
              onSelected: _perform,
              icon: Icon(Icons.more_horiz, color: AppTokens.primary500),
              itemBuilder: (context) => [
                for (final entry in menu.entries)
                  PopupMenuItem(value: entry.key, child: Text(entry.value)),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
