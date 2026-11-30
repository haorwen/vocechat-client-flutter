import 'package:flutter_test/flutter_test.dart';
import 'package:vocechat_client/features/auth/presentation/magic_link_dialog.dart';

void main() {
  const origins = {'https://chat.example.com', 'https://web.example.com'};

  test('recognizes both formats of server email links', () {
    expect(
      emailLinkToken(
        'https://chat.example.com/?magic_token=a%2Bb&exists=true#/login',
        EmailLinkPurpose.signIn,
        origins,
      ),
      'a+b',
    );
    expect(
      emailLinkToken(
        'https://web.example.com/#/register/set_name?magic_token=confirmed',
        EmailLinkPurpose.confirmRegistration,
        origins,
      ),
      'confirmed',
    );
  });

  test('rejects links for other servers and other registration steps', () {
    expect(
      emailLinkToken(
        'https://other.example.com/?magic_token=token&exists=true#/login',
        EmailLinkPurpose.signIn,
        origins,
      ),
      isNull,
    );
    expect(
      emailLinkToken(
        'https://chat.example.com/?magic_token=token&exists=false#/login',
        EmailLinkPurpose.signIn,
        origins,
      ),
      isNull,
    );
    expect(
      emailLinkToken(
        'https://chat.example.com/?magic_token=invite#/register',
        EmailLinkPurpose.confirmRegistration,
        origins,
      ),
      isNull,
    );
  });
}
