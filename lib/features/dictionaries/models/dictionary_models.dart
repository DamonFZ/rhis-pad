import '../../../core/network/json_value.dart';

class DictionaryOption {
  const DictionaryOption({required this.value, required this.label});

  final int value;
  final String label;

  factory DictionaryOption.fromJson(Map<String, dynamic> json) {
    return DictionaryOption(
      value: readInt(json['value']),
      label: readString(json['label']),
    );
  }

  Map<String, dynamic> toJson() => {'value': value, 'label': label};
}

class DictionaryEmployee {
  const DictionaryEmployee({
    required this.id,
    required this.name,
    this.username,
    this.position,
    this.resignedAt,
  });

  final int id;
  final String name;
  final String? username;
  final String? position;
  final String? resignedAt;

  factory DictionaryEmployee.fromJson(Map<String, dynamic> json) {
    return DictionaryEmployee(
      id: readInt(json['id']),
      name: readString(json['name']),
      username: readNullableString(json['username']),
      position: readNullableString(json['position']),
      resignedAt: readNullableString(json['resigned_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'position': position,
    'resigned_at': resignedAt,
  };
}

class RehabPackage {
  const RehabPackage({
    required this.id,
    required this.packageCode,
    required this.name,
    this.description,
    this.price,
    required this.totalSessions,
    required this.validityDays,
    this.validStartDate,
    this.validEndDate,
    required this.packageType,
    this.originalPrice,
    this.averagePrice,
    required this.isExtendable,
    required this.extensionDays,
    required this.isShareable,
    this.serviceCommission,
  });

  final int id;
  final String packageCode;
  final String name;
  final String? description;
  final String? price;
  final int totalSessions;
  final int validityDays;
  final String? validStartDate;
  final String? validEndDate;
  final String packageType;
  final String? originalPrice;
  final String? averagePrice;
  final bool isExtendable;
  final int extensionDays;
  final bool isShareable;
  final String? serviceCommission;

  factory RehabPackage.fromJson(Map<String, dynamic> json) {
    return RehabPackage(
      id: readInt(json['id']),
      packageCode: readString(json['package_code']),
      name: readString(json['name']),
      description: readNullableString(json['description']),
      price: readNullableString(json['price']),
      totalSessions: readInt(json['total_sessions']),
      validityDays: readInt(json['validity_days']),
      validStartDate: readNullableString(json['valid_start_date']),
      validEndDate: readNullableString(json['valid_end_date']),
      packageType: readString(json['package_type']),
      originalPrice: readNullableString(json['original_price']),
      averagePrice: readNullableString(json['average_price']),
      isExtendable: readBool(json['is_extendable']),
      extensionDays: readInt(json['extension_days']),
      isShareable: readBool(json['is_shareable']),
      serviceCommission: readNullableString(json['service_commission']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'package_code': packageCode,
    'name': name,
    'description': description,
    'price': price,
    'total_sessions': totalSessions,
    'validity_days': validityDays,
    'valid_start_date': validStartDate,
    'valid_end_date': validEndDate,
    'package_type': packageType,
    'original_price': originalPrice,
    'average_price': averagePrice,
    'is_extendable': isExtendable,
    'extension_days': extensionDays,
    'is_shareable': isShareable,
    'service_commission': serviceCommission,
  };
}

class CampaignRule {
  const CampaignRule({
    required this.rehabPackageId,
    required this.rehabPackageName,
    required this.extraCount,
  });

  final int rehabPackageId;
  final String rehabPackageName;
  final int extraCount;

  factory CampaignRule.fromJson(Map<String, dynamic> json) {
    return CampaignRule(
      rehabPackageId: readInt(json['rehab_package_id']),
      rehabPackageName: readString(json['rehab_package_name']),
      extraCount: readInt(json['extra_count']),
    );
  }

  Map<String, dynamic> toJson() => {
    'rehab_package_id': rehabPackageId,
    'rehab_package_name': rehabPackageName,
    'extra_count': extraCount,
  };
}

class Campaign {
  const Campaign({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.rules,
  });

  final int id;
  final String name;
  final String startDate;
  final String endDate;
  final List<CampaignRule> rules;

  factory Campaign.fromJson(Map<String, dynamic> json) {
    return Campaign(
      id: readInt(json['id']),
      name: readString(json['name']),
      startDate: readString(json['start_date']),
      endDate: readString(json['end_date']),
      rules: readObjectList(
        json['rules'],
      ).map(CampaignRule.fromJson).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'start_date': startDate,
    'end_date': endDate,
    'rules': rules.map((rule) => rule.toJson()).toList(),
  };
}

class AssessmentField {
  const AssessmentField({
    required this.key,
    required this.label,
    required this.options,
  });

  final String key;
  final String label;
  final List<String> options;

  factory AssessmentField.fromJson(Map<String, dynamic> json) {
    return AssessmentField(
      key: readString(json['key']),
      label: readString(json['label']),
      options: readStringList(json['options']),
    );
  }

  Map<String, dynamic> toJson() => {
    'key': key,
    'label': label,
    if (options.isNotEmpty) 'options': options,
  };
}

class CircumferenceDictionary {
  const CircumferenceDictionary({required this.unit, required this.fields});

  final String unit;
  final List<AssessmentField> fields;

  factory CircumferenceDictionary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const CircumferenceDictionary(unit: 'cm', fields: []);
    }
    return CircumferenceDictionary(
      unit: readString(json['unit']),
      fields: readObjectList(
        json['fields'],
      ).map(AssessmentField.fromJson).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'unit': unit,
    'fields': fields.map((field) => field.toJson()).toList(),
  };
}

class FlexibilityDictionary {
  const FlexibilityDictionary({required this.options, required this.fields});

  final List<String> options;
  final List<AssessmentField> fields;

  factory FlexibilityDictionary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const FlexibilityDictionary(options: [], fields: []);
    }
    return FlexibilityDictionary(
      options: readStringList(json['options']),
      fields: readObjectList(
        json['fields'],
      ).map(AssessmentField.fromJson).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'options': options,
    'fields': fields.map((field) => field.toJson()).toList(),
  };
}

class PostureView {
  const PostureView({
    required this.view,
    required this.label,
    required this.fields,
  });

  final String view;
  final String label;
  final List<AssessmentField> fields;

  factory PostureView.fromJson(Map<String, dynamic> json) {
    return PostureView(
      view: readString(json['view']),
      label: readString(json['label']),
      fields: readObjectList(
        json['fields'],
      ).map(AssessmentField.fromJson).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'view': view,
    'label': label,
    'fields': fields.map((field) => field.toJson()).toList(),
  };
}

class PostureTagsDictionary {
  const PostureTagsDictionary({required this.multiple, required this.views});

  final bool multiple;
  final List<PostureView> views;

  factory PostureTagsDictionary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const PostureTagsDictionary(multiple: true, views: []);
    }
    return PostureTagsDictionary(
      multiple: readBool(json['multiple'], fallback: true),
      views: readObjectList(
        json['views'],
      ).map(PostureView.fromJson).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'multiple': multiple,
    'views': views.map((view) => view.toJson()).toList(),
  };
}

class AssessmentDictionary {
  const AssessmentDictionary({
    required this.assessmentTypes,
    required this.statuses,
    required this.circumference,
    required this.flexibility,
    required this.postureTags,
  });

  final List<DictionaryOption> assessmentTypes;
  final List<DictionaryOption> statuses;
  final CircumferenceDictionary circumference;
  final FlexibilityDictionary flexibility;
  final PostureTagsDictionary postureTags;

  factory AssessmentDictionary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AssessmentDictionary(
        assessmentTypes: const [],
        statuses: const [],
        circumference: CircumferenceDictionary.fromJson(null),
        flexibility: FlexibilityDictionary.fromJson(null),
        postureTags: PostureTagsDictionary.fromJson(null),
      );
    }
    return AssessmentDictionary(
      assessmentTypes: readObjectList(
        json['assessment_types'],
      ).map(DictionaryOption.fromJson).toList(growable: false),
      statuses: readObjectList(
        json['statuses'],
      ).map(DictionaryOption.fromJson).toList(growable: false),
      circumference: CircumferenceDictionary.fromJson(
        asJsonMap(json['circumference']),
      ),
      flexibility: FlexibilityDictionary.fromJson(
        asJsonMap(json['flexibility']),
      ),
      postureTags: PostureTagsDictionary.fromJson(
        asJsonMap(json['posture_tags']),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'assessment_types': assessmentTypes.map((item) => item.toJson()).toList(),
    'statuses': statuses.map((item) => item.toJson()).toList(),
    'circumference': circumference.toJson(),
    'flexibility': flexibility.toJson(),
    'posture_tags': postureTags.toJson(),
  };
}

class DictionaryBundle {
  const DictionaryBundle({
    required this.employees,
    required this.rehabPackages,
    required this.campaigns,
    required this.assessmentDictionary,
    required this.appointmentStatuses,
    required this.consumptionSourceTypes,
  });

  final List<DictionaryEmployee> employees;
  final List<RehabPackage> rehabPackages;
  final List<Campaign> campaigns;
  final AssessmentDictionary assessmentDictionary;
  final List<DictionaryOption> appointmentStatuses;
  final List<DictionaryOption> consumptionSourceTypes;

  factory DictionaryBundle.empty() {
    return DictionaryBundle.fromJson(const {});
  }

  factory DictionaryBundle.fromJson(Map<String, dynamic> json) {
    return DictionaryBundle(
      employees: readObjectList(
        json['employees'],
      ).map(DictionaryEmployee.fromJson).toList(growable: false),
      rehabPackages: readObjectList(
        json['rehab_packages'],
      ).map(RehabPackage.fromJson).toList(growable: false),
      campaigns: readObjectList(
        json['campaigns'],
      ).map(Campaign.fromJson).toList(growable: false),
      assessmentDictionary: AssessmentDictionary.fromJson(
        asJsonMap(json['assessment_dictionary']),
      ),
      appointmentStatuses: readObjectList(
        json['appointment_statuses'],
      ).map(DictionaryOption.fromJson).toList(growable: false),
      consumptionSourceTypes: readObjectList(
        json['consumption_source_types'],
      ).map(DictionaryOption.fromJson).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'employees': employees.map((item) => item.toJson()).toList(),
    'rehab_packages': rehabPackages.map((item) => item.toJson()).toList(),
    'campaigns': campaigns.map((item) => item.toJson()).toList(),
    'assessment_dictionary': assessmentDictionary.toJson(),
    'appointment_statuses': appointmentStatuses
        .map((item) => item.toJson())
        .toList(),
    'consumption_source_types': consumptionSourceTypes
        .map((item) => item.toJson())
        .toList(),
  };
}
