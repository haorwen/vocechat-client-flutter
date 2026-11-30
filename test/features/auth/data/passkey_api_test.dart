import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocechat_client/core/network/dio_client.dart';
import 'package:vocechat_client/features/auth/data/passkey_api.dart';

void main() {
  test('uses server challenge and sends the signed assertion to finish login',
      () async {
    final (api, requests) = _fixture();
    final challenge = await api.startAuthentication(email: 'a@example.com');
    final response = await api.finishAuthentication(
      challenge.id,
      {
        'id': 'credential',
        'response': {'signature': 'signed-data'}
      },
    );

    expect(challenge.publicKey['rpId'], 'chat.example.com');
    expect(requests.map((request) => request.path), [
      '/api/token/passkey/auth/start',
      '/api/token/passkey/auth/finish',
    ]);
    expect(requests.first.data, {'email': 'a@example.com'});
    expect(requests.last.data, {
      'challenge_id': 'challenge-id',
      'authentication': {
        'id': 'credential',
        'response': {'signature': 'signed-data'},
      },
    });
    expect(requests.last.extra[kSkipRefreshOn401], isTrue);
    expect(response.user.uid, 7);
  });

  test('validates the relying party before invoking the native authenticator',
      () async {
    final (api, _) = _fixture(rpId: 'elsewhere.example.com');
    await expectLater(api.startRegistration('Phone'), throwsFormatException);
  });

  test('registers a named credential and URL-encodes IDs for deletion',
      () async {
    final (api, requests) = _fixture();
    final challenge = await api.startRegistration('Phone');
    await api.finishRegistration(challenge.id, 'Phone', {'id': 'some-id'});
    await api.delete('encoded+/=');

    expect(requests[1].data, {
      'challenge_id': 'challenge-id',
      'name': 'Phone',
      'attestation': {'id': 'some-id'},
    });
    expect(requests.last.path, '/api/token/passkey/encoded%2B%2F%3D');
  });
}

(PasskeyApi, List<RequestOptions>) _fixture(
    {String rpId = 'chat.example.com'}) {
  final requests = <RequestOptions>[];
  final dio = Dio(BaseOptions(baseUrl: 'https://chat.example.com'));
  addTearDown(dio.close);
  dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
    requests.add(request);
    if (request.method == 'DELETE' ||
        request.path.endsWith('register/finish')) {
      handler.resolve(Response<void>(requestOptions: request, statusCode: 204));
      return;
    }
    handler.resolve(Response<Map<String, dynamic>>(
      requestOptions: request,
      data: request.path.endsWith('/start')
          ? {
              'challenge_id': 'challenge-id',
              'options': {
                'publicKey': {
                  'rpId': rpId,
                  'rp': {'id': rpId},
                },
              },
            }
          : {
              'server_id': 'server',
              'token': 'token',
              'refresh_token': 'renew',
              'expired_in': 3600,
              'user': {'uid': 7, 'name': 'User'},
            },
    ));
  }));
  return (PasskeyApi(dio), requests);
}
