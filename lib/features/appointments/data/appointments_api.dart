import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json_value.dart';
import '../models/appointment_models.dart';

final appointmentsApiProvider = Provider<AppointmentsApi>((ref) {
  return AppointmentsApi(ref.watch(dioClientProvider));
});

class AppointmentsApi {
  AppointmentsApi(this._client);

  final DioClient _client;

  Future<List<Appointment>> list({
    String? startDate,
    String? endDate,
    int? therapistId,
    int? status,
  }) async {
    final query = <String, dynamic>{};
    if (startDate != null && startDate.isNotEmpty) {
      query['start_date'] = startDate;
    }
    if (endDate != null && endDate.isNotEmpty) {
      query['end_date'] = endDate;
    }
    if (therapistId != null) {
      query['therapist_id'] = therapistId;
    }
    if (status != null) {
      query['status'] = status;
    }
    final raw = await _client.getRaw('/appointments', queryParameters: query);
    return readObjectList(
      raw,
    ).map(Appointment.fromJson).toList(growable: false);
  }

  Future<Appointment> create(Map<String, dynamic> data) async {
    final result = await _client.postJson('/appointments', data: data);
    return Appointment.fromJson(result);
  }

  Future<Appointment> update(int id, Map<String, dynamic> data) async {
    final result = await _client.putJson('/appointments/$id', data: data);
    return Appointment.fromJson(result);
  }

  Future<Appointment> updateStatus(int id, int status) async {
    final result = await _client.patchJson(
      '/appointments/$id/status',
      data: {'status': status},
    );
    return Appointment.fromJson(result);
  }
}
