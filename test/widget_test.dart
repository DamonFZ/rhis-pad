import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rhis_pad/main.dart';

void main() {
  testWidgets('显示康复工作台标题', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RhisPadApp()));

    expect(find.text('RHIS 康复工作台'), findsOneWidget);
  });
}
