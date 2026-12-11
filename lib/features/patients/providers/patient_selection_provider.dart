import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 跨模块选择客户：预约详情「查看客户」等场景写入，客户档案页监听后自动打开详情。
final patientSelectionProvider =
    NotifierProvider<PatientSelectionController, int?>(
      PatientSelectionController.new,
    );

class PatientSelectionController extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? id) => state = id;
}
