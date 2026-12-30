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
import '../../domain/transaction_type.dart';
import '../../domain/wallet.dart';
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

class _HomeContent extends ConsumerStatefulWidget {
  const _HomeContent({required this.data});

  final FinanceData data;

  @override
  ConsumerState<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends ConsumerState<_HomeContent> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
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

    void record({
      TransactionType type = TransactionType.expense,
      TransactionKind kind = TransactionKind.regular,
    }) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TransactionFormPage(startType: type, startKind: kind),
        ),
      );
    }

    return ListView(
      key: const ValueKey('home-list'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: AppColors.primarySoft,
              foregroundColor: AppColors.primary,
              child: const Icon(Icons.account_balance_wallet_rounded),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.greeting(now.hour),
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(strings.appName, style: theme.textTheme.titleLarge),
                ],
              ),
            ),
            IconButton.filled(
              key: const ValueKey('home-toggle-amounts'),
              tooltip: _hidden ? strings.showAmounts : strings.hideAmounts,
              onPressed: () => setState(() => _hidden = !_hidden),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.textPrimary,
              ),
              icon: Icon(
                _hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 21,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _BalanceOverview(
          balances: balances,
          totals: totals,
          hidden: _hidden,
          onOpen: openRecap,
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Shortcut(
              key: const ValueKey('home-add-transaction'),
              icon: Icons.north_east_rounded,
              label: strings.isEnglish ? 'Expense' : 'Keluar',
              tooltip: strings.expense,
              onTap: () => record(),
            ),
            _Shortcut(
              key: const ValueKey('home-add-income'),
              icon: Icons.south_west_rounded,
              label: strings.isEnglish ? 'Income' : 'Masuk',
              tooltip: strings.income,
              onTap: () => record(type: TransactionType.income),
            ),
            _Shortcut(
              key: const ValueKey('home-top-up'),
              icon: Icons.add_rounded,
              label: strings.transactionKindTopUp,
              tooltip: strings.transferDirectionTopUp,
              onTap: () => record(kind: TransactionKind.topUp),
            ),
            _Shortcut(
              key: const ValueKey('home-withdraw'),
              icon: Icons.payments_outlined,
              label: strings.isEnglish ? 'Withdraw' : 'Tarik tunai',
              tooltip: strings.transferDirectionCashWithdrawal,
              onTap: () => record(kind: TransactionKind.cashWithdrawal),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                strings.recentTransactions,
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (recent.isNotEmpty)
              TextButton(
                key: const ValueKey('home-see-all'),
                onPressed: () {
                  ref.read(historyFilterProvider.notifier).reset();
                  ref.read(selectedTabProvider.notifier).select(1);
                },
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(strings.seeAll),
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
          for (final item in recent)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: TransactionTile(
                item: item,
                showDate: true,
                hideAmount: _hidden,
                onTap: () => _openTransaction(context, item),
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

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    super.key,
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Column(
            children: [
              Ink(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primarySoft,
                ),
                child: Icon(icon, color: AppColors.primary, size: 24),
              ),
              const SizedBox(height: 9),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceOverview extends StatelessWidget {
  const _BalanceOverview({
    required this.balances,
    required this.totals,
    required this.hidden,
    required this.onOpen,
  });

  final WalletBalances balances;
  final MonthTotals totals;
  final bool hidden;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final primary = AppColors.primary.computeLuminance() > 0.2
        ? Color.lerp(AppColors.primary, Colors.black, 0.4)!
        : AppColors.primary;
    final positive = totals.net >= 0;
    return AppCard(
      key: const ValueKey('home-recap-card'),
      onTap: onOpen,
      padding: EdgeInsets.zero,
      gradient: LinearGradient(
        colors: [primary, Color.lerp(primary, Colors.black, 0.12)!],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Stack(
        children: [
          const Positioned(top: 10, right: 16, child: _Bubble(102)),
          const Positioned(top: 118, right: 12, child: _Bubble(48)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.totalBalance,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Text(
                      strings.recap,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    hidden
                        ? '••••••'
                        : formatRupiah(balances.cash + balances.balance),
                    key: const ValueKey('home-total-balance'),
                    style: const TextStyle(
                      fontSize: 34,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: hidden || totals.net == 0
                        ? Colors.white24
                        : positive
                        ? AppColors.incomeSoft
                        : AppColors.expenseSoft,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    '${strings.thisMonth}  ${hidden ? '••••••' : formatSignedRupiah(totals.net)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: hidden || totals.net == 0
                          ? Colors.white
                          : positive
                          ? const Color(0xFF03634F)
                          : const Color(0xFFA32B38),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _AmountPair(
                  first: _Amount(
                    label: strings.walletCash,
                    amount: balances.cash,
                    hidden: hidden,
                    amountKey: const ValueKey('home-cash-balance'),
                  ),
                  second: _Amount(
                    label: strings.walletBalance,
                    amount: balances.balance,
                    hidden: hidden,
                    amountKey: const ValueKey('home-saldo-balance'),
                  ),
                ),
                const Divider(height: 20, color: Colors.white24),
                _AmountPair(
                  first: _Amount(
                    label: strings.income,
                    icon: Icons.south_west_rounded,
                    amount: totals.income,
                    hidden: hidden,
                  ),
                  second: _Amount(
                    label: strings.expense,
                    icon: Icons.north_east_rounded,
                    amount: totals.expense,
                    hidden: hidden,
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

class _Bubble extends StatelessWidget {
  const _Bubble(this.diameter);
  final double diameter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.09),
      ),
    );
  }
}

class _AmountPair extends StatelessWidget {
  const _AmountPair({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <
            MediaQuery.textScalerOf(context).scale(13) * 18) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [first, const SizedBox(height: 12), second],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 12),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({
    required this.label,
    this.icon,
    required this.amount,
    required this.hidden,
    this.amountKey,
  });

  final String label;
  final IconData? icon;
  final int amount;
  final bool hidden;
  final Key? amountKey;

  @override
  Widget build(BuildContext context) {
    if (icon == null) {
      return Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              hidden ? '••••••' : formatRupiah(amount),
              key: amountKey,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 15, color: Colors.white),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            hidden ? '••••••' : formatRupiah(amount),
            key: amountKey,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
