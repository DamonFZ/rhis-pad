import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../models/patient_models.dart';

final patientsApiProvider = Provider<PatientsApi>((ref) {
  return PatientsApi(ref.watch(dioClientProvider));
});

class PatientsApi {
  PatientsApi(this._client);

  final DioClient _client;

  Future<PatientListResponse> list({
    String keyword = '',
    int page = 1,
    int perPage = 20,
  }) async {
    final query = <String, dynamic>{'page': page, 'per_page': perPage};
    final trimmed = keyword.trim();
    if (trimmed.isNotEmpty) {
      query['keyword'] = trimmed;
    }
    final data = await _client.getJson('/patients', queryParameters: query);
    return PatientListResponse.fromJson(data);
  }

  Future<Map<String, dynamic>> detail(int id) {
    return _client.getJson('/patients/$id');
  }
}
