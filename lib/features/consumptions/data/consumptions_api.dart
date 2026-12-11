import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json_value.dart';
import '../../patients/models/patient_models.dart';
import '../models/consumption_models.dart';

final consumptionsApiProvider = Provider<ConsumptionsApi>((ref) {
  return ConsumptionsApi(ref.watch(dioClientProvider));
});

class ConsumptionsApi {
  ConsumptionsApi(this._client);

  final DioClient _client;

  /// 会员快速划扣。响应 data = {record, patient_package}，返回流水记录。
  Future<ConsumptionRecord> deduct({
    required int patientProfileId,
    required int patientPackageId,
    int deductedSessions = 1,
    required List<int> therapistIds,
    String? treatmentDate,
    String? treatmentContent,
    String? signature,
  }) async {
    final body = <String, dynamic>{
      'patient_profile_id': patientProfileId,
      'patient_package_id': patientPackageId,
      'deducted_sessions': deductedSessions,
      'therapist_ids': therapistIds,
    };
    if (treatmentDate != null && treatmentDate.isNotEmpty) {
      body['treatment_date'] = treatmentDate;
    }
    if (treatmentContent != null && treatmentContent.isNotEmpty) {
      body['treatment_content'] = treatmentContent;
    }
    if (signature != null && signature.isNotEmpty) {
      body['signature'] = signature;
    }
    final data = await _client.postJson('/consumptions/deduct', data: body);
    final recordMap = asJsonMap(data['record']) ?? const {};
    return ConsumptionRecord.fromJson(recordMap);
  }

  /// 无档案体验开单。响应 data 直接是流水对象。
  Future<ConsumptionRecord> anonymous({
    String? amount,
    required List<int> therapistIds,
    String? treatmentDate,
    String? treatmentContent,
    String? signature,
  }) async {
    final body = <String, dynamic>{
      'therapist_ids': therapistIds,
    };
    if (amount != null && amount.isNotEmpty) {
      body['amount'] = amount;
    } else {
      body['amount'] = 0;
    }
    if (treatmentDate != null && treatmentDate.isNotEmpty) {
      body['treatment_date'] = treatmentDate;
    }
    if (treatmentContent != null && treatmentContent.isNotEmpty) {
      body['treatment_content'] = treatmentContent;
    }
    if (signature != null && signature.isNotEmpty) {
      body['signature'] = signature;
    }
    final data = await _client.postJson('/consumptions/anonymous', data: body);
    return ConsumptionRecord.fromJson(data);
  }

  Future<({List<ConsumptionRecord> list, Pagination pagination})> list({
    String? treatmentDate,
    String? startDate,
    String? endDate,
    int? sourceType,
    int? patientProfileId,
    int page = 1,
    int perPage = 20,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    if (treatmentDate != null && treatmentDate.isNotEmpty) {
      query['treatment_date'] = treatmentDate;
    }
    if (startDate != null && startDate.isNotEmpty) {
      query['start_date'] = startDate;
    }
    if (endDate != null && endDate.isNotEmpty) {
      query['end_date'] = endDate;
    }
    if (sourceType != null) {
      query['source_type'] = sourceType;
    }
    if (patientProfileId != null) {
      query['patient_profile_id'] = patientProfileId;
    }
    final data = await _client.getJson('/consumptions', queryParameters: query);
    final list = readObjectList(
      data['list'],
    ).map(ConsumptionRecord.fromJson).toList(growable: false);
    final pagination = Pagination.fromJson(
      asJsonMap(data['pagination']) ?? const {},
    );
    return (list: list, pagination: pagination);
  }
}
