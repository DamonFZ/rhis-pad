import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../patients/models/patient_models.dart';
import '../data/consumptions_api.dart';
import '../models/consumption_models.dart';

Future<void> showConsumptionRecordsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const ConsumptionRecordsDialog(),
  );
}

enum _Range { today, recent7, all }

class ConsumptionRecordsDialog extends ConsumerStatefulWidget {
  const ConsumptionRecordsDialog({super.key});

  @override
  ConsumerState<ConsumptionRecordsDialog> createState() =>
      _ConsumptionRecordsDialogState();
}

class _ConsumptionRecordsDialogState
    extends ConsumerState<ConsumptionRecordsDialog> {
  final _scrollController = ScrollController();
  _Range _range = _Range.today;
  int? _sourceType;
  List<ConsumptionRecord> _list = [];
  Pagination? _pagination;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    Future(_reload);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 120) {
      _loadMore();
    }
  }

  ({String? treatmentDate, String? startDate, String? endDate}) _dateParams() {
    final today = DateTime.now();
    switch (_range) {
      case _Range.today:
        return (
          treatmentDate: DateTimeUtils.formatDate(today),
          startDate: null,
          endDate: null,
        );
      case _Range.recent7:
        final start = today.subtract(const Duration(days: 6));
        return (
          treatmentDate: null,
          startDate: DateTimeUtils.formatDate(start),
          endDate: DateTimeUtils.formatDate(today),
        );
      case _Range.all:
        return (treatmentDate: null, startDate: null, endDate: null);
    }
  }

  Future<void> _reload() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final params = _dateParams();
      final result = await ref.read(consumptionsApiProvider).list(
        treatmentDate: params.treatmentDate,
        startDate: params.startDate,
        endDate: params.endDate,
        sourceType: _sourceType,
        page: 1,
        perPage: 20,
      );
      if (!mounted) return;
      setState(() {
        _list = result.list;
        _pagination = result.pagination;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = error is ApiException ? error.message : error.toString();
      });
    }
  }

  Future<void> _loadMore() async {
    final pagination = _pagination;
    if (_isLoadingMore ||
        _isLoading ||
        pagination == null ||
        pagination.currentPage >= pagination.totalPages) {
      return;
    }
    setState(() => _isLoadingMore = true);
    try {
      final params = _dateParams();
      final result = await ref.read(consumptionsApiProvider).list(
        treatmentDate: params.treatmentDate,
        startDate: params.startDate,
        endDate: params.endDate,
        sourceType: _sourceType,
        page: pagination.currentPage + 1,
        perPage: 20,
      );
      if (!mounted) return;
      setState(() {
        _list = [..._list, ...result.list];
        _pagination = result.pagination;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 760,
            maxHeight: MediaQuery.sizeOf(context).height * 0.92,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
                child: Row(
                  children: [
                    Text('划扣 / 体验记录',
                        style: Theme.of(context).textTheme.titleLarge),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _choiceChip('今日', _range == _Range.today,
                        () => _setRange(_Range.today)),
                    _choiceChip('近 7 天', _range == _Range.recent7,
                        () => _setRange(_Range.recent7)),
                    _choiceChip('全部', _range == _Range.all,
                        () => _setRange(_Range.all)),
                    const SizedBox(width: 4),
                    _choiceChip('全部来源', _sourceType == null,
                        () => _setSource(null)),
                    _choiceChip('会员', _sourceType == 0, () => _setSource(0)),
                    _choiceChip('体验', _sourceType == 1, () => _setSource(1)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _buildBody(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _choiceChip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  void _setRange(_Range range) {
    if (_range == range) return;
    setState(() => _range = range);
    Future(_reload);
  }

  void _setSource(int? source) {
    if (_sourceType == source) return;
    setState(() => _sourceType = source);
    Future(_reload);
  }

  Widget _buildBody() {
    if (_isLoading && _list.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _list.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 8),
            Text(_error!),
          ],
        ),
      );
    }
    if (_list.isEmpty) {
      return const Center(
        child: Text('暂无记录',
            style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      itemCount: _list.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _list.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return _RecordTile(record: _list[index]);
      },
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record});
  final ConsumptionRecord record;

  @override
  Widget build(BuildContext context) {
    final isAnonymous = record.isAnonymous;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isAnonymous
                        ? const Color(0xFFF1EFE9)
                        : const Color(0xFFE7F0FA),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    record.sourceLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: isAnonymous
                          ? AppColors.textSecondary
                          : AppColors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    record.treatmentDate ?? '',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (record.amount != null && record.amount!.isNotEmpty)
                  Text('¥${record.amount}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              isAnonymous
                  ? (record.patientName ?? '散客体验')
                  : (record.patientName ?? '—'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              [
                if (record.packageName?.isNotEmpty == true)
                  record.packageName!,
                if (record.deductedSessions != null)
                  '扣减 ${record.deductedSessions} 次',
                if (record.remainingSessions != null)
                  '剩余 ${record.remainingSessions} 次',
                if (record.treatmentContent?.isNotEmpty == true)
                  record.treatmentContent!,
              ].join(' · '),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            if (record.therapists.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '康复师：${record.therapists.map((t) => t.name).join('、')}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
