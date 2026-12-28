import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/data_error_view.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/transaction_tile.dart';
import '../../domain/finance_calculations.dart';
import '../../domain/models.dart';
import '../../providers/app_providers.dart';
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
    final now = DateTime.now();
    final currentMonth = monthStart(now);
    final balance = calculateBalance(
      data.settings.initialBalance,
      data.transactions,
    );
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
                  Text(
                    'Keuangan Saya',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatFullDate(now),
                    style: theme.textTheme.bodySmall,
                  ),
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
              child: const Icon(
                Icons.savings_rounded,
                color: AppColors.primary,
                size: 24,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _BalanceCard(
          balance: balance,
          initialBalance: data.settings.initialBalance,
        ),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _MonthStatCard(
                  label: 'Pemasukan',
                  amount: totals.income,
                  color: AppColors.income,
                  background: AppColors.incomeSoft,
                  icon: Icons.south_west_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MonthStatCard(
                  label: 'Pengeluaran',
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
              child: Text('Transaksi Terbaru', style: theme.textTheme.titleMedium),
            ),
            TextButton(
              key: const ValueKey('home-see-all'),
              onPressed: () => ref.read(selectedTabProvider.notifier).select(1),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Lihat semua'),
                  SizedBox(width: 2),
                  Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (recent.isEmpty)
          const AppCard(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            shadow: false,
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada transaksi',
              message:
                  'Tekan tombol Catat untuk menambahkan pemasukan atau pengeluaran pertamamu.',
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
                    decoration: const BoxDecoration(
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
                          'Rekap Bulan Ini',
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
                      label: 'Pemasukan',
                      amount: totals.income,
                      color: AppColors.income,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniRecapStat(
                      label: 'Pengeluaran',
                      amount: totals.expense,
                      color: AppColors.expense,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniRecapStat(
                      label: 'Selisih',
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
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormPage(initial: item),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance, required this.initialBalance});

  final int balance;
  final int initialBalance;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      bordered: false,
      gradient: const LinearGradient(
        colors: [Color(0xFF0A594A), Color(0xFF12876E)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              top: -55,
              right: -35,
              child: _DecorativeCircle(size: 170, opacity: 0.07),
            ),
            Positioned(
              bottom: -70,
              left: -25,
              child: _DecorativeCircle(size: 160, opacity: 0.05),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          size: 19,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Saldo Utama',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatRupiah(balance),
                        key: const ValueKey('home-balance'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.0,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Saldo awal ${formatRupiah(initialBalance)} + seluruh pemasukan - pengeluaran',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.74),
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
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
            'bulan ini',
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
