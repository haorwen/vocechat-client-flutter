import 'dart:convert';
import 'dart:math';

class GithubAuthorization {
  GithubAuthorization({
    required String clientId,
    required Uri frontend,
  }) {
    if (clientId.trim().isEmpty ||
        frontend.scheme != 'https' ||
        frontend.host.isEmpty ||
        frontend.userInfo.isNotEmpty) {
      throw const FormatException(
          'GitHub requires a client ID and HTTPS callback');
    }
    callback = Uri(
      scheme: frontend.scheme,
      host: frontend.host,
      port: frontend.hasPort ? frontend.port : null,
      path: '/github/cb/webapp.html',
    );
    final random = Random.secure();
    state = base64UrlEncode(List.generate(32, (_) => random.nextInt(256)))
        .replaceAll('=', '');
    url = Uri.https('github.com', '/login/oauth/authorize', {
      'client_id': clientId,
      'redirect_uri': callback.toString(),
      'state': state,
    });
  }

  late final Uri callback;
  late final String state;
  late final Uri url;

  bool matchesCallback(Uri target) =>
      target.scheme == callback.scheme &&
      target.host == callback.host &&
      target.port == callback.port &&
      target.userInfo.isEmpty &&
      target.path == callback.path &&
      !target.hasFragment;

  String? codeFrom(Uri target) {
    if (!matchesCallback(target)) return null;
    final query = target.queryParametersAll;
    final states = query['state'];
    final codes = query['code'];
    if (states?.length != 1 ||
        states!.single != state ||
        codes?.length != 1 ||
        codes!.single.isEmpty ||
        query.containsKey('error')) {
      return null;
    }
    return codes.single;
  }
}
