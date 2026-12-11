import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/demo_mode/demo_mode_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/breakpoints.dart';
import '../../consumptions/providers/consumption_entries.dart';
import '../models/patient_models.dart';
import '../providers/patient_selection_provider.dart';
import '../providers/patients_controller.dart';
import 'new_patient_dialog.dart';
import 'patient_detail_panel.dart';

class PatientsPage extends ConsumerStatefulWidget {
  const PatientsPage({super.key});

  @override
  ConsumerState<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends ConsumerState<PatientsPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  int? _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = ref.read(patientSelectionProvider);
    Future(() {
      if (mounted) ref.read(patientsListControllerProvider.notifier).search('');
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 120) {
      ref.read(patientsListControllerProvider.notifier).loadMore();
    }
  }

  Future<void> _createPatient() async {
    final created = await showNewPatientDialog(context);
    if (created == null || !mounted) return;
    // 新建后刷新列表并自动选中
    await ref.read(patientsListControllerProvider.notifier).search('');
    if (!mounted) return;
    setState(() => _selectedId = created.id);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int?>(patientSelectionProvider, (previous, next) {
      if (next != null && next != _selectedId && mounted) {
        setState(() => _selectedId = next);
      }
    });
    final state = ref.watch(patientsListControllerProvider);
    final isTablet = Breakpoints.isTablet(context);

    if (isTablet) {
      return Row(
        children: [
          SizedBox(
            width: 400,
            child: _buildListPane(state),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: _selectedId == null
                ? const _DetailPlaceholder()
                : PatientDetailPanel(patientId: _selectedId!),
          ),
        ],
      );
    }

    // 手机：单栏推入详情
    if (_selectedId != null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => _selectedId = null),
          ),
          title: const Text('客户详情'),
        ),
        body: PatientDetailPanel(patientId: _selectedId!),
      );
    }
    return _buildListPane(state);
  }

  Widget _buildListPane(PatientsListState state) {
    final demo = ref.watch(demoModeControllerProvider.select((s) => s.enabled));
    final anonymousLauncher = ref.watch(anonymousOrderEntryProvider);
    final recordsLauncher = ref.watch(consumptionRecordsEntryProvider);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => ref
                        .read(patientsListControllerProvider.notifier)
                        .search(value),
                    decoration: InputDecoration(
                      hintText: '搜索姓名 / 电话 / 编号',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  tooltip: '无档案体验开单',
                  onPressed: anonymousLauncher == null
                      ? null
                      : () => anonymousLauncher(context),
                  icon: const Icon(Icons.add_task_outlined),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                  ),
                ),
                IconButton(
                  tooltip: '划扣记录',
                  onPressed: recordsLauncher == null
                      ? null
                      : () => recordsLauncher(context),
                  icon: const Icon(Icons.receipt_long_outlined),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                  ),
                ),
                IconButton(
                  tooltip: '新建客户',
                  onPressed: _createPatient,
                  icon: const Icon(Icons.person_add_outlined),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                  ),
                ),
              ],
            ),
          ),
          if (state.isLoading && state.list.isEmpty)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (state.errorMessage != null && state.list.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 8),
                    Text(state.errorMessage!),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: state.list.isEmpty
                  ? const Center(
                      child: Text('暂无客户，点击右上角新建',
                          style: TextStyle(color: AppColors.textSecondary)),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                      itemCount:
                          state.list.length + (state.isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= state.list.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return _PatientCard(
                          patient: state.list[index],
                          selected: _selectedId == state.list[index].id,
                          demo: demo,
                          onTap: () {
                            setState(() => _selectedId = state.list[index].id);
                            ref
                                .read(patientSelectionProvider.notifier)
                                .select(state.list[index].id);
                          },
                        );
                      },
                    ),
            ),
        ],
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  const _PatientCard({
    required this.patient,
    required this.selected,
    required this.demo,
    required this.onTap,
  });

  final PatientSummary patient;
  final bool selected;
  final bool demo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badges = patient.activePackages.take(2).toList();
    final extra = patient.activePackages.length - badges.length;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: selected ? AppColors.primary.withValues(alpha: 0.08) : null,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.primary,
          child: Text(
            patient.name.isNotEmpty ? patient.name.characters.first : '?',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                patient.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              '${patient.totalRemainingSessions}',
              style: const TextStyle(
                color: AppColors.success,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 2),
              child: Text(
                '次',
                style: TextStyle(
                  color: AppColors.success,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              patient.patientId,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (badges.isEmpty)
                  const Text('暂无有效套餐',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 12)),
                for (final pkg in badges)
                  _PackageBadge(name: pkg.packageName),
                if (extra > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('+$extra',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        )),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PackageBadge extends StatelessWidget {
  const _PackageBadge({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DetailPlaceholder extends StatelessWidget {
  const _DetailPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.contact_page_outlined,
              size: 64, color: AppColors.textSecondary),
          SizedBox(height: 12),
          Text('选择左侧客户查看档案详情',
              style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
