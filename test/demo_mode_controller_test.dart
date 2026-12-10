import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rhis_pad/core/demo_mode/demo_mode_controller.dart';
import 'package:rhis_pad/core/storage/app_preferences.dart';

void main() {
  test('演示模式默认 PIN 为 8888，错误 PIN 不能解锁', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    final controller = container.read(demoModeControllerProvider.notifier);
    await controller.enter();

    expect(container.read(demoModeControllerProvider).enabled, isTrue);
    expect(controller.unlock('0000'), isFalse);
    expect(container.read(demoModeControllerProvider).enabled, isTrue);
    expect(controller.unlock('8888'), isTrue);
    expect(container.read(demoModeControllerProvider).enabled, isFalse);
  });

  test('修改后的 PIN 持久化并立即生效', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    final controller = container.read(demoModeControllerProvider.notifier);
    final changed = await controller.changePin(
      currentPin: '8888',
      newPin: '2468',
    );

    expect(changed, isTrue);
    expect(preferences.getString(PreferenceKeys.demoPin), '2468');
    expect(controller.unlock('8888'), isFalse);
    expect(controller.unlock('2468'), isTrue);
  });
}
