import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/data_error_view.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/transaction_tile.dart';
import '../../domain/finance_calculations.dart';
import '../../domain/models.dart';
import '../../providers/app_providers.dart';
import '../transactions/transaction_detail_page.dart';
import '../transactions/transaction_form_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(financeDataProvider);
    return SafeArea(
      bottom: false,
      child: dataAsync.when(
        data: (data) => _HomeContent(data: data),
        loading: () => const LoadingView(),
        error: (error, stackTrace) => const DataErrorView(),
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final now = DateTime.now();
    final currentMonth = monthStart(now);
    final balances = calculateWalletBalances(data.transactions);
    final totals = totalsForMonth(data.transactions, currentMonth);
    final recent = data.transactions.take(5).toList();

    void openRecap() {
      ref.read(selectedMonthProvider.notifier).select(currentMonth);
      ref.read(recapTabProvider.notifier).select(0);
      ref.read(selectedTabProvider.notifier).select(2);
    }

    return ListView(
      key: const ValueKey('home-list'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MyDuit', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(formatFullDate(now), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.savings_rounded,
                color: AppColors.primary,
                size: 24,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _WalletBalancesCard(
          cash: balances.cash,
          balance: balances.balance,
          strings: strings,
        ),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _MonthStatCard(
                  label: strings.income,
                  amount: totals.income,
                  color: AppColors.income,
                  background: AppColors.incomeSoft,
                  icon: Icons.south_west_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MonthStatCard(
                  label: strings.expense,
                  amount: totals.expense,
                  color: AppColors.expense,
                  background: AppColors.expenseSoft,
                  icon: Icons.north_east_rounded,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                strings.recentTransactions,
                style: theme.textTheme.titleMedium,
              ),
            ),
            TextButton(
              key: const ValueKey('home-see-all'),
              onPressed: () => ref.read(selectedTabProvider.notifier).select(1),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(strings.seeAll),
                  SizedBox(width: 2),
                  Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (recent.isEmpty)
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            shadow: false,
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: strings.noTransactions,
              message: strings.transactionPrompt,
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 24),
            ),
          )
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            shadow: false,
            child: Column(
              children: [
                for (var index = 0; index < recent.length; index++) ...[
                  TransactionTile(
                    item: recent[index],
                    showDate: true,
                    onTap: () => _openTransaction(context, recent[index]),
                  ),
                  if (index != recent.length - 1)
                    const Divider(indent: 8, endIndent: 8),
                ],
              ],
            ),
          ),
        const SizedBox(height: 24),
        AppCard(
          key: const ValueKey('home-recap-card'),
          onTap: openRecap,
          padding: const EdgeInsets.all(18),
          shadow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.insights_rounded,
                      color: Color(0xFFB97716),
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.thisMonthRecap,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 15.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formatMonthYear(currentMonth),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _MiniRecapStat(
                      label: strings.income,
                      amount: totals.income,
                      color: AppColors.income,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniRecapStat(
                      label: strings.expense,
                      amount: totals.expense,
                      color: AppColors.expense,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniRecapStat(
                      label: strings.difference,
                      amount: totals.net,
                      color: totals.net >= 0
                          ? AppColors.primaryDark
                          : AppColors.expense,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openTransaction(BuildContext context, TransactionWithCategory item) {
    final canModify = canModifyTransaction(item.transaction, DateTime.now());
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => canModify
            ? TransactionFormPage(initial: item)
            : TransactionDetailPage(item: item),
      ),
    );
  }
}

class _WalletBalancesCard extends StatelessWidget {
  const _WalletBalancesCard({
    required this.cash,
    required this.balance,
    required this.strings,
  });

  final int cash;
  final int balance;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final primaryDark = HSLColor.fromColor(AppColors.primary)
        .withLightness(0.28)
        .toColor();
    return AppCard(
      padding: const EdgeInsets.all(22),
      bordered: false,
      gradient: LinearGradient(
        colors: [primaryDark, AppColors.primary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 176),
        child: Row(
          children: [
            Expanded(
              child: _BalanceSection(
                label: strings.walletCash,
                amount: cash,
                keyName: 'home-cash-balance',
                icon: Icons.payments_rounded,
                strings: strings,
              ),
            ),
            Container(
              width: 1,
              height: 104,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              color: Colors.white.withValues(alpha: 0.35),
            ),
            Expanded(
              child: _BalanceSection(
                label: strings.walletBalance,
                amount: balance,
                keyName: 'home-saldo-balance',
                icon: Icons.account_balance_wallet_rounded,
                strings: strings,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceSection extends StatelessWidget {
  const _BalanceSection({
    required this.label,
    required this.amount,
    required this.keyName,
    required this.icon,
    required this.strings,
  });

  final String label;
  final int amount;
  final String keyName;
  final IconData icon;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 27, color: Colors.white),
        const SizedBox(height: 12),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(amount),
              key: ValueKey(keyName),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthStatCard extends StatelessWidget {
  const _MonthStatCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.background,
    required this.icon,
  });

  final String label;
  final int amount;
  final Color color;
  final Color background;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(16),
      color: background,
      bordered: false,
      shadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.75),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary.withValues(alpha: 0.78),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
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
              style: TextStyle(
                color: color,
                fontSize: 17.5,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            AppStrings.of(context).thisMonth,
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _MiniRecapStat extends StatelessWidget {
  const _MiniRecapStat({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatRupiah(amount),
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
