import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/type_toggle.dart';
import '../../domain/finance_calculations.dart';
import '../../domain/models.dart';
import '../../domain/transaction_type.dart';

const _axisLabelStyle = TextStyle(
  fontSize: 10.5,
  fontWeight: FontWeight.w600,
  color: AppColors.textSecondary,
);

const _hiddenAxisTitles = AxisTitles(sideTitles: SideTitles(showTitles: false));

/// Tab "Grafik" pada halaman Rekap.
class ChartsRecapTab extends StatefulWidget {
  const ChartsRecapTab({super.key, required this.data, required this.month});

  final FinanceData data;
  final DateTime month;

  @override
  State<ChartsRecapTab> createState() => _ChartsRecapTabState();
}

class _ChartsRecapTabState extends State<ChartsRecapTab> {
  int _trendMonths = 6;
  TransactionType _compositionType = TransactionType.expense;
  int _touchedSection = -1;

  @override
  void didUpdateWidget(covariant ChartsRecapTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.month.year != widget.month.year ||
        oldWidget.month.month != widget.month.month) {
      _touchedSection = -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final trendPoints = buildMonthlyTrend(
      widget.data.transactions,
      widget.month,
      _trendMonths,
    );
    final breakdown = categoryBreakdownForMonth(
      widget.data.transactions,
      widget.month,
      _compositionType,
    );
    final dailyPoints = buildDailyCashflow(
      widget.data.transactions,
      widget.month,
    );
    final touchedIndex =
        _touchedSection >= 0 && _touchedSection < breakdown.length
        ? _touchedSection
        : -1;

    return CustomScrollView(
      key: const ValueKey('recap-charts-list'),
      slivers: [
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _buildTrendCard(theme, trendPoints, strings),
              const SizedBox(height: 16),
              _buildCompositionCard(theme, breakdown, touchedIndex, strings),
              const SizedBox(height: 16),
              _buildDailyCard(theme, dailyPoints, strings),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildTrendCard(
    ThemeData theme,
    List<MonthlyTrendPoint> points,
    AppStrings strings,
  ) {
    final hasData = points.any(
      (point) => point.income > 0 || point.expense > 0,
    );
    final maxValue = points.fold<int>(
      0,
      (current, point) =>
          math.max(current, math.max(point.income, point.expense)),
    );
    final maxY = _niceAxisMax(maxValue);
    final step = maxY / 4;
    final double rodWidth;
    final double barsSpace;
    if (_trendMonths >= 12) {
      rodWidth = 7;
      barsSpace = 2;
    } else if (_trendMonths >= 6) {
      rodWidth = 9;
      barsSpace = 3;
    } else {
      rodWidth = 13;
      barsSpace = 4;
    }

    return AppCard(
      key: const ValueKey('trend-card'),
      shadow: false,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.monthTrend,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      strings.trendSubtitle(
                        _trendMonths,
                        formatMonthYear(widget.month),
                      ),
                      key: const ValueKey('trend-subtitle'),
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _RangeSelector(
                selected: _trendMonths,
                onChanged: (value) {
                  if (value == _trendMonths) return;
                  setState(() => _trendMonths = value);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ChartLegend(
            entries: [
              _LegendEntry(strings.income, AppColors.income),
              _LegendEntry(strings.expense, AppColors.expense),
            ],
          ),
          const SizedBox(height: 8),
          if (!hasData)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: EmptyState(
                icon: Icons.bar_chart_rounded,
                title: strings.noTrendData,
                message: strings.trendEmptyMessage(_trendMonths),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
              ),
            )
          else
            SizedBox(
              height: 232,
              child: Padding(
                padding: const EdgeInsets.only(top: 12, right: 2),
                child: BarChart(
                  _trendChartData(
                    points: points,
                    strings: strings,
                    maxY: maxY,
                    step: step,
                    rodWidth: rodWidth,
                    barsSpace: barsSpace,
                  ),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  BarChartData _trendChartData({
    required List<MonthlyTrendPoint> points,
    required AppStrings strings,
    required double maxY,
    required double step,
    required double rodWidth,
    required double barsSpace,
  }) {
    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      minY: 0,
      maxY: maxY,
      barGroups: [
        for (var index = 0; index < points.length; index++)
          BarChartGroupData(
            x: index,
            barsSpace: barsSpace,
            barRods: [
              BarChartRodData(
                toY: points[index].income.toDouble(),
                color: AppColors.income,
                width: rodWidth,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
              BarChartRodData(
                toY: points[index].expense.toDouble(),
                color: AppColors.expense,
                width: rodWidth,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          ),
      ],
      gridData: _gridData(step),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: _hiddenAxisTitles,
        rightTitles: _hiddenAxisTitles,
        leftTitles: _leftTitles(step),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.round();
              if ((value - index).abs() > 0.01 ||
                  index < 0 ||
                  index >= points.length) {
                return const SizedBox.shrink();
              }
              if (points.length == 12) {
                const shown = {0, 2, 4, 6, 8, 11};
                if (!shown.contains(index)) return const SizedBox.shrink();
              }
              return SideTitleWidget(
                meta: meta,
                space: 8,
                child: Text(
                  formatShortMonthName(points[index].month),
                  style: _axisLabelStyle,
                ),
              );
            },
          ),
        ),
      ),
      barTouchData: BarTouchData(
        enabled: true,
        touchTooltipData: BarTouchTooltipData(
          tooltipBorderRadius: BorderRadius.circular(12),
          tooltipPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 9,
          ),
          tooltipMargin: 10,
          maxContentWidth: 190,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipColor: (group) => const Color(0xFF15221E),
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final index = group.x;
            if (index < 0 || index >= points.length) return null;
            final point = points[index];
            return BarTooltipItem(
              '${formatMonthYear(point.month)}\n',
              const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                height: 1.45,
              ),
              textAlign: TextAlign.left,
              children: [
                TextSpan(
                  text: '${strings.income}  ',
                  style: TextStyle(
                    color: Color(0xFF8DE3C2),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: formatRupiah(point.income),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: '\n${strings.expense}  ',
                  style: TextStyle(
                    color: Color(0xFFFFA9A3),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: formatRupiah(point.expense),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCompositionCard(
    ThemeData theme,
    List<CategoryTotal> breakdown,
    int touchedIndex,
    AppStrings strings,
  ) {
    final isExpense = _compositionType == TransactionType.expense;
    final total = breakdown.fold<int>(0, (sum, entry) => sum + entry.amount);

    return AppCard(
      key: const ValueKey('composition-card'),
      shadow: false,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(strings.categoryComposition, style: theme.textTheme.titleMedium),
          const SizedBox(height: 3),
          Text(
            strings.categoryChartSubtitle(
              isExpense,
              formatMonthYear(widget.month),
            ),
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 12),
          TypeToggle(
            keyPrefix: 'chart-',
            value: _compositionType,
            onChanged: (value) {
              if (value == _compositionType) return;
              setState(() {
                _compositionType = value;
                _touchedSection = -1;
              });
            },
          ),
          const SizedBox(height: 12),
          if (breakdown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: EmptyState(
                icon: Icons.donut_large_rounded,
                title: isExpense ? strings.noExpenseData : strings.noIncomeData,
                message: strings.categoryChartEmptyMessage(isExpense),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
              ),
            )
          else ...[
            _DonutChart(
              entries: breakdown,
              total: total,
              type: _compositionType,
              touchedIndex: touchedIndex,
              onSectionTouched: (index) {
                if (index != _touchedSection) {
                  setState(() => _touchedSection = index);
                }
              },
            ),
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 6),
            _CompositionLegend(
              entries: breakdown,
              selectedIndex: touchedIndex,
              onSelect: (index) {
                setState(() {
                  _touchedSection = _touchedSection == index ? -1 : index;
                });
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDailyCard(
    ThemeData theme,
    List<DailyCashflowPoint> points,
    AppStrings strings,
  ) {
    final hasData = points.any((point) => point.hasActivity);
    final maxValue = points.fold<int>(
      0,
      (current, point) =>
          math.max(current, math.max(point.income, point.expense)),
    );
    final maxY = _niceAxisMax(maxValue);
    final step = maxY / 4;
    final labelDays = _evenlySpacedDays(points.length, 5);

    return AppCard(
      key: const ValueKey('daily-card'),
      shadow: false,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(strings.dailyCashFlow, style: theme.textTheme.titleMedium),
          const SizedBox(height: 3),
          Text(
            '${strings.dailyCashFlowSubtitle} · ${formatMonthYear(widget.month)}',
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 12),
          _ChartLegend(
            entries: [
              _LegendEntry(strings.income, AppColors.income),
              _LegendEntry(strings.expense, AppColors.expense),
            ],
          ),
          const SizedBox(height: 8),
          if (!hasData)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: EmptyState(
                icon: Icons.show_chart_rounded,
                title: strings.noCashFlow,
                message: strings.dailyCashFlowEmptyMessage,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
              ),
            )
          else
            SizedBox(
              height: 232,
              child: Padding(
                padding: const EdgeInsets.only(top: 12, right: 2),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final plotWidth = math.max(
                      120.0,
                      constraints.maxWidth - 52,
                    );
                    final slot = plotWidth / points.length;
                    final rodWidth = ((slot - 2.2) / 2)
                        .clamp(1.8, 5.0)
                        .toDouble();
                    final barsSpace = points.length >= 28 ? 1.0 : 2.0;

                    return BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        minY: 0,
                        maxY: maxY,
                        barGroups: [
                          for (var index = 0; index < points.length; index++)
                            BarChartGroupData(
                              x: index,
                              barsSpace: barsSpace,
                              barRods: [
                                BarChartRodData(
                                  toY: points[index].income.toDouble(),
                                  color: AppColors.income,
                                  width: rodWidth,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(3),
                                  ),
                                ),
                                BarChartRodData(
                                  toY: points[index].expense.toDouble(),
                                  color: AppColors.expense,
                                  width: rodWidth,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(3),
                                  ),
                                ),
                              ],
                            ),
                        ],
                        gridData: _gridData(step),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: _hiddenAxisTitles,
                          rightTitles: _hiddenAxisTitles,
                          leftTitles: _leftTitles(step),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final index = value.round();
                                if ((value - index).abs() > 0.01 ||
                                    index < 0 ||
                                    index >= points.length) {
                                  return const SizedBox.shrink();
                                }
                                final day = points[index].day;
                                if (!labelDays.contains(day)) {
                                  return const SizedBox.shrink();
                                }
                                return SideTitleWidget(
                                  meta: meta,
                                  space: 8,
                                  child: Text('$day', style: _axisLabelStyle),
                                );
                              },
                            ),
                          ),
                        ),
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            tooltipBorderRadius: BorderRadius.circular(12),
                            tooltipPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            tooltipMargin: 10,
                            maxContentWidth: 170,
                            fitInsideHorizontally: true,
                            fitInsideVertically: true,
                            getTooltipColor: (group) => const Color(0xFF15221E),
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final index = group.x;
                              if (index < 0 || index >= points.length) {
                                return null;
                              }
                              final point = points[index];
                              final isIncome = rodIndex == 0;
                              final amount = isIncome
                                  ? point.income
                                  : point.expense;
                              final date = DateTime(
                                widget.month.year,
                                widget.month.month,
                                point.day,
                              );
                              return BarTooltipItem(
                                '${formatShortDate(date)}\n',
                                const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  height: 1.45,
                                ),
                                textAlign: TextAlign.left,
                                children: [
                                  TextSpan(
                                    text: isIncome
                                        ? '${strings.income}  '
                                        : '${strings.expense}  ',
                                    style: TextStyle(
                                      color: isIncome
                                          ? const Color(0xFF8DE3C2)
                                          : const Color(0xFFFFA9A3),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(
                                    text: formatRupiah(amount),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LegendEntry {
  const _LegendEntry(this.label, this.color);

  final String label;
  final Color color;
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.entries});

  final List<_LegendEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final entry in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: entry.color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                entry.label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _RangeSelector extends StatelessWidget {
  const _RangeSelector({required this.selected, required this.onChanged});

  final int selected;
  final ValueChanged<int> onChanged;

  static const _options = [3, 6, 12];

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < _options.length; index++)
            Padding(
              padding: EdgeInsets.only(left: index == 0 ? 0 : 2),
              child: Material(
                color: selected == _options[index]
                    ? Colors.white
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey('trend-range-${_options[index]}'),
                  onTap: () => onChanged(_options[index]),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 7,
                    ),
                    child: Text(
                      '${_options[index]} ${strings.monthAbbreviation}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected == _options[index]
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: selected == _options[index]
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DonutChart extends StatelessWidget {
  const _DonutChart({
    required this.entries,
    required this.total,
    required this.type,
    required this.touchedIndex,
    required this.onSectionTouched,
  });

  final List<CategoryTotal> entries;
  final int total;
  final TransactionType type;
  final int touchedIndex;
  final ValueChanged<int> onSectionTouched;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final safeIndex = touchedIndex >= 0 && touchedIndex < entries.length
        ? touchedIndex
        : -1;
    final active = safeIndex >= 0 ? entries[safeIndex] : null;
    final isExpense = type == TransactionType.expense;

    return SizedBox(
      height: 222,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: [
                for (var index = 0; index < entries.length; index++)
                  _buildSection(entries[index], index == safeIndex),
              ],
              centerSpaceRadius: 55,
              centerSpaceColor: Colors.transparent,
              sectionsSpace: 2.5,
              startDegreeOffset: -90,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  final index =
                      (!event.isInterestedForInteractions ||
                          response == null ||
                          response.touchedSection == null)
                      ? -1
                      : response.touchedSection!.touchedSectionIndex;
                  onSectionTouched(
                    index >= 0 && index < entries.length ? index : -1,
                  );
                },
              ),
            ),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          ),
          IgnorePointer(
            child: SizedBox(
              width: 96,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    active == null
                        ? (isExpense
                              ? strings.totalExpense
                              : strings.totalIncome)
                        : active.category.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: active == null ? 10.5 : 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatRupiah(active?.amount ?? total),
                      key: const ValueKey('donut-total'),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    active == null
                        ? '${entries.length} ${strings.categoriesLabel}'
                        : formatSharePercent(active.share),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  PieChartSectionData _buildSection(CategoryTotal entry, bool touched) {
    return PieChartSectionData(
      value: entry.amount.toDouble(),
      color: Color(entry.category.colorValue),
      radius: touched ? 49 : 42,
      showTitle: entry.share >= 0.15,
      title: formatSharePercent(entry.share),
      titleStyle: const TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
      cornerRadius: 2,
      borderSide: touched
          ? const BorderSide(color: Colors.white, width: 2)
          : BorderSide.none,
    );
  }
}

class _CompositionLegend extends StatelessWidget {
  const _CompositionLegend({
    required this.entries,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<CategoryTotal> entries;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < entries.length; index++)
          Padding(
            padding: EdgeInsets.only(
              bottom: index == entries.length - 1 ? 0 : 2,
            ),
            child: Material(
              color: index == selectedIndex
                  ? Color(entries[index].category.colorValue)
                        .withValues(alpha: 0.10)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: ValueKey(
                  'composition-legend-${entries[index].category.id}',
                ),
                onTap: () => onSelect(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Color(entries[index].category.colorValue),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entries[index].category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: index == selectedIndex
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatSharePercent(entries[index].share),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            formatRupiah(entries[index].amount),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

AxisTitles _leftTitles(double interval) {
  return AxisTitles(
    sideTitles: SideTitles(
      showTitles: true,
      reservedSize: 46,
      interval: interval,
      getTitlesWidget: (value, meta) {
        return SideTitleWidget(
          meta: meta,
          space: 8,
          child: Text(formatCompactNumber(value), style: _axisLabelStyle),
        );
      },
    ),
  );
}

FlGridData _gridData(double interval) {
  return FlGridData(
    show: true,
    drawVerticalLine: false,
    horizontalInterval: interval,
    getDrawingHorizontalLine: (value) => const FlLine(
      color: Color(0xFFE4EAE6),
      strokeWidth: 1,
      dashArray: [4, 4],
    ),
  );
}

/// Batas atas sumbu Y yang "bulat" dan mudah dibaca, dibagi menjadi 4 interval.
double _niceAxisMax(num rawMax, {int intervals = 4}) {
  if (rawMax <= 0) return intervals.toDouble();
  final roughStep = math.max(rawMax / intervals, 1.0);
  final magnitude = math
      .pow(10, (math.log(roughStep) / math.ln10).floor())
      .toDouble();
  final normalized = roughStep / magnitude;
  final double niceNormalized;
  if (normalized <= 1) {
    niceNormalized = 1;
  } else if (normalized <= 2) {
    niceNormalized = 2;
  } else if (normalized <= 2.5) {
    niceNormalized = 2.5;
  } else if (normalized <= 5) {
    niceNormalized = 5;
  } else {
    niceNormalized = 10;
  }
  return niceNormalized * magnitude * intervals;
}

Set<int> _evenlySpacedDays(int days, int count) {
  if (days <= count) return {for (var day = 1; day <= days; day++) day};
  final result = <int>{};
  for (var index = 0; index < count; index++) {
    final day = (1 + (days - 1) * index / (count - 1)).round();
    result.add(day);
  }
  return result;
}
