import 'package:flutter/material.dart';

import '../../../shared/widgets/phase_placeholder_page.dart';

class ImagingPage extends StatelessWidget {
  const ImagingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholderPage(
      moduleName: '影像对比',
      icon: Icons.compare_outlined,
      description: '后续用于康复影像查看、同屏对比与记录关联。',
      contractStatus: 'Phase 0 尚未开放影像上传、列表、详情与康复记录接口。',
    );
  }
}
