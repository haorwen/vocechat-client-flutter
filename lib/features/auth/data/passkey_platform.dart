import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Passkeys are opt-in while native deployment is being verified.
const passkeyReleaseEnabled = bool.fromEnvironment('VOCECHAT_ENABLE_PASSKEYS');

final passkeyPlatformProvider = Provider<PasskeyPlatform>(
  (ref) => const PasskeyPlatform(),
);

final nativePasskeysAvailableProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(passkeyPlatformProvider).isAvailable(),
);

class PasskeyPlatform {
  const PasskeyPlatform();

  static const _channel = MethodChannel('vocechat/passkey');

  Future<bool> isAvailable() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return false;
    try {
      return await _channel.invokeMethod<bool>('isAvailable') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<Map<String, dynamic>> authenticate(Map<String, dynamic> publicKey) =>
      _request('authenticate', publicKey);

  Future<Map<String, dynamic>> register(Map<String, dynamic> publicKey) =>
      _request('register', publicKey);

  Future<Map<String, dynamic>> _request(
    String method,
    Map<String, dynamic> publicKey,
  ) async {
    final response = await _channel.invokeMapMethod<String, dynamic>(
      method,
      publicKey,
    );
    if (response == null) throw const FormatException('Missing credential');
    return response;
  }
}
