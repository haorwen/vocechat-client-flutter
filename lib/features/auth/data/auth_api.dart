import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/dio_client.dart';
import '../domain/auth_models.dart';
import 'github_authorization.dart';
import 'passkey_api.dart';

part 'auth_api.g.dart';

class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  /// MD5 hex used by the server's hashed-password compatibility path.
  static String hashPassword(String raw) {
    final bytes = utf8.encode(raw);
    return md5.convert(bytes).toString();
  }

  Future<AuthResponse> login(LoginRequest request) async {
    return _login(request.toJson());
  }

  Future<AuthResponse> _login(Map<String, dynamic> data) async {
    final resp = await _dio.post(
      '/api/token/login',
      data: data,
      // A rejected credential here does not invalidate the active session.
      options: Options(extra: {kSkipRefreshOn401: true}),
    );
    return AuthResponse.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<AuthResponse> loginWithMagicLink({
    required String magicToken,
    required String device,
    String? deviceToken,
    String? signupName,
  }) =>
      _login({
        'credential': {
          'type': 'magiclink',
          'magic_token': magicToken,
          if (signupName != null) 'extra_name': signupName,
        },
        'device': device,
        if (deviceToken != null) 'device_token': deviceToken,
      });

  Future<AuthResponse> loginWithGoogle(
    String idToken, {
    required String device,
    String? deviceToken,
  }) =>
      _login({
        'credential': {'type': 'google', 'id_token': idToken},
        'device': device,
        if (deviceToken != null) 'device_token': deviceToken,
      });

  Future<String> googleServerClientId() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/admin/google_auth/public_config',
    );
    final clientId = (response.data?['client_id'] as String?)?.trim();
    if (clientId == null || clientId.isEmpty) {
      throw const FormatException(
          'Google sign-in is not configured on this server');
    }
    return clientId;
  }

  Future<GithubAuthorization> startGithubAuthorization() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/admin/github_auth/public_config',
    );
    final configuredFrontend = await frontendUrl();
    return GithubAuthorization(
      clientId: (response.data?['client_id'] as String?)?.trim() ?? '',
      frontend: Uri.parse(configuredFrontend?.isNotEmpty == true
          ? configuredFrontend!
          : _dio.options.baseUrl),
    );
  }

  Future<AuthResponse> loginWithGithub(
    String code, {
    required String device,
    String? deviceToken,
  }) =>
      _login({
        'credential': {'type': 'github', 'code': code},
        'device': device,
        if (deviceToken != null) 'device_token': deviceToken,
      });

  Future<AuthResponse> loginWithPasskey(
    String challengeId,
    Map<String, dynamic> assertion,
  ) =>
      PasskeyApi(_dio).finishAuthentication(challengeId, assertion);

  Future<void> sendLoginMagicLink(String email) async {
    await _dio.post<String>(
      '/api/user/send_login_magic_link',
      queryParameters: {'email': email},
      options: Options(
        responseType: ResponseType.plain,
        extra: {kSkipRefreshOn401: true},
      ),
    );
  }

  Future<ServerLoginOptions> loginOptions() async {
    final response =
        await _dio.get<Map<String, dynamic>>('/api/admin/login/config');
    final data = response.data ?? const {};
    var smtp = false;
    if (data['magic_link'] == true) {
      try {
        smtp = (await _dio.get('/api/admin/smtp/enabled')).data == true;
      } on DioException {
        // The login configuration remains usable without the SMTP flag.
      }
    }
    return ServerLoginOptions(
      magicLink: smtp,
      passkey: data['passkey'] == true,
      google: data['google'] == true,
      github: data['github'] == true,
      browserLogin: data['metamask'] == true ||
          (data['oidc'] is List &&
              (data['oidc'] as List)
                  .any((item) => item is Map && item['enable'] == true)),
      guest: data['guest'] == true,
      openSignup: data['who_can_sign_up'] != 'InvitationOnly',
    );
  }

  Future<String?> frontendUrl() async {
    try {
      return (await _dio.get<String>(
        '/api/admin/system/frontend_url',
        options: Options(responseType: ResponseType.plain),
      ))
          .data
          ?.trim();
    } on DioException {
      return null;
    }
  }

  /// Try the app's MD5 credential first, then the web client's original
  /// password representation only when the login endpoint rejects it.
  /// Some stored credentials pass the server's direct comparison but not
  /// its hash comparison. Neither representation should be logged.
  Future<AuthResponse> loginWithPassword({
    required String email,
    required String password,
    required String device,
    String? deviceToken,
  }) async {
    final request = LoginRequest(
      credential: Credential.password(
        email: email,
        password: hashPassword(password),
      ),
      device: device,
      deviceToken: deviceToken,
    );
    try {
      return await login(request);
    } on DioException catch (error) {
      if (error.response?.statusCode != 401) rethrow;
    }

    return login(request.copyWith(
      credential: Credential.password(email: email, password: password),
    ));
  }

  Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
    String? magicToken,
  }) async {
    return _register({
      'email': email,
      'password': hashPassword(password),
      'name': name,
      if (magicToken != null) 'magic_token': magicToken,
    });
  }

  Future<AuthResponse> registerConfirmed({
    required String name,
    required String magicToken,
  }) =>
      _register({'name': name, 'magic_token': magicToken, 'device': 'flutter'});

  Future<AuthResponse> _register(Map<String, dynamic> data) async {
    final resp = await _dio.post('/api/user/register', data: data);
    return AuthResponse.fromJson(resp.data as Map<String, dynamic>);
  }

  /// Re-mints the invite token with the submitted credentials. A server
  /// requiring confirmation sends a link that supplies the token to
  /// [registerConfirmed].
  ///
  /// [password] is hashed the same way as [register]'s — the server embeds
  /// it verbatim as `extra_password` and later feeds it through the exact
  /// same hashing path `register` uses for its own `password` field, so the
  /// two must be in the same (MD5-hex) format or the account ends up with a
  /// password that doesn't match what the user typed.
  Future<SendRegMagicTokenResponse> sendRegMagicLink({
    required String magicToken,
    required String email,
    required String password,
  }) async {
    final resp = await _dio.post(
      '/api/user/send_reg_magic_link',
      data: {
        'magic_token': magicToken,
        'email': email,
        'password': hashPassword(password),
      },
    );
    return SendRegMagicTokenResponse.fromJson(
        resp.data as Map<String, dynamic>);
  }

  Future<RenewResponse> renew(String refreshToken) async {
    final resp = await _dio.post(
      '/api/token/renew',
      data: {'refresh_token': refreshToken},
      // A rejected refresh token must reach the caller directly. Trying to
      // refresh this request itself repeats renewal with the same credential.
      options: Options(
        headers: {'X-API-Key': null},
        extra: {kSkipRefreshOn401: true},
      ),
    );
    return RenewResponse.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<void> updateDeviceToken(String deviceToken) async {
    await _dio.put(
      '/api/token/device_token',
      data: {'device_token': deviceToken},
    );
  }

  Future<void> logout() async {
    await _dio.get('/api/token/logout');
  }

  Future<void> deleteCurrentAccount() async {
    await _dio.delete('/api/user/delete');
  }

  Future<VoceUser> me() async {
    final resp = await _dio.get('/api/user/me');
    return VoceUser.fromJson(resp.data as Map<String, dynamic>);
  }
}

class ServerLoginOptions {
  const ServerLoginOptions({
    required this.magicLink,
    required this.passkey,
    this.google = false,
    this.github = false,
    required this.browserLogin,
    required this.openSignup,
    required this.guest,
  });

  final bool magicLink;
  final bool passkey;
  final bool google;
  final bool github;
  final bool browserLogin;
  final bool openSignup;
  final bool guest;
}

final serverLoginOptionsProvider =
    FutureProvider.autoDispose<ServerLoginOptions>(
  (ref) => ref.watch(authApiProvider).loginOptions(),
);

@riverpod
AuthApi authApi(Ref ref) {
  return AuthApi(ref.watch(dioProvider));
}
