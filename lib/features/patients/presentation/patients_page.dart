import 'package:flutter/material.dart';

import '../../../shared/widgets/phase_placeholder_page.dart';

class PatientsPage extends StatelessWidget {
  const PatientsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholderPage(
      moduleName: '客户档案',
      icon: Icons.folder_shared_outlined,
      description: '后续用于客户资料、套餐、划扣签字与消费记录。',
      contractStatus: 'Phase 0 尚未开放客户搜索、详情、建档、套餐与划扣接口。',
    );
  }
}
