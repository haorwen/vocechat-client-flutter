import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/account_store.dart';
import '../../../core/utils/safe_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/voce_dialog.dart';
import '../../auth/data/passkey_api.dart';
import '../../auth/data/passkey_platform.dart';

final _accountPasskeysProvider =
    FutureProvider.autoDispose.family<List<AccountPasskey>, String>(
  (ref, accountId) => ref.watch(passkeyApiProvider).list(),
);

class PasskeySettingsCard extends ConsumerStatefulWidget {
  const PasskeySettingsCard({super.key});

  @override
  ConsumerState<PasskeySettingsCard> createState() =>
      _PasskeySettingsCardState();
}

class _PasskeySettingsCardState extends ConsumerState<PasskeySettingsCard> {
  bool _busy = false;

  bool _isCurrent(String accountId) =>
      mounted &&
      ref.read(accountStoreProvider).valueOrNull?.currentAccountId == accountId;

  Future<void> _operate(
    String accountId,
    Future<void> Function(PasskeyApi) operation,
  ) async {
    if (_busy || !_isCurrent(accountId)) return;
    final messenger = ScaffoldMessenger.of(context);
    final failure = AppL10n.of(context).passkeysPlatformFailed;
    setState(() => _busy = true);
    try {
      await operation(ref.read(passkeyApiProvider));
      if (_isCurrent(accountId)) {
        ref.invalidate(_accountPasskeysProvider(accountId));
      }
    } catch (error) {
      if (!_isCurrent(accountId) ||
          (error is PlatformException && error.code == 'cancelled')) {
        return;
      }
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(failure)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _register(String accountId) async {
    final l = AppL10n.of(context);
    var name = '';
    final form = GlobalKey<FormState>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.passkeysAdd),
        content: Form(
          key: form,
          child: TextFormField(
            autofocus: true,
            maxLength: 80,
            decoration: InputDecoration(labelText: l.passkeysName),
            onChanged: (value) => name = value.trim(),
            validator: (_) => name.isEmpty ? l.registerNameRequired : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.actionCancel),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState?.validate() == true) {
                Navigator.of(context).pop(true);
              }
            },
            child: Text(l.passkeysAdd),
          ),
        ],
      ),
    );
    if (confirmed != true || !_isCurrent(accountId)) return;
    final native = ref.read(passkeyPlatformProvider);
    await _operate(accountId, (api) async {
      final challenge = await api.startRegistration(name);
      if (!_isCurrent(accountId)) return;
      final attestation = await native.register(challenge.publicKey);
      if (!_isCurrent(accountId)) return;
      await api.finishRegistration(challenge.id, name, attestation);
    });
  }

  Future<void> _delete(String accountId, AccountPasskey passkey) async {
    final l = AppL10n.of(context);
    final confirmed = await showVoceConfirm(
      context: context,
      title: l.passkeysRemove,
      body: l.passkeysRemoveConfirm,
      confirmLabel: l.passkeysRemove,
      cancelLabel: l.actionCancel,
      danger: true,
    );
    if (confirmed != true || !_isCurrent(accountId)) return;
    await _operate(accountId, (api) => api.delete(passkey.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    if (!passkeyReleaseEnabled) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.fingerprint),
          title: Text(l.passkeysTitle),
          subtitle: Text(l.comingSoon),
        ),
      );
    }

    final accountId = ref.watch(accountStoreProvider.select(
      (state) => state.valueOrNull?.currentAccountId,
    ));
    if (accountId == null) return const SizedBox.shrink();

    final request = _accountPasskeysProvider(accountId);
    final results = ref.watch(request);
    final available =
        ref.watch(nativePasskeysAvailableProvider).valueOrNull == true;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.passkeysTitle,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            results.when(
              data: (keys) => keys.isEmpty
                  ? Text(l.passkeysEmpty)
                  : Column(
                      children: [
                        for (final key in keys)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(safeText(key.name)),
                            subtitle: key.createdAt == null
                                ? null
                                : Text(MaterialLocalizations.of(context)
                                    .formatCompactDate(
                                        key.createdAt!.toLocal())),
                            trailing: IconButton(
                              tooltip: l.passkeysRemove,
                              onPressed:
                                  _busy ? null : () => _delete(accountId, key),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ),
                      ],
                    ),
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => TextButton(
                onPressed: () => ref.invalidate(request),
                child: Text(l.actionRetry),
              ),
            ),
            if (available)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: _busy ? null : () => _register(accountId),
                  icon: const Icon(Icons.add),
                  label: Text(l.passkeysAdd),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(l.passkeysSetupUnavailable),
              ),
          ],
        ),
      ),
    );
  }
}
