import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';

final dictionaryApiProvider = Provider<DictionaryApi>((ref) {
  return DictionaryApi(ref.watch(dioClientProvider));
});

class DictionaryApi {
  DictionaryApi(this._client);

  final DioClient _client;

  Future<Map<String, dynamic>> init() async {
    return _client.getJson('/dictionaries/init');
  }
}
