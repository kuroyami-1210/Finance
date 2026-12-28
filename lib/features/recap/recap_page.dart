import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/data_error_view.dart';
import '../../core/widgets/month_selector.dart';
import '../../domain/finance_calculations.dart';
import '../../providers/app_providers.dart';
import 'charts_recap_tab.dart';
import 'monthly_recap_tab.dart';

class RecapPage extends ConsumerStatefulWidget {
  const RecapPage({super.key});

  @override
  ConsumerState<RecapPage> createState() => _RecapPageState();
}

class _RecapPageState extends ConsumerState<RecapPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: ref.read(recapTabProvider),
    )..addListener(_handleTabChanged);
  }

  void _handleTabChanged() {
    if (_tabController.indexIsChanging) return;
    ref.read(recapTabProvider.notifier).select(_tabController.index);
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_handleTabChanged)
      ..dispose();
    super.dispose();
  }

  Future<void> _pickMonth(DateTime selectedMonth) async {
    final currentMonth = monthStart(DateTime.now());
    final result = await showMonthPicker(
      context,
      initialMonth: selectedMonth,
      selectedMonth: selectedMonth,
      firstMonth: DateTime(1990, 1),
      lastMonth: currentMonth,
    );
    if (result?.month == null || !mounted) return;
    ref.read(selectedMonthProvider.notifier).select(result!.month!);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedMonth = ref.watch(selectedMonthProvider);
    final currentMonth = monthStart(DateTime.now());
    final dataAsync = ref.watch(financeDataProvider);

    ref.listen<int>(recapTabProvider, (previous, next) {
      if (_tabController.index != next) {
        _tabController.animateTo(next);
      }
    });

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rekap Keuangan', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  'Ringkasan bulanan dan grafik keuanganmu',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                MonthSelector(
                  month: selectedMonth,
                  onPrevious: () =>
                      ref.read(selectedMonthProvider.notifier).previous(),
                  onNext: selectedMonth.isBefore(currentMonth)
                      ? () => ref.read(selectedMonthProvider.notifier).next()
                      : null,
                  onTapMonth: () => _pickMonth(selectedMonth),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.chipBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: TabBar(
                controller: _tabController,
                dividerColor: Colors.transparent,
                dividerHeight: 0,
                indicatorSize: TabBarIndicatorSize.tab,
                indicatorPadding: EdgeInsets.zero,
                labelPadding: EdgeInsets.zero,
                splashFactory: NoSplash.splashFactory,
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0F123B2E),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: AppColors.primaryDark,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(
                    key: ValueKey('recap-tab-monthly'),
                    height: 42,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_month_rounded, size: 18),
                        SizedBox(width: 6),
                        Text('Bulanan'),
                      ],
                    ),
                  ),
                  Tab(
                    key: ValueKey('recap-tab-charts'),
                    height: 42,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bar_chart_rounded, size: 18),
                        SizedBox(width: 6),
                        Text('Grafik'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: dataAsync.when(
              data: (data) => TabBarView(
                controller: _tabController,
                children: [
                  MonthlyRecapTab(data: data, month: selectedMonth),
                  ChartsRecapTab(data: data, month: selectedMonth),
                ],
              ),
              loading: () => const LoadingView(),
              error: (error, stackTrace) => const DataErrorView(),
            ),
          ),
        ],
      ),
    );
  }
}
