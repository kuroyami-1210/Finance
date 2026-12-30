import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../domain/transaction_type.dart';
import '../../domain/wallet.dart';
import '../categories/category_visuals.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'category_avatar.dart';

/// Satu baris transaksi untuk Beranda dan Riwayat.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.item,
    this.onTap,
    this.showDate = false,
    this.hideAmount = false,
  });

  final TransactionWithCategory item;
  final VoidCallback? onTap;
  final bool showDate;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tx = item.transaction;
    final isIncome = tx.type == TransactionType.income;
    final strings = AppStrings.of(context);
    final categoryName = categoryDisplayName(
      item.category.name,
      item.category.iconKey,
      strings,
    );
    final note = tx.note.trim();
    final hasNote = note.isNotEmpty;
    final isTransfer = tx.kind != TransactionKind.regular;
    final title = isTransfer
        ? (tx.kind == TransactionKind.cashWithdrawal
              ? strings.transactionKindCashWithdrawal
              : strings.transactionKindTopUp)
        : hasNote
        ? note
        : categoryName;
    final subtitleParts = <String>[
      if (isTransfer)
        tx.kind == TransactionKind.cashWithdrawal
            ? strings.transferDirectionCashWithdrawal
            : strings.transferDirectionTopUp
      else ...[
        if (hasNote) categoryName,
        tx.wallet == Wallet.cash ? strings.walletCash : strings.walletBalance,
      ],
      if (isTransfer && !hideAmount && tx.adminFee > 0)
        '${strings.adminFee} ${formatRupiah(tx.adminFee)}',
    ];
    final accent = isTransfer
        ? AppColors.primaryDark
        : isIncome
        ? AppColors.income
        : AppColors.expense;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: showDate ? 14 : 6,
            vertical: 12,
          ),
          child: Row(
            children: [
              CategoryAvatar(
                iconKey: item.category.iconKey,
                colorValue: item.category.colorValue,
                archived: item.category.isArchived,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitleParts.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitleParts.join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        hideAmount
                            ? '••••••'
                            : '${isTransfer
                                  ? ''
                                  : isIncome
                                  ? '+'
                                  : '-'}${formatRupiah(tx.amount)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: showDate && !isIncome && !isTransfer
                              ? AppColors.textPrimary
                              : accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                    if (showDate) ...[
                      const SizedBox(height: 3),
                      Text(
                        formatShortDate(tx.date),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
