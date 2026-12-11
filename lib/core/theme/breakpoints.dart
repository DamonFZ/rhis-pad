import 'package:flutter/widgets.dart';

/// 全局响应式断点，供手机单栏 / 平板双栏一致复用。
abstract final class Breakpoints {
  /// 宽度 >= 840dp 视为平板/宽屏：侧边 NavigationRail + 双栏布局。
  static const double tablet = 840;

  /// 更宽的工作台（>= 1100dp）可展示三栏或更宽详情。
  static const double wide = 1100;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tablet;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wide;
}
