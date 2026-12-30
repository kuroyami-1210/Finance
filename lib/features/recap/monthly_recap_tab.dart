import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/category_avatar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/type_toggle.dart';
import '../../domain/finance_calculations.dart';
import '../../domain/models.dart';
import '../../domain/transaction_type.dart';
import '../../providers/app_providers.dart';
import '../transactions/transaction_form_page.dart';

/// Tab "Bulanan" pada halaman Rekap.
class MonthlyRecapTab extends ConsumerStatefulWidget {
  const MonthlyRecapTab({super.key, required this.data, required this.month});

  final FinanceData data;
  final DateTime month;

  @override
  ConsumerState<MonthlyRecapTab> createState() => _MonthlyRecapTabState();
}

class _MonthlyRecapTabState extends ConsumerState<MonthlyRecapTab> {
  TransactionType _breakdownType = TransactionType.expense;

  void _openHistory() {
    ref.read(historyFilterProvider.notifier).showMonth(widget.month);
    ref.read(selectedTabProvider.notifier).select(1);
  }

  void _addTransaction() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TransactionFormPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final recap = buildMonthlyRecap(widget.data.transactions, widget.month);
    final isExpense = _breakdownType == TransactionType.expense;
    final breakdown = recap.breakdownFor(_breakdownType);
    final hasTransactions = !recap.totals.isEmpty;

    return CustomScrollView(
      key: const ValueKey('recap-monthly-list'),
      slivers: [
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _NetSummaryCard(totals: recap.totals),
              if (recap.totals.expense > 0) ...[
                const SizedBox(height: 16),
                _SpendingChart(
                  days: buildDailyCashflow(
                    widget.data.transactions,
                    widget.month,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _TotalCard(
                        key: const ValueKey('recap-income-card'),
                        label: strings.income,
                        amount: recap.totals.income,
                        comparison: recap.incomeComparison,
                        isIncome: true,
                        amountKey: const ValueKey('recap-income-amount'),
                        comparisonKey: const ValueKey(
                          'recap-income-comparison',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TotalCard(
                        key: const ValueKey('recap-expense-card'),
                        label: strings.expense,
                        amount: recap.totals.expense,
                        comparison: recap.expenseComparison,
                        isIncome: false,
                        amountKey: const ValueKey('recap-expense-amount'),
                        comparisonKey: const ValueKey(
                          'recap-expense-comparison',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const ValueKey('recap-open-history'),
                  onPressed: _openHistory,
                  icon: const Icon(Icons.receipt_long_rounded, size: 18),
                  label: Text(
                    strings.historyForMonth.replaceFirst(
                      '{month}',
                      formatMonthYear(widget.month),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryDark,
                    side: BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(strings.categoryDetails, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                strings.categoryBreakdownDescription,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              if (hasTransactions) ...[
                TypeToggle(
                  keyPrefix: 'recap-',
                  value: _breakdownType,
                  onChanged: (value) {
                    if (value == _breakdownType) return;
                    setState(() => _breakdownType = value);
                  },
                ),
                const SizedBox(height: 12),
                if (breakdown.isEmpty)
                  AppCard(
                    shadow: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: EmptyState(
                      icon: isExpense
                          ? Icons.shopping_bag_rounded
                          : Icons.savings_rounded,
                      title: isExpense
                          ? strings.noExpenseData
                          : strings.noIncomeData,
                      message: strings.chartEmptyMessage,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 26,
                      ),
                    ),
                  )
                else
                  _BreakdownCard(entries: breakdown),
              ] else
                AppCard(
                  shadow: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: EmptyState(
                    icon: Icons.inbox_rounded,
                    title: strings.emptyTransactionsForMonth.replaceFirst(
                      '{month}',
                      formatMonthYear(widget.month),
                    ),
                    message: strings.startRecordingTransactions,
                    actionLabel: strings.addTransaction,
                    actionIcon: Icons.add_rounded,
                    onAction: _addTransaction,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 24,
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _NetSummaryCard extends StatelessWidget {
  const _NetSummaryCard({required this.totals});
  final MonthTotals totals;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final net = totals.net;
    final String statusLabel;
    final IconData statusIcon;
    if (net > 0) {
      statusLabel = strings.surplus;
      statusIcon = Icons.trending_up_rounded;
    } else if (net < 0) {
      statusLabel = strings.deficit;
      statusIcon = Icons.trending_down_rounded;
    } else {
      statusLabel = strings.balanced;
      statusIcon = Icons.trending_flat_rounded;
    }

    final color = net == 0
        ? AppColors.textSecondary
        : net > 0
        ? AppColors.income
        : AppColors.expense;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.monthDifference,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(
                  formatRupiah(net),
                  key: const ValueKey('recap-net-total'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(statusIcon, size: 16, color: color),
                  const SizedBox(width: 5),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SpendingChart extends StatelessWidget {
  const _SpendingChart({required this.days});

  final List<DailyCashflowPoint> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    // Six date ranges cover every day, including the 31st.
    final amounts = List.filled(6, 0);
    for (final day in days) {
      amounts[((day.day - 1) ~/ 5).clamp(0, 5)] += day.expense;
    }
    final peak = amounts.reduce((a, b) => a > b ? a : b);
    return AppCard(
      key: const ValueKey('monthly-spending'),
      shadow: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(strings.expense, style: theme.textTheme.titleSmall),
              ),
              Text(
                strings.isEnglish ? 'By date' : 'Per tanggal',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < amounts.length; i++)
                Expanded(
                  child: _SpendingBar(
                    range: '${i * 5 + 1}–${i == 5 ? days.length : (i + 1) * 5}',
                    amount: amounts[i],
                    peak: peak,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpendingBar extends StatelessWidget {
  const _SpendingBar({
    required this.range,
    required this.amount,
    required this.peak,
  });

  final String range;
  final int amount;
  final int peak;

  @override
  Widget build(BuildContext context) {
    final highest = amount == peak;
    return Tooltip(
      triggerMode: TooltipTriggerMode.tap,
      message: '$range · ${formatRupiah(amount)}',
      child: Column(
        children: [
          if (highest)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              margin: const EdgeInsets.only(bottom: 5),
              decoration: BoxDecoration(
                color: AppColors.textPrimary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatCompactNumber(amount),
                  style: const TextStyle(fontSize: 10, color: Colors.white),
                ),
              ),
            ),
          Container(
            width: 22,
            height: peak == 0 ? 0 : 76 * amount / peak,
            decoration: BoxDecoration(
              color: highest
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.23),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              range,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    super.key,
    required this.label,
    required this.amount,
    required this.comparison,
    required this.isIncome,
    required this.amountKey,
    required this.comparisonKey,
  });

  final String label;
  final int amount;
  final AmountComparison comparison;
  final bool isIncome;
  final Key amountKey;
  final Key comparisonKey;

  Color get _trendColor {
    if (comparison.change == 0) return AppColors.textSecondary;
    if (comparison.change > 0) {
      return isIncome ? AppColors.income : AppColors.expense;
    }
    return isIncome ? AppColors.expense : AppColors.income;
  }

  IconData get _trendIcon {
    if (comparison.change > 0) return Icons.arrow_upward_rounded;
    if (comparison.change < 0) return Icons.arrow_downward_rounded;
    return Icons.trending_flat_rounded;
  }

  String _deltaText(AppStrings strings) {
    if (comparison.previous == 0) {
      if (comparison.current == 0) return strings.unchangedZero;
      return '${formatSignedRupiah(comparison.change)} (${strings.newValue})';
    }
    return '${formatSignedRupiah(comparison.change)} '
        '(${formatSignedPercent(comparison.percentChange!)})';
  }

  String _caption(AppStrings strings) => comparison.previous == 0
      ? strings.noDataLastMonth
      : strings.fromLastMonth;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final accent = isIncome ? AppColors.income : AppColors.expense;
    final soft = isIncome ? AppColors.incomeSoft : AppColors.expenseSoft;
    final icon = isIncome ? Icons.south_west_rounded : Icons.north_east_rounded;
    final trendColor = _trendColor;

    return AppCard(
      bordered: false,
      shadow: false,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Icon(icon, size: 15, color: accent),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary.withValues(alpha: 0.82),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(amount),
              key: amountKey,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_trendIcon, size: 14, color: trendColor),
                const SizedBox(width: 3),
                Text(
                  _deltaText(strings),
                  key: comparisonKey,
                  style: TextStyle(
                    color: trendColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _caption(strings),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.entries});

  final List<CategoryTotal> entries;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      shadow: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          for (var index = 0; index < entries.length; index++) ...[
            if (index > 0) const SizedBox(height: 16),
            _BreakdownRow(entry: entries[index]),
          ],
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.entry});

  final CategoryTotal entry;

  @override
  Widget build(BuildContext context) {
    final category = entry.category;
    final color = Color(category.colorValue);
    final filled = (entry.share * 1000).round().clamp(1, 1000);
    final remaining = 1000 - filled;

    return Semantics(
      label:
          '${category.name}, ${formatRupiah(entry.amount)}, ${formatSharePercent(entry.share)}',
      child: Row(
        key: ValueKey('breakdown-row-${category.id}'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CategoryAvatar(
            iconKey: category.iconKey,
            colorValue: category.colorValue,
            archived: category.isArchived,
            size: 42,
            iconSize: 21,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatSharePercent(entry.share),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    height: 6,
                    child: Row(
                      children: [
                        Expanded(
                          flex: filled,
                          child: ColoredBox(color: color),
                        ),
                        if (remaining > 0)
                          Expanded(
                            flex: remaining,
                            child: const ColoredBox(
                              color: AppColors.chipBackground,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatRupiah(entry.amount),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
