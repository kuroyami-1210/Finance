import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/categories/category_visuals.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/type_toggle.dart';
import '../../data/database.dart';
import '../../domain/finance_calculations.dart';
import '../../domain/models.dart';
import '../../domain/transaction_type.dart';
import '../../domain/wallet.dart';
import '../../providers/app_providers.dart';

class TransactionFormPage extends ConsumerStatefulWidget {
  const TransactionFormPage({
    super.key,
    this.initial,
    this.startType = TransactionType.expense,
    this.startKind = TransactionKind.regular,
  });

  final TransactionType startType;
  final TransactionKind startKind;

  final TransactionWithCategory? initial;

  @override
  ConsumerState<TransactionFormPage> createState() =>
      _TransactionFormPageState();
}

class _TransactionFormPageState extends ConsumerState<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountFocus = FocusNode();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late Wallet _wallet;
  late TransactionKind _kind;
  late final TextEditingController _adminFeeController;
  int? _categoryId;
  late DateTime _date;
  bool _saving = false;
  bool _locked = false;
  Timer? _lockTimer;

  bool get _isEditing => widget.initial != null;
  bool get _canModify =>
      !_isEditing ||
      (!_locked &&
          canModifyTransaction(widget.initial!.transaction, DateTime.now()));

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _type = initial?.transaction.type ?? widget.startType;
    _wallet = initial?.transaction.wallet ?? Wallet.balance;
    _kind = initial?.transaction.kind ?? widget.startKind;
    _adminFeeController = TextEditingController(
      text: initial == null || initial.transaction.adminFee == 0
          ? ''
          : formatThousands(initial.transaction.adminFee),
    );
    _categoryId = initial?.transaction.categoryId;
    final rawDate = initial?.transaction.date ?? DateTime.now();
    _date = DateTime(rawDate.year, rawDate.month, rawDate.day);
    _amountController = TextEditingController(
      text: initial == null ? '' : formatThousands(initial.transaction.amount),
    );
    _noteController = TextEditingController(
      text: initial?.transaction.note ?? '',
    );
    if (initial != null) {
      _lockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        final canModify = canModifyTransaction(
          initial.transaction,
          DateTime.now(),
        );
        if (!canModify && mounted && !_locked) setState(() => _locked = true);
      });
    }
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    _amountFocus.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _adminFeeController.dispose();
    super.dispose();
  }

  List<CategoryRecord> _availableCategories(List<CategoryRecord> all) {
    final initialCategoryId = widget.initial?.transaction.categoryId;
    return [
      for (final category in all)
        if (category.type == _type &&
            (!category.isArchived || category.id == initialCategoryId))
          category,
    ];
  }

  void _onTypeChanged(TransactionType value) {
    if (value == _type) return;
    setState(() {
      _type = value;
      _categoryId = null;
    });
  }

  // Pertahankan pilihan transaksi biasa saat pengguna mencoba opsi transfer.
  Wallet get _sourceWallet => switch (_kind) {
    TransactionKind.regular => _wallet,
    TransactionKind.cashWithdrawal => Wallet.balance,
    TransactionKind.topUp => Wallet.cash,
  };

  TransactionType get _effectiveType =>
      _kind == TransactionKind.regular ? _type : TransactionType.expense;

  String? _validateAmount(String? value) {
    final strings = AppStrings.of(context);
    final text = value?.trim() ?? '';
    if (text.isEmpty) return strings.amountRequired;
    final amount = parseRupiahInput(text);
    if (amount <= 0) return strings.amountMustBePositive;
    return null;
  }

  Future<void> _pickDate() async {
    final strings = AppStrings.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(1990, 1, 1),
      lastDate: today,
      locale: Localizations.localeOf(context),
      helpText: strings.chooseDate,
      cancelText: strings.cancel,
      confirmText: strings.choose,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = DateTime(picked.year, picked.month, picked.day));
  }

  void _openSettings() {
    Navigator.of(context).pop();
    ref.read(selectedTabProvider.notifier).select(3);
  }

  Future<void> _save() async {
    if (_saving) return;
    final strings = AppStrings.of(context);
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      _amountFocus.requestFocus();
      return;
    }
    FocusScope.of(context).unfocus();

    final allCategories =
        ref.read(categoriesProvider).value ?? const <CategoryRecord>[];
    final transferCategories = allCategories
        .where((category) => category.type == TransactionType.expense)
        .toList();
    final available = _kind == TransactionKind.regular
        ? _availableCategories(allCategories)
        : transferCategories;
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.noActiveCategoriesSettings)),
      );
      return;
    }

    var selected = _kind == TransactionKind.regular
        ? available.first
        : available.firstWhere(
            (category) => category.name.toLowerCase() == 'lainnya',
            orElse: () => available.first,
          );
    for (final category in available) {
      if (_kind == TransactionKind.regular && category.id == _categoryId) {
        selected = category;
        break;
      }
    }

    final amount = parseRupiahInput(_amountController.text);
    final adminFee = _kind == TransactionKind.regular
        ? 0
        : parseRupiahInput(_adminFeeController.text);
    final note = _noteController.text.trim();
    final repository = ref.read(financeRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final wasEditing = _isEditing;
    setState(() => _saving = true);

    try {
      if (wasEditing) {
        await repository.updateTransaction(
          id: widget.initial!.transaction.id,
          type: _effectiveType,
          amount: amount,
          categoryId: selected.id,
          date: _date,
          note: note,
          wallet: _sourceWallet,
          kind: _kind,
          adminFee: adminFee,
        );
      } else {
        await repository.addTransaction(
          type: _effectiveType,
          amount: amount,
          categoryId: selected.id,
          date: _date,
          note: note,
          wallet: _sourceWallet,
          kind: _kind,
          adminFee: adminFee,
        );
      }
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            wasEditing
                ? strings.transactionChangesSaved
                : strings.transactionSaved,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text(strings.transactionSaveFailed)),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final strings = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.deleteTransactionQuestion),
        content: Text(strings.deleteTransactionWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.expense,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final repository = ref.read(financeRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await repository.deleteTransaction(widget.initial!.transaction.id);
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(strings.transactionDeleted)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text(strings.transactionDeleteFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final categories =
        ref.watch(categoriesProvider).value ?? const <CategoryRecord>[];
    final available = _availableCategories(categories);
    int? effectiveCategoryId;
    for (final category in available) {
      if (category.id == _categoryId) {
        effectiveCategoryId = category.id;
        break;
      }
    }
    effectiveCategoryId ??= available.isEmpty ? null : available.first.id;

    final isExpense = _effectiveType == TransactionType.expense;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? strings.editTransaction : strings.addTransaction,
        ),
        actions: [
          if (_isEditing && _canModify)
            IconButton(
              key: const ValueKey('delete-transaction'),
              tooltip: strings.deleteTransaction,
              onPressed: _saving ? null : _confirmDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: AppColors.expense,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  key: const ValueKey('transaction-form-list'),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_isEditing && !_canModify) ...[
                        Container(
                          key: const ValueKey('transaction-locked-banner'),
                          padding: const EdgeInsets.all(14),
                          margin: const EdgeInsets.only(bottom: 18),
                          decoration: BoxDecoration(
                            color: AppColors.accentSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(strings.lockedMessage),
                        ),
                      ],
                      Text(
                        '${strings.amount} (Rp)',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const ValueKey('amount-field'),
                        controller: _amountController,
                        focusNode: _amountFocus,
                        autofocus: !_isEditing,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        keyboardType: TextInputType.number,
                        textInputAction: _kind == TransactionKind.regular
                            ? TextInputAction.done
                            : TextInputAction.next,
                        inputFormatters: const [RupiahInputFormatter()],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: AppColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          hintText: '0',
                          hintStyle: TextStyle(
                            fontSize: 34,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                        ),
                        validator: _validateAmount,
                      ),
                      if (!_isEditing)
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          children: [
                            for (final amount in [10000, 50000, 100000])
                              ActionChip(
                                key: ValueKey('preset-$amount'),
                                label: Text(formatThousands(amount)),
                                labelStyle: TextStyle(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w600,
                                ),
                                backgroundColor: AppColors.primarySoft,
                                side: BorderSide.none,
                                shape: const StadiumBorder(),
                                onPressed: () {
                                  final text = formatThousands(amount);
                                  _amountController.value = TextEditingValue(
                                    text: text,
                                    selection: TextSelection.collapsed(
                                      offset: text.length,
                                    ),
                                  );
                                  _amountFocus.unfocus();
                                },
                              ),
                          ],
                        ),
                      const SizedBox(height: 16),

                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in TransactionKind.values)
                            ChoiceChip(
                              key: ValueKey('transaction-kind-${option.name}'),
                              label: Text(switch (option) {
                                TransactionKind.regular =>
                                  strings.transactionKindRegular,
                                TransactionKind.cashWithdrawal =>
                                  strings.transactionKindCashWithdrawal,
                                TransactionKind.topUp =>
                                  strings.transactionKindTopUp,
                              }),
                              selected: _kind == option,
                              selectedColor: AppColors.primary,
                              shape: const StadiumBorder(),
                              backgroundColor: AppColors.surface,
                              side: BorderSide(
                                color: _kind == option
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                              labelStyle: TextStyle(
                                color: _kind == option
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontWeight: _kind == option
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                              showCheckmark: false,
                              onSelected: (_) => setState(() => _kind = option),
                            ),
                        ],
                      ),
                      if (_kind == TransactionKind.regular) ...[
                        const SizedBox(height: 14),
                        TypeToggle(value: _type, onChanged: _onTypeChanged),
                        const SizedBox(height: 14),
                        _FieldLabel(
                          _type == TransactionType.income
                              ? strings.incomeTo
                              : strings.expenseFrom,
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<Wallet>(
                          key: const ValueKey('transaction-wallet'),
                          segments: [
                            ButtonSegment(
                              value: Wallet.cash,
                              label: Text(strings.walletCash),
                              icon: Icon(Icons.payments_outlined),
                            ),
                            ButtonSegment(
                              value: Wallet.balance,
                              label: Text(strings.walletBalance),
                              icon: Icon(Icons.account_balance_wallet_outlined),
                            ),
                          ],
                          selected: {_wallet},
                          style: ButtonStyle(
                            backgroundColor: WidgetStateProperty.resolveWith((
                              states,
                            ) {
                              return states.contains(WidgetState.selected)
                                  ? AppColors.primarySoft
                                  : AppColors.surface;
                            }),
                            foregroundColor: WidgetStateProperty.resolveWith((
                              states,
                            ) {
                              return states.contains(WidgetState.selected)
                                  ? AppColors.primaryDark
                                  : AppColors.textSecondary;
                            }),
                            side: WidgetStateProperty.resolveWith((states) {
                              return BorderSide(
                                color: states.contains(WidgetState.selected)
                                    ? AppColors.primary
                                    : AppColors.border,
                              );
                            }),
                          ),
                          onSelectionChanged: (selected) =>
                              setState(() => _wallet = selected.first),
                        ),
                      ] else ...[
                        const SizedBox(height: 14),
                        Text(
                          _kind == TransactionKind.cashWithdrawal
                              ? strings.transferDirectionCashWithdrawal
                              : strings.transferDirectionTopUp,
                          key: const ValueKey('transfer-direction'),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(color: AppColors.primary),
                        ),
                      ],
                      const SizedBox(height: 22),
                      if (_kind != TransactionKind.regular) ...[
                        _FieldLabel(strings.adminFee),
                        const SizedBox(height: 8),
                        TextFormField(
                          key: const ValueKey('admin-fee-field'),
                          controller: _adminFeeController,
                          keyboardType: TextInputType.number,
                          inputFormatters: const [RupiahInputFormatter()],
                          decoration: const InputDecoration(
                            prefixText: 'Rp ',
                            hintText: '0',
                          ),
                        ),
                        const SizedBox(height: 22),
                      ] else ...[
                        _FieldLabel(strings.category),
                        const SizedBox(height: 8),
                        if (available.isEmpty)
                          _NoCategoryNotice(
                            typeLabel: isExpense
                                ? strings.categoryTypeExpense
                                : strings.categoryTypeIncome,
                            onOpenSettings: _openSettings,
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final category in available)
                                _CategoryChoice(
                                  key: ValueKey('category-${category.id}'),
                                  category: category,
                                  selected: category.id == effectiveCategoryId,
                                  onTap: () =>
                                      setState(() => _categoryId = category.id),
                                ),
                            ],
                          ),
                      ],
                      const SizedBox(height: 22),
                      _FieldLabel(strings.date),
                      const SizedBox(height: 8),
                      _DateField(date: _date, onTap: _pickDate),
                      const SizedBox(height: 22),
                      _FieldLabel(strings.noteOptional),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const ValueKey('note-field'),
                        controller: _noteController,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 1,
                        maxLines: 1,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) =>
                            FocusScope.of(context).unfocus(),
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(120),
                        ],
                        decoration: InputDecoration(
                          hintText: isExpense
                              ? strings.exampleLunch
                              : strings.exampleSalary,
                          prefixIcon: const Icon(
                            Icons.edit_note_rounded,
                            color: AppColors.textSecondary,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('save-transaction'),
                  onPressed: _saving || !_canModify ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline_rounded),
                  label: Text(
                    _saving
                        ? strings.saving
                        : _isEditing
                        ? strings.saveChanges
                        : strings.saveTransaction,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700),
    );
  }
}

class _CategoryChoice extends StatelessWidget {
  const _CategoryChoice({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final CategoryRecord category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                categoryIconFor(category.iconKey),
                size: 17,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  categoryDisplayName(
                    category.name,
                    category.iconKey,
                    AppStrings.of(context),
                  ),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (category.isArchived) ...[
                const SizedBox(width: 5),
                const Icon(
                  Icons.archive_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NoCategoryNotice extends StatelessWidget {
  const _NoCategoryNotice({
    required this.typeLabel,
    required this.onOpenSettings,
  });

  final String typeLabel;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1DFC2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 19,
                color: Color(0xFFB97716),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppStrings.of(context).noActiveCategoryForType
                      .replaceFirst('{type}', typeLabel),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onOpenSettings,
              child: Text(AppStrings.of(context).openSettings),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onTap});

  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('date-field'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(
                Icons.calendar_month_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  formatFullDate(date),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.expand_more_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
