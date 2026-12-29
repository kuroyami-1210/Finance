import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/categories/category_visuals.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/category_avatar.dart';
import '../../domain/models.dart';
import '../../domain/transaction_type.dart';
import '../../domain/wallet.dart';

class TransactionDetailPage extends StatelessWidget {
  const TransactionDetailPage({super.key, required this.item});

  final TransactionWithCategory item;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final tx = item.transaction;
    final income = tx.type == TransactionType.income;
    return Scaffold(
      appBar: AppBar(title: Text(strings.lockedTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(strings.lockedMessage),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CategoryAvatar(
                        iconKey: item.category.iconKey,
                        colorValue: item.category.colorValue,
                        size: 48,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          categoryDisplayName(
                            item.category.name,
                            item.category.iconKey,
                            strings,
                          ),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '${tx.kind == TransactionKind.regular
                        ? income
                              ? '+'
                              : '-'
                        : ''}${formatRupiah(tx.amount)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: income ? AppColors.income : AppColors.expense,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _DetailLine(
                    label: strings.date,
                    value: formatFullDate(tx.date),
                  ),
                  _DetailLine(
                    label: strings.wallet,
                    value: tx.kind == TransactionKind.regular
                        ? tx.wallet == Wallet.cash
                              ? strings.walletCash
                              : strings.walletBalance
                        : tx.kind == TransactionKind.cashWithdrawal
                        ? strings.transferDirectionCashWithdrawal
                        : strings.transferDirectionTopUp,
                  ),
                  if (tx.adminFee > 0)
                    _DetailLine(
                      label: strings.adminFee,
                      value: formatRupiah(tx.adminFee),
                    ),
                  _DetailLine(
                    label: strings.recordedAt,
                    value: DateFormat(
                      'd MMM yyyy, HH:mm',
                      Localizations.localeOf(context).languageCode,
                    ).format(tx.createdAt),
                  ),
                  if (tx.note.trim().isNotEmpty)
                    _DetailLine(label: strings.noteOptional, value: tx.note),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 3),
        Text(value, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}
