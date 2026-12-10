import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rhis_pad/core/storage/app_preferences.dart';
import 'package:rhis_pad/main.dart';

void main() {
  testWidgets('未登录时显示设备登录页', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const RhisPadApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('设备登录'), findsOneWidget);
    expect(find.text('登录工作台'), findsOneWidget);
  });
}
