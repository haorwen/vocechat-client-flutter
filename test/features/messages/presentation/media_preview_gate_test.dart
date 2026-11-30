import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vocechat_client/features/messages/application/media_preview_preferences.dart';
import 'package:vocechat_client/features/messages/presentation/media_preview_gate.dart';
import 'package:vocechat_client/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('manual mode waits for an explicit preview request',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'chat.mediaPreviewMode': MediaPreviewMode.manual.name,
    });
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: Scaffold(body: MediaPreviewGate(child: Text('Attachment'))),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Attachment'), findsNothing);

    await tester.tap(find.text('Load preview'));
    await tester.pumpAndSettle();
    expect(find.text('Attachment'), findsOneWidget);
  });
}
