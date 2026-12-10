import 'package:flutter/material.dart';

import '../../../shared/widgets/phase_placeholder_page.dart';

class AssessmentsPage extends StatelessWidget {
  const AssessmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholderPage(
      moduleName: '体态评估',
      icon: Icons.accessibility_new_outlined,
      description: '后续用于围度、柔软度、体态标签及实景画板评估。',
      contractStatus: 'Phase 0 已提供评估字典与 JSON 结构契约，业务评估接口尚未开放。',
    );
  }
}
