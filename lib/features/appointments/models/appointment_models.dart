import '../../../core/network/json_value.dart';
import '../../../core/utils/date_time_utils.dart';

class AppointmentTherapist {
  const AppointmentTherapist({
    required this.id,
    required this.name,
    this.username,
    this.position,
  });

  final int id;
  final String name;
  final String? username;
  final String? position;

  factory AppointmentTherapist.fromJson(Map<String, dynamic> json) {
    return AppointmentTherapist(
      id: readInt(json['id']),
      name: readString(json['name']),
      username: readNullableString(json['username']),
      position: readNullableString(json['position']),
    );
  }
}

class Appointment {
  const Appointment({
    required this.id,
    required this.therapistId,
    required this.status,
    required this.startTime,
    required this.endTime,
    this.patientProfileId,
    this.clientName = '',
    this.isGuest = false,
    this.guestName,
    this.therapist,
    this.statusLabel = '',
    this.remark,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int? patientProfileId;
  final String clientName;
  final bool isGuest;
  final String? guestName;
  final int therapistId;
  final AppointmentTherapist? therapist;
  final String startTime;
  final String endTime;
  final int status;
  final String statusLabel;
  final String? remark;
  final String? createdAt;
  final String? updatedAt;

  /// 展示用客户名：散客取 guest_name，否则取 client_name。
  String get displayClientName {
    if (isGuest && (guestName?.isNotEmpty ?? false)) {
      return guestName!;
    }
    return clientName.isEmpty ? '未命名客户' : clientName;
  }

  DateTime? get startDateTime => DateTimeUtils.parse(startTime);
  DateTime? get endDateTime => DateTimeUtils.parse(endTime);

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: readInt(json['id']),
      patientProfileId: json['patient_profile_id'] == null
          ? null
          : readInt(json['patient_profile_id']),
      clientName: readString(json['client_name']),
      isGuest: readBool(json['is_guest']),
      guestName: readNullableString(json['guest_name']),
      therapistId: readInt(json['therapist_id']),
      therapist: json['therapist'] == null
          ? null
          : AppointmentTherapist.fromJson(
              Map<String, dynamic>.from(json['therapist'] as Map),
            ),
      startTime: readString(json['start_time']),
      endTime: readString(json['end_time']),
      status: readInt(json['status']),
      statusLabel: readString(json['status_label']),
      remark: readNullableString(json['remark']),
      createdAt: readNullableString(json['created_at']),
      updatedAt: readNullableString(json['updated_at']),
    );
  }
}

class AppointmentStatus {
  static const int cancelled = 0;
  static const int booked = 1;
  static const int fulfilled = 2;

  static String labelOf(int status) {
    return switch (status) {
      cancelled => '已取消',
      booked => '已预约',
      fulfilled => '已履约',
      _ => '未知',
    };
  }
}
