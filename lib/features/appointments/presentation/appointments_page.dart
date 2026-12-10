import 'package:flutter/material.dart';

import '../../../shared/widgets/phase_placeholder_page.dart';

class AppointmentsPage extends StatelessWidget {
  const AppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholderPage(
      moduleName: '预约看板',
      icon: Icons.calendar_month_outlined,
      description: '后续用于门店预约排班、到店状态与高频履约作业。',
      contractStatus: 'Phase 0 尚未开放预约列表、创建、修改、取消或履约接口。',
    );
  }
}
