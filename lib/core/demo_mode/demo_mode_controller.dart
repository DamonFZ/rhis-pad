import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/app_preferences.dart';

class DemoModeState {
  const DemoModeState({required this.enabled, required this.pin});

  final bool enabled;
  final String pin;

  static const defaultPin = '8888';

  DemoModeState copyWith({bool? enabled, String? pin}) {
    return DemoModeState(
      enabled: enabled ?? this.enabled,
      pin: pin ?? this.pin,
    );
  }
}

final demoModeControllerProvider =
    NotifierProvider<DemoModeController, DemoModeState>(DemoModeController.new);

class DemoModeController extends Notifier<DemoModeState> {
  @override
  DemoModeState build() {
    final preferences = ref.read(sharedPreferencesProvider);
    final pin = preferences.getString(PreferenceKeys.demoPin);
    return DemoModeState(
      enabled: preferences.getBool(PreferenceKeys.demoMode) ?? false,
      pin: _isValidPin(pin) ? pin! : DemoModeState.defaultPin,
    );
  }

  static bool _isValidPin(String? pin) {
    return pin != null && pin.length == 4 && int.tryParse(pin) != null;
  }

  Future<void> enter() async {
    if (state.enabled) {
      return;
    }
    state = state.copyWith(enabled: true);
    await ref
        .read(sharedPreferencesProvider)
        .setBool(PreferenceKeys.demoMode, true);
  }

  bool unlock(String pin) {
    if (pin != state.pin) {
      return false;
    }
    state = state.copyWith(enabled: false);
    ref.read(sharedPreferencesProvider).setBool(PreferenceKeys.demoMode, false);
    return true;
  }

  bool verifyPin(String pin) => pin == state.pin;

  Future<bool> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    if (currentPin != state.pin || !_isValidPin(newPin)) {
      return false;
    }
    state = state.copyWith(pin: newPin);
    await ref
        .read(sharedPreferencesProvider)
        .setString(PreferenceKeys.demoPin, newPin);
    return true;
  }
}
