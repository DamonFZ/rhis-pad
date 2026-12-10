import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider 必须在 main 中覆写');
});

abstract final class PreferenceKeys {
  static const authToken = 'auth_token';
  static const cachedAuthSession = 'cached_auth_session';
  static const deviceName = 'device_name';
  static const apiBaseUrl = 'api_base_url';
  static const dictionaryCache = 'dictionaries_init_cache';
  static const dictionaryFetchedAt = 'dictionaries_fetched_at';
  static const demoPin = 'demo_unlock_pin';
  static const demoMode = 'demo_mode_enabled';
}
