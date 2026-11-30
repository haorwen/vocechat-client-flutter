import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_token_store.dart';
import '../../../core/storage/preference_write.dart';
import '../../../core/storage/server_store.dart';
import '../../../core/utils/safe_text.dart';
import '../../../features/messages/application/message_dispatcher.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/email_validator.dart';
import '../../../shared/widgets/primary_button.dart';
import '../application/auth_controller.dart';
import '../data/auth_api.dart';
import '../data/google_identity.dart';
import '../data/passkey_api.dart';
import '../data/passkey_platform.dart';
import 'github_sign_in_view.dart';
import 'magic_link_dialog.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _rememberedReadFailed = false;
  bool _credentialEdited = false;
  int _credentialLoad = 0;
  bool _signingInWithLink = false;
  bool _selectingCredential = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadRememberedCredential();
  }

  Future<void> _loadRememberedCredential() async {
    final generation = ++_credentialLoad;
    try {
      final serverState = await ref.read(serverStoreProvider.future);
      if (!mounted || generation != _credentialLoad) return;
      final serverId = serverState.currentServerId;
      if (serverId == null) return;
      final remembered = await ref
          .read(secureTokenStoreProvider(serverId))
          .readRememberedCredential();
      if (!mounted ||
          generation != _credentialLoad ||
          ref.read(serverStoreProvider).valueOrNull?.currentServerId !=
              serverId) {
        return;
      }
      setState(() {
        _rememberedReadFailed = false;
        // A slow storage read must not overwrite credentials already typed
        // by the user, or undo their explicit remember-password choice.
        if (remembered != null && !_credentialEdited) {
          _emailCtrl.text = remembered.email;
          _passwordCtrl.text = remembered.password;
          _rememberMe = true;
        }
      });
    } catch (_) {
      if (!mounted || generation != _credentialLoad) return;
      setState(() => _rememberedReadFailed = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _rememberedReadFailed) {
      _loadRememberedCredential();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String get _serverName {
    final state = ref.watch(serverStoreProvider).valueOrNull;
    if (state == null) return '';
    final current =
        state.servers.where((s) => s.id == state.currentServerId).firstOrNull;
    return current?.name ?? current?.baseUrl ?? '';
  }

  Future<void> _signIn() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // Ignore Enter-key submits while a login is already in flight.
    if (_selectingCredential || ref.read(authControllerProvider).isLoading) {
      return;
    }

    // Navigation + error surfacing happen in the ref.listen below — doing it
    // here as well produced duplicate snackbars / double context.go.
    await ref.read(authControllerProvider.notifier).login(
          _emailCtrl.text.trim(),
          _passwordCtrl.text,
          rememberMe: _rememberMe,
        );
  }

  Future<void> _signInWithEmailLink() async {
    final token = await showEmailLinkDialog(
      context,
      purpose: EmailLinkPurpose.signIn,
      initialEmail: _emailCtrl.text.trim(),
    );
    if (!mounted ||
        token == null ||
        ref.read(authControllerProvider).isLoading) {
      return;
    }
    _signingInWithLink = true;
    try {
      await ref.read(authControllerProvider.notifier).loginWithMagicLink(token);
    } finally {
      _signingInWithLink = false;
    }
  }

  Future<void> _signInWithPasskey() async {
    if (_selectingCredential || ref.read(authControllerProvider).isLoading) {
      return;
    }
    final serverId = ref.read(serverStoreProvider).valueOrNull?.currentServerId;
    if (serverId == null) return;
    final l = AppL10n.of(context);
    final native = ref.read(passkeyPlatformProvider);
    setState(() => _selectingCredential = true);
    try {
      final email = _emailCtrl.text.trim();
      final challenge = await ref.read(passkeyApiProvider).startAuthentication(
            email: isValidEmail(email) ? email : '',
          );
      if (!mounted ||
          serverId !=
              ref.read(serverStoreProvider).valueOrNull?.currentServerId) {
        return;
      }
      final assertion = await native.authenticate(challenge.publicKey);
      if (!mounted ||
          serverId !=
              ref.read(serverStoreProvider).valueOrNull?.currentServerId) {
        return;
      }
      await ref.read(authControllerProvider.notifier).loginWithPasskey(
            challenge.id,
            assertion,
          );
    } catch (error) {
      if (!mounted ||
          (error is PlatformException && error.code == 'cancelled')) {
        return;
      }
      final status = error is DioException ? error.response?.statusCode : null;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            status == 404 ? l.passkeysNoneForLogin : l.passkeysPlatformFailed),
      ));
    } finally {
      if (mounted) setState(() => _selectingCredential = false);
    }
  }

  Future<void> _signInWithGoogle() {
    final l = AppL10n.of(context);
    return _signInWithProvider(
      failure: l.authGoogleFailed,
      authorize: (api, isCurrent) async {
        final clientId = await api.googleServerClientId();
        return isCurrent() ? GoogleIdentity.selectAccount(clientId) : null;
      },
      complete: (auth, token) => auth.loginWithGoogle(token),
    );
  }

  Future<void> _signInWithGithub() {
    final l = AppL10n.of(context);
    return _signInWithProvider(
      failure: l.authGithubFailed,
      authorize: (api, isCurrent) async {
        final request = await api.startGithubAuthorization();
        if (!mounted || !isCurrent()) return null;
        return showGithubSignIn(context, request);
      },
      complete: (auth, code) => auth.loginWithGithub(code),
    );
  }

  Future<void> _signInWithProvider({
    required String failure,
    required Future<String?> Function(AuthApi, bool Function()) authorize,
    required Future<void> Function(AuthController, String) complete,
  }) async {
    if (_selectingCredential || ref.read(authControllerProvider).isLoading) {
      return;
    }
    final serverId = ref.read(serverStoreProvider).valueOrNull?.currentServerId;
    if (serverId == null) return;
    bool isCurrent() =>
        mounted &&
        serverId == ref.read(serverStoreProvider).valueOrNull?.currentServerId;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _selectingCredential = true);
    try {
      final credential = await authorize(ref.read(authApiProvider), isCurrent);
      if (credential == null || !isCurrent()) return;
      await complete(ref.read(authControllerProvider.notifier), credential);
    } catch (_) {
      if (isCurrent() && messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(failure)));
      }
    } finally {
      if (mounted) setState(() => _selectingCredential = false);
    }
  }

  Future<void> _openBrowserLogin({bool guest = false}) async {
    final l = AppL10n.of(context);
    final servers = ref.read(serverStoreProvider).valueOrNull;
    final current = servers?.servers
        .where((server) => server.id == servers.currentServerId)
        .firstOrNull;
    final frontend = await ref.read(authApiProvider).frontendUrl();
    if (!mounted ||
        current?.id !=
            ref.read(serverStoreProvider).valueOrNull?.currentServerId) {
      return;
    }
    final url = Uri.tryParse(
      frontend?.isNotEmpty == true ? frontend! : current?.baseUrl ?? '',
    );
    try {
      if (url != null &&
          const {'http', 'https'}.contains(url.scheme) &&
          url.host.isNotEmpty &&
          url.userInfo.isEmpty &&
          await launchUrl(
              url.replace(fragment: guest ? '/guest_login' : '/login'),
              mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      // Show the same message when the platform has no browser handler.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.chatOpenLinkFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppL10n.of(context);
    final restoreFailure = ref.watch(authRestoreFailureProvider);
    final restoreMessage = switch (restoreFailure) {
      AuthRestoreFailure.missingAccount ||
      AuthRestoreFailure.missingTokens =>
        l.authSavedSessionMissing,
      AuthRestoreFailure.rejected => l.authSavedSessionRejected,
      AuthRestoreFailure.serverChanged => l.authServerChanged,
      null => null,
    };
    ref.listen(
        serverStoreProvider.select(
            (value) => value.valueOrNull?.currentServerId), (previous, next) {
      if (previous == next) return;
      _credentialLoad++;
      if (previous != null) {
        _credentialEdited = false;
        _emailCtrl.clear();
        _passwordCtrl.clear();
        setState(() => _rememberMe = false);
      }
      _loadRememberedCredential();
    });

    // Listen for auth state changes to navigate
    ref.listen(authControllerProvider, (_, next) {
      next.whenOrNull(
        data: (state) {
          if (state is AuthStateAuthenticated && mounted) {
            context.go('/home');
          }
        },
        error: (e, _) {
          if (!mounted) return;
          final status = e is DioException ? e.response?.statusCode : null;
          final msg =
              _signingInWithLink && const {400, 401, 404}.contains(status)
                  ? l.authEmailLinkRejected
                  : _loginErrorMessage(context, e);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(safeText(msg))));
        },
      );
    });

    // Surface any pending kick reason from the SSE stream. Mirrors the web
    // reference: a `kick` event has just logged us out and we want the user
    // to know why before they re-enter credentials.
    final kickReason = ref.watch(kickReasonProvider);
    if (kickReason != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final l = AppL10n.of(context);
        final text = switch (kickReason) {
          'login_from_other_device' => l.authKickedFromOtherDevice,
          'delete_user' => l.authAccountDeleted,
          'password_changed' => l.authPasswordChanged,
          _ => l.authSessionEnded,
        };
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(safeText(text))));
        ref.read(kickReasonProvider.notifier).clear();
      });
    }

    final isLoading =
        ref.watch(authControllerProvider).isLoading || _selectingCredential;
    final methods = ref.watch(serverLoginOptionsProvider).asData?.value;
    final nativePasskey = passkeyReleaseEnabled &&
        methods?.passkey == true &&
        ref.watch(nativePasskeysAvailableProvider).valueOrNull == true;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  // Logo
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.chat_bubble_rounded,
                        size: 38,
                        color: cs.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l.loginWelcomeBack,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    safeText(_serverName),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  if (restoreMessage != null) ...[
                    Text(restoreMessage,
                        key: const Key('auth-restore-reason'),
                        style: TextStyle(color: cs.error)),
                    const SizedBox(height: 12),
                  ],
                  if (_rememberedReadFailed) ...[
                    Text(l.authRememberedReadFailed,
                        style: TextStyle(color: cs.error)),
                    TextButton(
                        onPressed: _loadRememberedCredential,
                        child: Text(l.authRetrySavedPassword)),
                  ],
                  TextFormField(
                    controller: _emailCtrl,
                    onChanged: (_) => _credentialEdited = true,
                    decoration: InputDecoration(
                      labelText: l.loginEmail,
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l.loginEmailRequired;
                      }
                      if (!isValidEmail(v)) {
                        return l.loginEmailInvalid;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _passwordCtrl,
                    onChanged: (_) => _credentialEdited = true,
                    decoration: InputDecoration(
                      labelText: l.loginPassword,
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? l.tooltipShowPassword
                            : l.tooltipHidePassword,
                        icon: Icon(_obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onFieldSubmitted: (_) => _signIn(),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return l.loginPasswordRequired;
                      }
                      if (v.length < 6) {
                        return l.loginPasswordTooShort;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Checkbox(
                        value: _rememberMe,
                        onChanged: (v) => setState(() {
                          _credentialEdited = true;
                          _rememberMe = v ?? false;
                        }),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _credentialEdited = true;
                            _rememberMe = !_rememberMe;
                          }),
                          child: Text(
                            l.loginRememberMe,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: l.loginSignIn,
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _signIn,
                  ),
                  const SizedBox(height: 16),
                  _TertiaryRow(
                    actions: [
                      if (methods?.magicLink == true && !isLoading)
                        _TertiaryAction(
                          icon: Icons.auto_awesome_outlined,
                          label: l.loginMagicLink,
                          onTap: _signInWithEmailLink,
                        ),
                      if (methods?.passkey == true)
                        _TertiaryAction(
                          icon: Icons.fingerprint,
                          label: nativePasskey
                              ? l.loginPasskey
                              : '${l.passkeysTitle} · ${l.comingSoon}',
                          onTap: nativePasskey && !isLoading
                              ? _signInWithPasskey
                              : null,
                        ),
                      if (methods?.google == true &&
                          GoogleIdentity.isAvailable &&
                          !isLoading)
                        _TertiaryAction(
                          icon: Icons.account_circle_outlined,
                          label: l.authGoogleSignIn,
                          onTap: _signInWithGoogle,
                        ),
                      if (methods?.github == true &&
                          supportsGithubSignIn &&
                          !isLoading)
                        _TertiaryAction(
                          icon: Icons.code,
                          label: l.authGithubSignIn,
                          onTap: _signInWithGithub,
                        ),
                      if (methods?.browserLogin == true && !isLoading)
                        _TertiaryAction(
                          icon: Icons.open_in_browser,
                          label: l.authSignInInBrowser,
                          onTap: _openBrowserLogin,
                        ),
                      if (methods?.guest == true && !isLoading)
                        _TertiaryAction(
                          icon: Icons.visibility_outlined,
                          label: l.authGuestInBrowser,
                          onTap: () => _openBrowserLogin(guest: true),
                        ),
                      _TertiaryAction(
                        icon: Icons.dns_outlined,
                        label: l.loginSwitchServer,
                        onTap: () => context.go('/server-picker'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          l.loginNoAccount,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: !isLoading && methods?.openSignup != false
                            ? () => context.go('/register')
                            : null,
                        child: Text(l.loginSignUp),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Maps a login failure to a specific, localized reason instead of a raw
/// exception string. Status codes follow the server's `LoginApiResponse`
/// (`vocechat-server/src/api/token.rs`); status 0 is what `dio_client.dart`
/// assigns to network/timeout/TLS failures that never reached the server.
String _loginErrorMessage(BuildContext context, Object error) {
  final l = AppL10n.of(context);
  if (error is PlatformException || error is PreferenceWriteException) {
    return l.authSaveFailed;
  }
  if (error is DioException && error.error is ApiException) {
    final status = (error.error as ApiException).status;
    return switch (status) {
      401 || 404 => l.loginErrorInvalidCredentials,
      423 => l.loginErrorAccountFrozen,
      410 => l.loginErrorNotInvited,
      403 => l.loginErrorMethodNotSupported,
      0 => l.loginErrorCannotReachServer,
      _ => (error.error as ApiException).message,
    };
  }
  return error.toString();
}

class _TertiaryAction {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _TertiaryAction(
      {required this.icon, required this.label, required this.onTap});
}

class _TertiaryRow extends StatelessWidget {
  final List<_TertiaryAction> actions;
  const _TertiaryRow({required this.actions});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: actions
          .map((a) => TextButton.icon(
                onPressed: a.onTap,
                icon: Icon(a.icon, size: 16),
                label: Text(a.label),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ))
          .toList(),
    );
  }
}
