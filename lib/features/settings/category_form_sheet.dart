import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/categories/category_visuals.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/category_avatar.dart';
import '../../core/widgets/type_toggle.dart';
import '../../data/database.dart';
import '../../domain/transaction_type.dart';
import '../../providers/app_providers.dart';

/// Menampilkan formulir tambah/ubah kategori dalam bottom sheet.
/// Mengembalikan `true` jika kategori berhasil disimpan.
Future<bool?> showCategoryFormSheet(
  BuildContext context, {
  CategoryRecord? initial,
  required TransactionType initialType,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final media = MediaQuery.of(sheetContext);
      final bottomInset = media.viewInsets.bottom;
      final availableHeight = media.size.height - bottomInset;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: availableHeight * 0.94),
          child: CategoryFormSheet(initial: initial, initialType: initialType),
        ),
      );
    },
  );
}

class CategoryFormSheet extends ConsumerStatefulWidget {
  const CategoryFormSheet({super.key, this.initial, required this.initialType});

  final CategoryRecord? initial;
  final TransactionType initialType;

  @override
  ConsumerState<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late TransactionType _type;
  late String _iconKey;
  late int _colorValue;
  bool _saving = false;
  String? _errorMessage;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _type = initial?.type ?? widget.initialType;
    _iconKey = initial?.iconKey ?? _defaultIconFor(_type);
    _colorValue = initial?.colorValue ?? _defaultColorFor(_type);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  static String _defaultIconFor(TransactionType type) =>
      type == TransactionType.income ? 'salary' : 'food';

  static int _defaultColorFor(TransactionType type) =>
      type == TransactionType.income ? 0xFF10B981 : 0xFFF97316;

  void _onTypeChanged(TransactionType value) {
    if (value == _type || _isEditing) return;
    setState(() {
      final wasDefaultIcon = _iconKey == _defaultIconFor(_type);
      final wasDefaultColor = _colorValue == _defaultColorFor(_type);
      _type = value;
      if (wasDefaultIcon) _iconKey = _defaultIconFor(value);
      if (wasDefaultColor) _colorValue = _defaultColorFor(value);
      _errorMessage = null;
    });
  }

  String? _validateName(String? value) {
    final strings = AppStrings.of(context);
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return strings.isEnglish
          ? 'Category name is required.'
          : 'Nama kategori wajib diisi.';
    }
    if (name.length > 40) {
      return strings.isEnglish
          ? 'Category name must be 40 characters or fewer.'
          : 'Nama kategori maksimal 40 karakter.';
    }
    final categories =
        ref.read(categoriesProvider).value ?? const <CategoryRecord>[];
    final editingId = widget.initial?.id;
    final normalized = name.toLowerCase();
    for (final category in categories) {
      if (category.type == _type &&
          category.id != editingId &&
          category.name.trim().toLowerCase() == normalized) {
        return strings.isEnglish
            ? 'Category name already exists.'
            : 'Nama kategori sudah digunakan.';
      }
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final name = _nameController.text.trim();
    final repository = ref.read(financeRepositoryProvider);
    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    try {
      if (_isEditing) {
        await repository.updateCategory(
          id: widget.initial!.id,
          name: name,
          iconKey: _iconKey,
          colorValue: _colorValue,
        );
      } else {
        await repository.addCategory(
          name: name,
          type: _type,
          iconKey: _iconKey,
          colorValue: _colorValue,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        final strings = AppStrings.of(context);
        _errorMessage = strings.isEnglish
            ? 'Failed to save category. Please try again.'
            : 'Gagal menyimpan kategori. Silakan coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final previewName = _nameController.text.trim();

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing ? strings.editCategory : strings.addCategory,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isEditing
                            ? (strings.isEnglish
                                  ? 'Update category name, icon, or color.'
                                  : 'Perbarui nama, ikon, atau warna kategori.')
                            : (strings.isEnglish
                                  ? 'Create a category to record transactions.'
                                  : 'Buat kategori baru untuk mencatat transaksi.'),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: strings.close,
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              key: const ValueKey('category-form-scroll'),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.chipBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          CategoryAvatar(
                            iconKey: _iconKey,
                            colorValue: _colorValue,
                            size: 50,
                            iconSize: 25,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  previewName.isEmpty
                                      ? strings.categoryName
                                      : previewName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: previewName.isEmpty
                                        ? AppColors.textSecondary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _type == TransactionType.income
                                      ? strings.incomeType
                                      : strings.expenseType,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _SheetLabel(
                      strings.isEnglish ? 'Category type' : 'Jenis Kategori',
                    ),
                    const SizedBox(height: 8),
                    if (_isEditing)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.chipBackground,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _type == TransactionType.income
                                  ? Icons.south_west_rounded
                                  : Icons.north_east_rounded,
                              size: 18,
                              color: _type == TransactionType.income
                                  ? AppColors.income
                                  : AppColors.expense,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _type == TransactionType.income
                                        ? strings.incomeType
                                        : strings.expenseType,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    strings.isEnglish
                                        ? 'Category type cannot be changed'
                                        : 'Jenis kategori tidak dapat diubah',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      height: 1.3,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      TypeToggle(
                        keyPrefix: 'category-form-',
                        value: _type,
                        onChanged: _onTypeChanged,
                      ),
                    const SizedBox(height: 18),
                    _SheetLabel(strings.categoryName),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const ValueKey('category-name-field'),
                      controller: _nameController,
                      autofocus: !_isEditing,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [LengthLimitingTextInputFormatter(40)],
                      validator: _validateName,
                      onChanged: (_) {
                        setState(() {
                          if (_errorMessage != null) _errorMessage = null;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: strings.isEnglish
                            ? 'Example: Lunch'
                            : 'Contoh: Makan siang',
                      ),
                    ),
                    const SizedBox(height: 18),
                    _SheetLabel(strings.isEnglish ? 'Icon' : 'Ikon'),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      primary: false,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: categoryIconOptions.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 6,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 1,
                          ),
                      itemBuilder: (context, index) {
                        final option = categoryIconOptions[index];
                        return _IconChoice(
                          key: ValueKey('category-icon-${option.key}'),
                          option: option,
                          selected: option.key == _iconKey,
                          onTap: () {
                            setState(() {
                              _iconKey = option.key;
                              _errorMessage = null;
                            });
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    _SheetLabel(strings.isEnglish ? 'Color' : 'Warna'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (
                          var index = 0;
                          index < categoryColorPalette.length;
                          index++
                        )
                          _ColorChoice(
                            key: ValueKey('category-color-$index'),
                            color: categoryColorPalette[index],
                            selected:
                                _colorValue == categoryColorPalette[index],
                            onTap: () {
                              setState(() {
                                _colorValue = categoryColorPalette[index];
                                _errorMessage = null;
                              });
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_errorMessage != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.expenseSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 18,
                          color: AppColors.expense,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.expense,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('save-category'),
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            _isEditing
                                ? Icons.check_circle_outline_rounded
                                : Icons.add_rounded,
                          ),
                    label: Text(
                      _saving
                          ? (strings.isEnglish ? 'Saving...' : 'Menyimpan...')
                          : _isEditing
                          ? strings.saveChanges
                          : strings.addCategory,
                    ),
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

class _SheetLabel extends StatelessWidget {
  const _SheetLabel(this.text);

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

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final CategoryIconOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: option.label,
      child: Semantics(
        label: option.label,
        button: true,
        selected: selected,
        child: Material(
          color: selected ? AppColors.primarySoft : AppColors.chipBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: Icon(
                option.icon,
                size: 24,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    super.key,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final int color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppStrings.of(context).isEnglish ? 'Choose color' : 'Pilih warna',
      button: true,
      selected: selected,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.textPrimary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Color(color),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: selected
                ? const Icon(Icons.check_rounded, size: 19, color: Colors.white)
                : null,
          ),
        ),
      ),
    );
  }
}
