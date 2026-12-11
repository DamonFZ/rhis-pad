import '../../../core/network/json_value.dart';
import '../../consumptions/models/consumption_models.dart';

/// 客户列表 / 详情中出现的有效或历史套餐。
class PatientPackage {
  const PatientPackage({
    required this.id,
    required this.packageCode,
    required this.packageName,
    required this.packageType,
    required this.totalSessions,
    required this.remainingSessions,
    required this.usedSessions,
    this.price,
    this.originalPrice,
    this.averagePrice,
    required this.status,
    required this.isActive,
    required this.purchaseDate,
    this.expiryDate,
    required this.isPermanent,
    this.salespersonId,
    this.salesType,
    this.salesCommission,
    this.createdAt,
  });

  final int id;
  final String packageCode;
  final String packageName;
  final String packageType;
  final int totalSessions;
  final int remainingSessions;
  final int usedSessions;
  final String? price;
  final String? originalPrice;
  final String? averagePrice;
  final String status;
  final bool isActive;
  final String purchaseDate;
  final String? expiryDate;
  final bool isPermanent;
  final int? salespersonId;
  final String? salesType;
  final String? salesCommission;
  final String? createdAt;

  factory PatientPackage.fromJson(Map<String, dynamic> json) {
    return PatientPackage(
      id: readInt(json['id']),
      packageCode: readString(json['package_code']),
      packageName: readString(json['package_name']),
      packageType: readString(json['package_type']),
      totalSessions: readInt(json['total_sessions']),
      remainingSessions: readInt(json['remaining_sessions']),
      usedSessions: readInt(json['used_sessions']),
      price: readNullableString(json['price']),
      originalPrice: readNullableString(json['original_price']),
      averagePrice: readNullableString(json['average_price']),
      status: readString(json['status']),
      isActive: readBool(json['is_active']),
      purchaseDate: readString(json['purchase_date']),
      expiryDate: readNullableString(json['expiry_date']),
      isPermanent: readBool(json['is_permanent']),
      salespersonId: json['salesperson_id'] == null
          ? null
          : readInt(json['salesperson_id']),
      salesType: readNullableString(json['sales_type']),
      salesCommission: readNullableString(json['sales_commission']),
      createdAt: readNullableString(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'package_code': packageCode,
    'package_name': packageName,
    'package_type': packageType,
    'total_sessions': totalSessions,
    'remaining_sessions': remainingSessions,
    'used_sessions': usedSessions,
    'price': price,
    'original_price': originalPrice,
    'average_price': averagePrice,
    'status': status,
    'is_active': isActive,
    'purchase_date': purchaseDate,
    'expiry_date': expiryDate,
    'is_permanent': isPermanent,
    'salesperson_id': salespersonId,
    'sales_type': salesType,
    'sales_commission': salesCommission,
    'created_at': createdAt,
  };
}

class PatientSummary {
  const PatientSummary({
    required this.id,
    required this.patientId,
    required this.name,
    this.phone,
    this.joinDate,
    this.membershipNo,
    this.initialSymptoms,
    this.activePackages = const [],
    this.activePackageCount = 0,
    this.totalRemainingSessions = 0,
    this.lastTreatmentDate,
  });

  final int id;
  final String patientId;
  final String name;
  final String? phone;
  final String? joinDate;
  final String? membershipNo;
  final String? initialSymptoms;
  final List<PatientPackage> activePackages;
  final int activePackageCount;
  final int totalRemainingSessions;
  final String? lastTreatmentDate;

  String get displayTitle => name;

  factory PatientSummary.fromJson(Map<String, dynamic> json) {
    return PatientSummary(
      id: readInt(json['id']),
      patientId: readString(json['patient_id']),
      name: readString(json['name']),
      phone: readNullableString(json['phone']),
      joinDate: readNullableString(json['join_date']),
      membershipNo: readNullableString(json['membership_no']),
      initialSymptoms: readNullableString(json['initial_symptoms']),
      activePackages: readObjectList(
        json['active_packages'],
      ).map(PatientPackage.fromJson).toList(growable: false),
      activePackageCount: readInt(json['active_package_count']),
      totalRemainingSessions: readInt(json['total_remaining_sessions']),
      lastTreatmentDate: readNullableString(json['last_treatment_date']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'patient_id': patientId,
    'name': name,
    'phone': phone,
    'join_date': joinDate,
    'membership_no': membershipNo,
    'initial_symptoms': initialSymptoms,
    'active_package_count': activePackageCount,
    'total_remaining_sessions': totalRemainingSessions,
    'last_treatment_date': lastTreatmentDate,
  };
}

class Pagination {
  const Pagination({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.totalPages,
    this.hasMore,
  });

  final int currentPage;
  final int perPage;
  final int total;
  final int totalPages;
  final bool? hasMore;

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: readInt(json['current_page']),
      perPage: readInt(json['per_page']),
      total: readInt(json['total']),
      totalPages: readInt(json['total_pages']),
      hasMore: json['has_more'] == null ? null : readBool(json['has_more']),
    );
  }
}

class PatientListResponse {
  const PatientListResponse({required this.list, required this.pagination});

  final List<PatientSummary> list;
  final Pagination pagination;

  factory PatientListResponse.fromJson(Map<String, dynamic> json) {
    return PatientListResponse(
      list: readObjectList(
        json['list'],
      ).map(PatientSummary.fromJson).toList(growable: false),
      pagination: Pagination.fromJson(
        asJsonMap(json['pagination']) ?? const {},
      ),
    );
  }
}

class PatientDetailResponse {
  const PatientDetailResponse({
    required this.patient,
    required this.packages,
    required this.recentConsumptions,
  });

  final PatientSummary patient;
  final List<PatientPackage> packages;
  final List<ConsumptionRecord> recentConsumptions;

  factory PatientDetailResponse.fromJson(Map<String, dynamic> json) {
    return PatientDetailResponse(
      patient: PatientSummary.fromJson(
        asJsonMap(json['patient']) ?? const {},
      ),
      packages: readObjectList(
        json['packages'],
      ).map(PatientPackage.fromJson).toList(growable: false),
      recentConsumptions: readObjectList(
        json['recent_consumptions'],
      ).map(ConsumptionRecord.fromJson).toList(growable: false),
    );
  }
}

class CreatePatientRequest {
  const CreatePatientRequest({
    required this.name,
    this.patientId,
    this.phone,
    this.joinDate,
    this.membershipNo,
    this.initialSymptoms,
  });

  final String name;
  final String? patientId;
  final String? phone;
  final String? joinDate;
  final String? membershipNo;
  final String? initialSymptoms;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (patientId != null && patientId!.isNotEmpty) 'patient_id': patientId,
      if (phone != null && phone!.isNotEmpty) 'phone': phone,
      if (joinDate != null && joinDate!.isNotEmpty) 'join_date': joinDate,
      if (membershipNo != null && membershipNo!.isNotEmpty)
        'membership_no': membershipNo,
      if (initialSymptoms != null && initialSymptoms!.isNotEmpty)
        'initial_symptoms': initialSymptoms,
    };
  }
}

