import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../domain/auth_models.dart';

class PasskeyChallenge {
  const PasskeyChallenge({required this.id, required this.publicKey});

  final String id;
  final Map<String, dynamic> publicKey;
}

class AccountPasskey {
  const AccountPasskey({required this.id, required this.name, this.createdAt});

  final String id;
  final String name;
  final DateTime? createdAt;

  factory AccountPasskey.fromJson(Map<String, dynamic> json) => AccountPasskey(
        id: json['credential_id'] as String,
        name: json['name'] as String,
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      );
}

final passkeyApiProvider = Provider.autoDispose<PasskeyApi>(
  (ref) => PasskeyApi(ref.watch(dioProvider)),
);

class PasskeyApi {
  const PasskeyApi(this._dio);

  final Dio _dio;

  Future<PasskeyChallenge> startAuthentication({String email = ''}) =>
      _start('auth', {'email': email});

  Future<PasskeyChallenge> startRegistration(String name) =>
      _start('register', {'name': name});

  Future<PasskeyChallenge> _start(
    String operation,
    Map<String, dynamic> data,
  ) async {
    final origin = Uri.tryParse(_dio.options.baseUrl);
    if (origin == null || origin.scheme != 'https' || origin.host.isEmpty) {
      throw const FormatException('Passkeys require an HTTPS server');
    }
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/token/passkey/$operation/start',
      data: data,
      options: Options(extra: {
        if (operation == 'auth') kSkipRefreshOn401: true,
      }),
    );
    final body = response.data!;
    final publicKey =
        Map<String, dynamic>.from(body['options']['publicKey'] as Map);
    final rpId =
        operation == 'auth' ? publicKey['rpId'] : publicKey['rp']['id'];
    if (rpId != origin.host) {
      throw const FormatException(
          'Passkey relying party does not match the server');
    }
    return PasskeyChallenge(
        id: body['challenge_id'] as String, publicKey: publicKey);
  }

  Future<AuthResponse> finishAuthentication(
    String challengeId,
    Map<String, dynamic> assertion,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/token/passkey/auth/finish',
      data: {'challenge_id': challengeId, 'authentication': assertion},
      options: Options(extra: {kSkipRefreshOn401: true}),
    );
    return AuthResponse.fromJson(response.data!);
  }

  Future<void> finishRegistration(
    String challengeId,
    String name,
    Map<String, dynamic> attestation,
  ) async {
    await _dio.post<void>(
      '/api/token/passkey/register/finish',
      data: {
        'challenge_id': challengeId,
        'name': name,
        'attestation': attestation,
      },
    );
  }

  Future<List<AccountPasskey>> list() async {
    final response = await _dio.get<List<dynamic>>('/api/token/passkey/list');
    return (response.data ?? const [])
        .map((record) => AccountPasskey.fromJson(
              Map<String, dynamic>.from(record as Map),
            ))
        .toList();
  }

  Future<void> delete(String id) async {
    await _dio.delete<void>('/api/token/passkey/${Uri.encodeComponent(id)}');
  }
}
