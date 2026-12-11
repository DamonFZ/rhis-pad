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
    final query = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    final trimmed = keyword.trim();
    if (trimmed.isNotEmpty) {
      query['keyword'] = trimmed;
    }
    final data = await _client.getJson('/patients', queryParameters: query);
    return PatientListResponse.fromJson(data);
  }

  Future<PatientDetailResponse> detail(int id) async {
    final data = await _client.getJson('/patients/$id');
    return PatientDetailResponse.fromJson(data);
  }

  Future<PatientSummary> create(CreatePatientRequest request) async {
    final data = await _client.postJson(
      '/patients',
      data: request.toJson(),
    );
    return PatientSummary.fromJson(data);
  }

  /// 购买套餐。Pad 必须传 zero_validity_as_permanent=true，
  /// 赠送次数、剩余次数与到期日均以后端返回为准。
  Future<PatientPackage> purchase({
    required int patientId,
    required int rehabPackageId,
    required List<int> salesEmployeeIds,
    required int salesType,
    String? purchaseDate,
  }) async {
    final body = <String, dynamic>{
      'rehab_package_id': rehabPackageId,
      'sales_employee_ids': salesEmployeeIds,
      'sales_type': salesType,
      'zero_validity_as_permanent': true,
    };
    if (purchaseDate != null && purchaseDate.isNotEmpty) {
      body['purchase_date'] = purchaseDate;
    }
    final data = await _client.postJson(
      '/patients/$patientId/packages/purchase',
      data: body,
    );
    return PatientPackage.fromJson(data);
  }

  Future<PatientPackage> upgrade({
    required int patientId,
    required int packageId,
    required int rehabPackageId,
    required List<int> salesEmployeeIds,
    required int salesType,
    int? usedSessions,
    String? diff,
  }) async {
    final body = <String, dynamic>{
      'rehab_package_id': rehabPackageId,
      'sales_employee_ids': salesEmployeeIds,
      'sales_type': salesType,
      'zero_validity_as_permanent': true,
    };
    if (usedSessions != null) {
      body['used_sessions'] = usedSessions;
    }
    if (diff != null && diff.isNotEmpty) {
      body['diff'] = diff;
    }
    final data = await _client.postJson(
      '/patients/$patientId/packages/$packageId/upgrade',
      data: body,
    );
    return PatientPackage.fromJson(data);
  }
}
