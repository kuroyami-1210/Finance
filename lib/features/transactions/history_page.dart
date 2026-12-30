import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/categories/category_visuals.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/category_avatar.dart';
import '../../core/widgets/data_error_view.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/month_selector.dart';
import '../../core/widgets/transaction_tile.dart';
import '../../domain/finance_calculations.dart';
import '../../domain/models.dart';
import '../../domain/transaction_type.dart';
import '../../providers/app_providers.dart';
import 'transaction_detail_page.dart';
import 'transaction_form_page.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(financeDataProvider);
    return SafeArea(
      bottom: false,
      child: dataAsync.when(
        data: (data) => _HistoryContent(data: data),
        loading: () => const LoadingView(),
        error: (error, stackTrace) => const DataErrorView(),
      ),
    );
  }
}

class _HistoryContent extends ConsumerStatefulWidget {
  const _HistoryContent({required this.data});

  final FinanceData data;

  @override
  ConsumerState<_HistoryContent> createState() => _HistoryContentState();
}

class _HistoryContentState extends ConsumerState<_HistoryContent> {
  late final _search = TextEditingController(
    text: ref.read(historyFilterProvider).query,
  );
  final _scroll = ScrollController();

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    ref.listen(historyFilterProvider, (previous, next) {
      if (next.query != _search.text) _search.text = next.query;
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final filter = ref.watch(historyFilterProvider);
    final filtered = filterTransactions(
      data.transactions,
      month: filter.month,
      type: filter.type,
      categoryId: filter.categoryId,
    );
    final query = filter.query.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered.removeWhere((item) {
        final category = item.category;
        final name = categoryDisplayName(
          category.name,
          category.iconKey,
          strings,
        );
        return !item.transaction.note.toLowerCase().contains(query) &&
            !name.toLowerCase().contains(query) &&
            !category.name.toLowerCase().contains(query);
      });
    }
    final grouped = groupTransactionsByDay(filtered).entries.toList();
    final selectedCategory = data.categoryById(filter.categoryId);

    final summary = filter.isActive
        ? strings.historySummaryFiltered
              .replaceFirst('{shown}', '${filtered.length}')
              .replaceFirst('{total}', '${data.transactions.length}')
        : strings.historySummaryTotal.replaceFirst(
            '{total}',
            '${data.transactions.length}',
          );

    final filters = ref.read(historyFilterProvider.notifier);
    void resetFilters() {
      FocusScope.of(context).unfocus();
      filters.reset();
    }

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            strings.transactionHistory,
            style: theme.textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('history-search'),
          controller: _search,
          textInputAction: TextInputAction.search,
          onChanged: filters.setQuery,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          decoration: InputDecoration(
            hintText: strings.searchHistory,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: filter.query.isEmpty
                ? null
                : IconButton(
                    tooltip: strings.clearSearch,
                    onPressed: () => filters.setQuery(''),
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _FilterPill(
              key: const ValueKey('filter-month'),
              icon: Icons.calendar_month_rounded,
              label: filter.month == null
                  ? strings.allMonths
                  : formatMonthYear(filter.month!),
              active: filter.month != null,
              onTap: () => _pickMonth(context, ref, filter.month),
            ),
            _FilterPill(
              key: const ValueKey('filter-type'),
              icon: Icons.swap_vert_rounded,
              label: switch (filter.type) {
                null => strings.allTypes,
                TransactionType.income => strings.income,
                TransactionType.expense => strings.expense,
              },
              active: filter.type != null,
              onTap: () => _pickType(context, ref, filter.type),
            ),
            _FilterPill(
              key: const ValueKey('filter-category'),
              icon: Icons.category_outlined,
              label: selectedCategory == null
                  ? strings.allCategories
                  : categoryDisplayName(
                      selectedCategory.name,
                      selectedCategory.iconKey,
                      strings,
                    ),
              active: filter.categoryId != null,
              onTap: () =>
                  _pickCategory(context, ref, filter.type, filter.categoryId),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(child: Text(summary, style: theme.textTheme.bodySmall)),
              if (filter.isActive)
                TextButton.icon(
                  key: const ValueKey('filter-reset'),
                  onPressed: resetFilters,
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: Text(strings.reset),
                ),
            ],
          ),
        ),
      ],
    );

    return ListView.builder(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      itemCount: grouped.isEmpty ? 2 : grouped.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return header;
        if (data.transactions.isEmpty) {
          return EmptyState(
            icon: Icons.receipt_long_outlined,
            title: strings.noTransactions,
            message: strings.historyEmptyMessage,
            actionLabel: strings.addTransaction,
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const TransactionFormPage(),
              ),
            ),
          );
        }
        if (filtered.isEmpty) {
          return EmptyState(
            icon: Icons.search_off_rounded,
            title: strings.noMatchingTransactions,
            message: strings.changeOrResetFilters,
            actionLabel: strings.resetFilters,
            onAction: resetFilters,
          );
        }
        final entry = grouped[index - 1];
        return Column(
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatDateGroupTitle(entry.key),
                    style: theme.textTheme.titleSmall?.copyWith(fontSize: 14),
                  ),
                ),
                Text(
                  '${entry.value.length} ${strings.transactionCount}',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shadow: false,
              child: Column(
                children: [
                  for (var index = 0; index < entry.value.length; index++) ...[
                    TransactionTile(
                      item: entry.value[index],
                      onTap: () =>
                          _openTransaction(context, entry.value[index]),
                    ),
                    if (index != entry.value.length - 1)
                      const Divider(indent: 8, endIndent: 8),
                  ],
                ],
              ),
            ),
          ],
        );
      },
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

  Future<void> _pickMonth(
    BuildContext context,
    WidgetRef ref,
    DateTime? current,
  ) async {
    final strings = AppStrings.of(context);
    final now = DateTime.now();
    final result = await showMonthPicker(
      context,
      initialMonth: current ?? now,
      selectedMonth: current,
      lastMonth: monthStart(now),
      firstMonth: DateTime(1990, 1),
      allowClear: true,
      clearLabel: strings.allMonthsTitle,
    );
    if (result == null || !context.mounted) return;
    ref.read(historyFilterProvider.notifier).setMonth(result.month);
  }

  Future<void> _pickType(
    BuildContext context,
    WidgetRef ref,
    TransactionType? current,
  ) async {
    final strings = AppStrings.of(context);
    final choice = await _showOptionSheet<TransactionType>(
      context,
      title: strings.transactionKindTitle,
      selected: current,
      options: [
        _FilterOption(
          value: null,
          label: strings.allTypes,
          leading: _IconBadge(
            icon: Icons.apps_rounded,
            color: AppColors.primary,
            background: AppColors.primarySoft,
          ),
        ),
        _FilterOption(
          value: TransactionType.income,
          label: strings.income,
          leading: _IconBadge(
            icon: Icons.south_west_rounded,
            color: AppColors.income,
            background: AppColors.incomeSoft,
          ),
        ),
        _FilterOption(
          value: TransactionType.expense,
          label: strings.expense,
          leading: _IconBadge(
            icon: Icons.north_east_rounded,
            color: AppColors.expense,
            background: AppColors.expenseSoft,
          ),
        ),
      ],
    );
    if (choice == null || !context.mounted) return;
    ref.read(historyFilterProvider.notifier).setType(choice.value);
  }

  Future<void> _pickCategory(
    BuildContext context,
    WidgetRef ref,
    TransactionType? type,
    int? currentId,
  ) async {
    final categories = [
      for (final category in widget.data.categories)
        if (type == null || category.type == type) category,
    ];
    final strings = AppStrings.of(context);
    final choice = await _showOptionSheet<int>(
      context,
      title: strings.category,
      selected: currentId,
      options: [
        _FilterOption(
          value: null,
          label: strings.allCategories,
          leading: _IconBadge(
            icon: Icons.category_outlined,
            color: AppColors.primary,
            background: AppColors.primarySoft,
          ),
        ),
        for (final category in categories)
          _FilterOption(
            value: category.id,
            label: category.type == TransactionType.income
                ? '${category.name} (${strings.income})'
                : category.name,
            leading: CategoryAvatar(
              iconKey: category.iconKey,
              colorValue: category.colorValue,
              archived: category.isArchived,
              size: 36,
              iconSize: 18,
            ),
          ),
      ],
    );
    if (choice == null || !context.mounted) return;
    ref.read(historyFilterProvider.notifier).setCategory(choice.value);
  }
}

class _Choice<T> {
  const _Choice(this.value);

  final T? value;
}

class _FilterOption<T> {
  const _FilterOption({
    required this.value,
    required this.label,
    required this.leading,
  });

  final T? value;
  final String label;
  final Widget leading;
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Icon(icon, size: 18, color: color),
    );
  }
}

Future<_Choice<T>?> _showOptionSheet<T>(
  BuildContext context, {
  required String title,
  required T? selected,
  required List<_FilterOption<T>> options,
}) {
  return showModalBottomSheet<_Choice<T>>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final maxHeight = MediaQuery.of(sheetContext).size.height * 0.68;
      return SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              for (final option in options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Material(
                    color: option.value == selected
                        ? AppColors.primarySoft
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () =>
                          Navigator.of(sheetContext)
                              .pop(_Choice<T>(option.value)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            option.leading,
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                option.label,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: option.value == selected
                                      ? AppColors.primaryDark
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (option.value == selected)
                              Icon(
                                Icons.check_circle_rounded,
                                size: 20,
                                color: AppColors.primary,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = (active ? AppColors.primaryDark : AppColors.textSecondary);
    return Material(
      color: active ? AppColors.primarySoft : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(
          color: active
              ? AppColors.primary.withValues(alpha: 0.35)
              : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: (active
                        ? AppColors.primaryDark
                        : AppColors.textPrimary),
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
