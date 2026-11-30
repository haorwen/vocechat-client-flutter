import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocechat_client/features/contacts/application/contact_actions.dart';
import 'package:vocechat_client/features/contacts/presentation/contact_search_dialog.dart';
import 'package:vocechat_client/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('selects an exact ID search and displays the server result',
      (tester) async {
    final dio = Dio();
    addTearDown(dio.close);
    late RequestOptions request;
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      request = options;
      handler.resolve(Response<Map<String, dynamic>>(
        requestOptions: options,
        data: {'uid': 42, 'name': 'Server User'},
      ));
    }));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        contactActionsApiProvider.overrideWithValue(ContactActionsApi(dio)),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: Scaffold(body: ContactSearchDialog()),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search by name'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search by user ID').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), ' 42 ');
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    expect(request.path, '/api/user/search');
    expect(request.data, {'search_type': 'id', 'keyword': '42'});
    expect(find.text('Server User  #42'), findsOneWidget);
  });
}
