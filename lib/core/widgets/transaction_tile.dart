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
  });

  final TransactionWithCategory item;
  final VoidCallback? onTap;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tx = item.transaction;
    final isIncome = tx.type == TransactionType.income;
    final categoryName = categoryDisplayName(
      item.category.name,
      item.category.iconKey,
      AppStrings.of(context),
    );
    final note = tx.note.trim();
    final hasNote = note.isNotEmpty;
    final isTransfer = tx.kind != TransactionKind.regular;
    final title = isTransfer
        ? tx.kind.label
        : hasNote
        ? note
        : categoryName;
    final subtitleParts = <String>[
      if (isTransfer)
        tx.kind == TransactionKind.cashWithdrawal
            ? 'Saldo → Cash'
            : 'Cash → Saldo'
      else ...[
        if (hasNote) categoryName,
        tx.wallet.label,
      ],
      if (isTransfer && tx.adminFee > 0) 'Admin ${formatRupiah(tx.adminFee)}',
      if (showDate) formatShortDate(tx.date),
    ];
    final accent = isIncome ? AppColors.income : AppColors.expense;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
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
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitleParts.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitleParts.join(' · '),
                        maxLines: 1,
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
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${isTransfer
                        ? ''
                        : isIncome
                        ? '+'
                        : '-'}${formatRupiah(tx.amount)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
