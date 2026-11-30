import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocechat_client/core/storage/account_store.dart';
import 'package:vocechat_client/features/auth/data/passkey_api.dart';
import 'package:vocechat_client/features/auth/data/passkey_platform.dart';
import 'package:vocechat_client/features/settings/presentation/passkey_settings_card.dart';
import 'package:vocechat_client/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('default builds show the passkey notice without loading keys',
      (tester) async {
    var requested = false;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        accountStoreProvider.overrideWith(_SignedInAccounts.new),
        passkeyApiProvider.overrideWith((ref) {
          requested = true;
          throw StateError('Passkeys are disabled');
        }),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: Scaffold(body: PasskeySettingsCard()),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Passkeys'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);
    expect(find.text('Add passkey'), findsNothing);
    expect(requested, isFalse);
  }, skip: passkeyReleaseEnabled);
}

class _SignedInAccounts extends AccountStore {
  @override
  Future<AccountState> build() async =>
      const AccountState(currentAccountId: 'server::1');
}
