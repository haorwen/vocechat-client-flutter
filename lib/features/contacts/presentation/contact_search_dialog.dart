import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/privacy/email_privacy_provider.dart';
import '../../../core/storage/server_store.dart';
import '../../../core/utils/safe_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/email_validator.dart';
import '../../../shared/widgets/voce_avatar.dart';
import '../../profile/presentation/user_profile_actions.dart';
import '../application/contact_actions.dart';
import '../application/contacts_provider.dart';

Future<void> showContactSearch(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const ContactSearchDialog(),
  );
}

class ContactSearchDialog extends ConsumerStatefulWidget {
  const ContactSearchDialog({super.key});

  @override
  ConsumerState<ContactSearchDialog> createState() =>
      _ContactSearchDialogState();
}

class _ContactSearchDialogState extends ConsumerState<ContactSearchDialog> {
  final _form = GlobalKey<FormState>();
  final _keyword = TextEditingController();
  ContactSearchType _type = ContactSearchType.name;
  ContactInfo? _result;
  bool _searching = false;
  bool _searched = false;
  String? _error;

  @override
  void dispose() {
    _keyword.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_searching || !(_form.currentState?.validate() ?? false)) return;
    final l = AppL10n.of(context);
    final session = ref.read(emailPrivacyProvider).session;
    setState(() {
      _searching = true;
      _searched = false;
      _result = null;
      _error = null;
    });
    try {
      final result = await ref
          .read(contactActionsApiProvider)
          .search(_type, _keyword.text.trim());
      if (!mounted || session != ref.read(emailPrivacyProvider).session) return;
      setState(() {
        _result = ref.read(emailPrivacyProvider).redact
            ? result?.withEmail(null)
            : result;
        _searched = true;
      });
    } on DioException catch (error) {
      if (!mounted || session != ref.read(emailPrivacyProvider).session) return;
      setState(() => _error = switch (error.response?.statusCode) {
            403 => l.contactsSearchDisabled,
            404 => l.contactsUserNotFound,
            _ => l.contactsSearchFailed,
          });
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  String? _validate(String? value, AppL10n l) {
    final keyword = value?.trim() ?? '';
    if (keyword.isEmpty) return l.contactsSearchRequired;
    if (_type == ContactSearchType.id && (int.tryParse(keyword) ?? 0) <= 0) {
      return l.contactsSearchInvalidId;
    }
    if (_type == ContactSearchType.email && !isValidEmail(keyword)) {
      return l.loginEmailInvalid;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final privacy = ref.watch(emailPrivacyProvider);
    ref.listen(emailPrivacyProvider, (previous, current) {
      if (previous?.session != current.session) {
        setState(() {
          _result = null;
          _searched = false;
          _error = null;
          _keyword.clear();
        });
      } else if (current.redact && _result != null) {
        setState(() => _result = _result?.withEmail(null));
      }
    });
    final servers = ref.watch(serverStoreProvider).valueOrNull;
    final baseUrl = servers?.servers
        .where((server) => server.id == servers.currentServerId)
        .firstOrNull
        ?.baseUrl;
    final result = _result;

    return AlertDialog(
      scrollable: true,
      title: Text(l.contactsFindUser),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<ContactSearchType>(
                value: _type,
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                    value: ContactSearchType.name,
                    child: Text(l.contactsSearchByName),
                  ),
                  DropdownMenuItem(
                    value: ContactSearchType.email,
                    child: Text(l.contactsSearchByEmail),
                  ),
                  DropdownMenuItem(
                    value: ContactSearchType.id,
                    child: Text(l.contactsSearchById),
                  ),
                ],
                onChanged: _searching
                    ? null
                    : (value) {
                        if (value == null) return;
                        setState(() {
                          _type = value;
                          _keyword.clear();
                          _searched = false;
                          _result = null;
                          _error = null;
                        });
                      },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: ValueKey(_type),
                controller: _keyword,
                autofocus: true,
                enabled: !_searching,
                keyboardType: switch (_type) {
                  ContactSearchType.email => TextInputType.emailAddress,
                  ContactSearchType.id => TextInputType.number,
                  ContactSearchType.name => TextInputType.text,
                },
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  labelText: l.actionSearch,
                  suffixIcon: IconButton(
                    tooltip: l.actionSearch,
                    onPressed: _searching ? null : _search,
                    icon: const Icon(Icons.search),
                  ),
                ),
                onFieldSubmitted: (_) => _search(),
                validator: (value) => _validate(value, l),
              ),
              if (_searching)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: LinearProgressIndicator(),
                ),
              if (_error != null || (_searched && result == null))
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(_error ?? l.contactsUserNotFound),
                ),
              if (result != null) ...[
                const SizedBox(height: 20),
                VoceAvatar(
                  name: safeText(result.name),
                  imageUrl: baseUrl == null ||
                          (result.avatarUpdatedAt ?? 0) <= 0
                      ? null
                      : '$baseUrl/api/resource/avatar?uid=${result.uid}&t=${result.avatarUpdatedAt}',
                  size: 52,
                ),
                const SizedBox(height: 8),
                Text('${safeText(result.name)}  #${result.uid}'),
                const SizedBox(height: 8),
                UserProfileActions(
                  key: ValueKey(result.uid),
                  uid: result.uid,
                  email: privacy.redact ? null : result.email,
                  isAdmin: result.isAdmin,
                  isBot: result.bot,
                  closeBeforeChat: true,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.actionClose),
        ),
      ],
    );
  }
}
