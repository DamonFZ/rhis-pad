import 'package:flutter/material.dart';

import '../../../shared/widgets/phase_placeholder_page.dart';

class SpineMappingPage extends StatelessWidget {
  const SpineMappingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholderPage(
      moduleName: '神经映射',
      icon: Icons.hub_outlined,
      description: '后续用于神经映射面诊与身体区域标记。',
      contractStatus: 'Phase 0 已纳入身体部位键名文档，面诊业务接口尚未开放。',
    );
  }
}
