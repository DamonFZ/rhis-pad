import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../patients/models/patient_models.dart';

/// 从客户详情发起「快速划扣」的入口。默认空，由划扣模块在应用根覆写真实实现。
typedef PatientActionLauncher = Future<void> Function(
  BuildContext context,
  PatientSummary patient,
);

final quickDeductEntryProvider = Provider<PatientActionLauncher?>((ref) => null);

/// 从任意位置发起「无档案体验开单」的入口。默认空，由划扣模块在应用根覆写。
typedef AnonymousOrderLauncher = Future<void> Function(BuildContext context);

final anonymousOrderEntryProvider =
    Provider<AnonymousOrderLauncher?>((ref) => null);

/// 打开「今日/近期划扣记录」的入口。默认空，由划扣模块在应用根覆写。
typedef ConsumptionRecordsLauncher = Future<void> Function(BuildContext context);

final consumptionRecordsEntryProvider =
    Provider<ConsumptionRecordsLauncher?>((ref) => null);
