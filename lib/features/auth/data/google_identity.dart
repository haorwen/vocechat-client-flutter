import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in_android/google_sign_in_android.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';

class GoogleIdentity {
  static bool get isAvailable =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<String?> selectAccount(String serverClientId) async {
    final signIn = GoogleSignInAndroid();
    await signIn.initWithParams(SignInInitParameters(
      serverClientId: serverClientId,
    ));
    try {
      final account = await signIn.signIn();
      if (account == null) return null;
      final token = account.idToken;
      if (token == null || token.isEmpty) {
        throw const FormatException('Google did not return an ID token');
      }
      return token;
    } on PlatformException catch (error) {
      if (error.code == 'sign_in_canceled') return null;
      rethrow;
    }
  }
}
