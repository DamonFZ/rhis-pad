import '../../../core/network/json_value.dart';

class ConsumptionTherapist {
  const ConsumptionTherapist({
    required this.id,
    required this.name,
    this.commissionAmount,
  });

  final int id;
  final String name;
  final String? commissionAmount;

  factory ConsumptionTherapist.fromJson(Map<String, dynamic> json) {
    return ConsumptionTherapist(
      id: readInt(json['id']),
      name: readString(json['name']),
      commissionAmount: readNullableString(json['commission_amount']),
    );
  }
}

class ConsumptionRecord {
  const ConsumptionRecord({
    required this.id,
    this.patientProfileId,
    this.patientName,
    required this.isAnonymous,
    required this.sourceType,
    this.amount,
    this.patientPackageId,
    this.packageName,
    this.deductedSessions,
    this.remainingSessions,
    this.treatmentDate,
    this.treatmentContent,
    this.customerSignaturePath,
    this.customerSignatureUrl,
    this.therapists = const [],
    this.createdAt,
  });

  final int id;
  final int? patientProfileId;
  final String? patientName;
  final bool isAnonymous;
  final int sourceType;
  final String? amount;
  final int? patientPackageId;
  final String? packageName;
  final int? deductedSessions;
  final int? remainingSessions;
  final String? treatmentDate;
  final String? treatmentContent;
  final String? customerSignaturePath;
  final String? customerSignatureUrl;
  final List<ConsumptionTherapist> therapists;
  final String? createdAt;

  String get sourceLabel {
    return switch (sourceType) {
      0 => '会员划扣',
      1 => '体验开单',
      _ => '消费',
    };
  }

  factory ConsumptionRecord.fromJson(Map<String, dynamic> json) {
    return ConsumptionRecord(
      id: readInt(json['id']),
      patientProfileId: json['patient_profile_id'] == null
          ? null
          : readInt(json['patient_profile_id']),
      patientName: readNullableString(json['patient_name']),
      isAnonymous: readBool(json['is_anonymous']),
      sourceType: readInt(json['source_type']),
      amount: readNullableString(json['amount']),
      patientPackageId: json['patient_package_id'] == null
          ? null
          : readInt(json['patient_package_id']),
      packageName: readNullableString(json['package_name']),
      deductedSessions: json['deducted_sessions'] == null
          ? null
          : readInt(json['deducted_sessions']),
      remainingSessions: json['remaining_sessions'] == null
          ? null
          : readInt(json['remaining_sessions']),
      treatmentDate: readNullableString(json['treatment_date']),
      treatmentContent: readNullableString(json['treatment_content']),
      customerSignaturePath: readNullableString(
        json['customer_signature_path'],
      ),
      customerSignatureUrl: readNullableString(
        json['customer_signature_url'],
      ),
      therapists: readObjectList(
        json['therapists'],
      ).map(ConsumptionTherapist.fromJson).toList(growable: false),
      createdAt: readNullableString(json['created_at']),
    );
  }
}
