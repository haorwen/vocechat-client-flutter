import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/server_store.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/email_validator.dart';
import '../data/auth_api.dart';

enum EmailLinkPurpose { signIn, signUp, confirmRegistration }

Future<String?> showEmailLinkDialog(
  BuildContext context, {
  required EmailLinkPurpose purpose,
  String initialEmail = '',
}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _EmailLinkDialog(
        purpose: purpose,
        initialEmail: initialEmail,
      ),
    );

/// Accepts the query format used in server emails and the Web client's
/// hash-router format.
String? emailLinkToken(
    String raw, EmailLinkPurpose purpose, Set<String> origins) {
  final uri = Uri.tryParse(raw.trim());
  if (uri == null ||
      !const {'http', 'https'}.contains(uri.scheme) ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      !origins.contains(uri.origin)) {
    return null;
  }
  final fragment = Uri.tryParse(uri.fragment);
  final route = uri.fragment.startsWith('/') ? fragment?.path : uri.path;
  final parameters = {...?fragment?.queryParameters, ...uri.queryParameters};
  final matches = switch (purpose) {
    EmailLinkPurpose.signIn =>
      route == '/login' && parameters['exists'] != 'false',
    EmailLinkPurpose.signUp =>
      route == '/login' && parameters['exists'] != 'true',
    EmailLinkPurpose.confirmRegistration => route == '/register/set_name',
  };
  final token = parameters['magic_token'];
  return matches && token != null && token.isNotEmpty ? token : null;
}

class _EmailLinkDialog extends ConsumerStatefulWidget {
  const _EmailLinkDialog({
    required this.purpose,
    required this.initialEmail,
  });

  final EmailLinkPurpose purpose;
  final String initialEmail;

  @override
  ConsumerState<_EmailLinkDialog> createState() => _EmailLinkDialogState();
}

class _EmailLinkDialogState extends ConsumerState<_EmailLinkDialog> {
  late final _email = TextEditingController(text: widget.initialEmail);
  final _link = TextEditingController();
  bool _busy = false;
  bool _sent = false;
  String? _emailError;
  String? _linkError;

  bool get _confirmation =>
      widget.purpose == EmailLinkPurpose.confirmRegistration;

  @override
  void dispose() {
    _email.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    final l = AppL10n.of(context);
    final email = _email.text.trim();
    if (!isValidEmail(email)) {
      setState(() => _emailError = l.loginEmailInvalid);
      return;
    }
    setState(() {
      _busy = true;
      _emailError = null;
    });
    try {
      await ref.read(authApiProvider).sendLoginMagicLink(email);
      if (mounted) setState(() => _sent = true);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _emailError = switch (e.response?.statusCode) {
            403 || 406 => l.loginErrorMethodNotSupported,
            _ => l.authEmailLinkSendFailed,
          });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (_busy) return;
    final l = AppL10n.of(context);
    final rawLink = _link.text;
    final servers = ref.read(serverStoreProvider).valueOrNull;
    final server = servers?.servers
        .where((server) => server.id == servers.currentServerId)
        .firstOrNull;
    final serverUri = Uri.tryParse(server?.baseUrl ?? '');
    if (serverUri == null ||
        !const {'https', 'http'}.contains(serverUri.scheme)) {
      setState(() => _linkError = l.authEmailLinkInvalid);
      return;
    }

    setState(() {
      _busy = true;
      _linkError = null;
    });
    try {
      var token = emailLinkToken(rawLink, widget.purpose, {serverUri.origin});
      final linkUri = Uri.tryParse(rawLink.trim());
      if (token == null &&
          linkUri != null &&
          const {'http', 'https'}.contains(linkUri.scheme) &&
          linkUri.host.isNotEmpty &&
          linkUri.origin != serverUri.origin) {
        final frontend = await ref.read(authApiProvider).frontendUrl();
        final frontendUri = Uri.tryParse(frontend ?? '');
        if (frontendUri != null &&
            const {'http', 'https'}.contains(frontendUri.scheme) &&
            frontendUri.host.isNotEmpty) {
          token = emailLinkToken(rawLink, widget.purpose, {frontendUri.origin});
        }
      }
      if (!mounted ||
          server?.id !=
              ref.read(serverStoreProvider).valueOrNull?.currentServerId) {
        return;
      }
      if (token == null) {
        setState(() => _linkError = l.authEmailLinkInvalid);
      } else {
        Navigator.of(context).pop(token);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(_confirmation ? l.authConfirmEmailLink : l.loginMagicLink),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_confirmation) ...[
              TextField(
                controller: _email,
                enabled: !_busy,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  labelText: l.accountEmail,
                  errorText: _emailError,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _busy ? null : _send,
                  child: Text(l.authSendEmailLink),
                ),
              ),
              if (_sent) Text(l.authEmailLinkSent),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _link,
              enabled: !_busy,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l.authPasteEmailLink,
                errorText: _linkError,
                suffixIcon: IconButton(
                  tooltip: l.inviteLinkPasteFromClipboard,
                  icon: const Icon(Icons.content_paste),
                  onPressed: _busy
                      ? null
                      : () async {
                          final data =
                              await Clipboard.getData(Clipboard.kTextPlain);
                          if (mounted && data?.text != null) {
                            _link.text = data!.text!;
                          }
                        },
                ),
              ),
            ),
            if (_busy) const LinearProgressIndicator(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.actionCancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(_confirmation ? l.registerCreate : l.loginSignIn),
        ),
      ],
    );
  }
}
