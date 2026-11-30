import 'package:flutter_test/flutter_test.dart';
import 'package:vocechat_client/features/auth/data/github_authorization.dart';

void main() {
  late GithubAuthorization request;
  setUp(() {
    request = GithubAuthorization(
      clientId: 'public-client',
      frontend: Uri.parse('https://web.example.com:8443/'),
    );
  });

  test('binds GitHub authorization to the configured Web callback and state',
      () {
    expect(request.url.host, 'github.com');
    expect(request.callback.toString(),
        'https://web.example.com:8443/github/cb/webapp.html');
    expect(request.url.queryParameters['redirect_uri'],
        request.callback.toString());
    expect(request.url.queryParameters['state'], request.state);
    final callback = request.callback.replace(queryParameters: {
      'code': 'authorization-code',
      'state': request.state,
    });
    expect(request.codeFrom(callback), 'authorization-code');
  });

  test('rejects mismatched origins, paths, state and repeated parameters', () {
    final callback = request.callback.replace(queryParameters: {
      'code': 'authorization-code',
      'state': request.state,
    });
    for (final invalid in [
      callback.replace(scheme: 'http'),
      callback.replace(host: 'elsewhere.example.com'),
      callback.replace(port: 443),
      callback.replace(path: '/irrelevant'),
      callback.replace(fragment: 'irrelevant'),
      callback.replace(queryParameters: {'code': 'code', 'state': 'wrong'}),
      callback.replace(queryParameters: {'code': 'code'}),
      Uri.parse('$callback&code=other'),
      Uri.parse('$callback&state=other'),
      Uri.parse('$callback&error=access_denied'),
    ]) {
      expect(request.codeFrom(invalid), isNull);
    }
  });
}
