# RHIS 康复管理系统 Android Pad 客户端开发规范

## Git 提交强制规范

每完成一个 Feature、UI/性能/代码优化或 Bug 修复，必须立即执行 `git status` 检查全部工作区变更，将所有与本次任务相关的修改、新增和删除文件完整提交到 Git，不得遗漏关联文件，也不得把多个无关改动堆积为一次提交。

提交信息使用中文简明描述本次改动，并使用以下前缀之一：

- `feat:`：新功能
- `fix:`：缺陷修复
- `refactor:`：重构
- `style:`：样式或格式调整
- `chore:`：工程、依赖、配置或文档等杂项变更

严禁将 `.env`、密钥、敏感凭据、虚拟环境、缓存及构建产物提交到 Git。

## 技术栈规范

- 使用 Flutter 开发，同时适配 Android 手机（竖屏/横屏）与 Android Pad（横屏/竖屏），覆盖 10–13 寸平板。
- 状态管理使用 `flutter_riverpod`。
- 路由使用 `go_router`。
- 网络层使用 `dio`。
- 本地存储使用 `shared_preferences`。
- Model 层采用清晰、手写的 `fromJson` / `toJson`，避免重度依赖代码生成阻塞迭代。

## 响应式与适配规范

- 统一使用宽度断点判断布局：宽度 `>= 840dp` 视为平板/宽屏，采用平板双栏 + 左侧 `NavigationRail`；宽度 `< 840dp` 视为手机窄屏，采用单栏 + 底部 `NavigationBar`。断点常量统一从 `lib/core/theme/breakpoints.dart` 读取，禁止在页面中散落硬编码数值。
- 所有 `Dialog` / `BottomSheet` / 长表单页面必须包裹 `SafeArea` + 可滚动容器（`SingleChildScrollView` 或 `ListView`），并通过 `ConstrainedBox` 限制最大宽度；严禁出现 `RenderFlex overflow` 黄色溢出。
- 所有含输入框的页面必须正确处理软键盘弹起（`Scaffold.resizeToAvoidBottomInset` 默认为 true，搭配可滚动内容），聚焦输入框需可见、不被键盘遮挡。
- 适配方向：允许手机与平板自由旋转（竖屏/横屏均可用），不在 `AndroidManifest.xml` 写死 `screenOrientation`，也不在 `main.dart` 调用 `SystemChrome.setPreferredOrientations` 锁死方向。

## 接口契约铁律

所有接口路径、请求与响应字段名、枚举值以及评估 JSON 键名，必须 100% 严格遵循 `docs/RHIS_API_CONTRACT.md` 与 `docs/RHIS_BODY_MAP.md`。禁止凭经验猜测、自行创造或擅自更改字段；契约未明确时必须先核实，不得用假定结构替代。

## 财务安全红线

客户端严禁自行计算提成、套餐剩余次数、到期日或活动赠送次数。所有账目、次数、有效期及赠送相关的计算结果，一律以后端 API 返回为准；客户端只负责按接口字段展示和发起合法操作。
