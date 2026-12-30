import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/categories/category_visuals.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/defaults.dart';
import 'theme_color_dialog.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/category_avatar.dart';
import '../../core/widgets/data_error_view.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/type_toggle.dart';
import '../../data/database.dart';
import '../../domain/models.dart';
import '../../domain/transaction_type.dart';
import '../../providers/app_providers.dart';
import 'category_form_sheet.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(financeDataProvider);
    return SafeArea(
      bottom: false,
      child: dataAsync.when(
        data: (data) => _SettingsContent(data: data),
        loading: () => const LoadingView(),
        error: (error, stackTrace) => const DataErrorView(),
      ),
    );
  }
}

class _SettingsContent extends ConsumerStatefulWidget {
  const _SettingsContent({required this.data});

  final FinanceData data;

  @override
  ConsumerState<_SettingsContent> createState() => _SettingsContentState();
}

class _SettingsContentState extends ConsumerState<_SettingsContent> {
  TransactionType _categoryType = TransactionType.expense;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setPreferences({String? languageCode, int? themeSeed}) async {
    try {
      await ref
          .read(financeRepositoryProvider)
          .updatePreferences(languageCode: languageCode, themeSeed: themeSeed);
    } catch (_) {
      if (mounted) {
        final strings = AppStrings.of(context);
        _showMessage(
          strings.isEnglish
              ? 'Failed to save preferences.'
              : 'Gagal menyimpan preferensi.',
        );
      }
    }
  }

  Future<void> _chooseCustomTheme(int currentSeed) async {
    final seed = await showDialog<int>(
      context: context,
      builder: (_) => ThemeColorDialog(initialSeed: currentSeed),
    );
    if (seed != null) await _setPreferences(themeSeed: seed);
  }

  Future<void> _openCategoryForm({CategoryRecord? category}) async {
    final saved = await showCategoryFormSheet(
      context,
      initial: category,
      initialType: _categoryType,
    );
    if (saved != true || !mounted) return;
    _showMessage(
      category == null
          ? (AppStrings.of(context).isEnglish
                ? 'Category added.'
                : 'Kategori berhasil ditambahkan.')
          : AppStrings.of(context).saveChanges,
    );
  }

  Future<void> _archiveCategory(CategoryRecord category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppStrings.of(context).isEnglish
              ? 'Archive category?'
              : 'Arsipkan kategori?',
        ),
        content: Text(
          AppStrings.of(context).isEnglish
              ? '"${category.name}" will be hidden when recording new transactions. Existing transactions and reports stay safe, and you can restore it anytime.'
              : 'Kategori "${category.name}" tidak akan muncul saat mencatat transaksi baru. Transaksi lama dan rekap tetap aman, dan kamu bisa memulihkannya kapan saja.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppStrings.of(context).cancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-archive-category'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppStrings.of(context).archiveCategory),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await ref
          .read(financeRepositoryProvider)
          .setCategoryArchived(category.id, true);
      if (!mounted) return;
      _showMessage(
        AppStrings.of(context).isEnglish
            ? '"${category.name}" archived.'
            : 'Kategori "${category.name}" diarsipkan.',
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage(
        AppStrings.of(context).isEnglish
            ? 'Failed to archive category. Please try again.'
            : 'Gagal mengarsipkan kategori. Silakan coba lagi.',
      );
    }
  }

  Future<void> _restoreCategory(CategoryRecord category) async {
    try {
      await ref
          .read(financeRepositoryProvider)
          .setCategoryArchived(category.id, false);
      if (!mounted) return;
      _showMessage(
        AppStrings.of(context).isEnglish
            ? '"${category.name}" restored.'
            : 'Kategori "${category.name}" dipulihkan.',
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage(
        AppStrings.of(context).isEnglish
            ? 'Failed to restore category. Please try again.'
            : 'Gagal memulihkan kategori. Silakan coba lagi.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final data = widget.data;
    final categories =
        [
          for (final category in data.categories)
            if (category.type == _categoryType) category,
        ]..sort((a, b) {
          if (a.isArchived != b.isArchived) return a.isArchived ? 1 : -1;
          final byOrder = a.sortOrder.compareTo(b.sortOrder);
          if (byOrder != 0) return byOrder;
          return a.id.compareTo(b.id);
        });
    final activeCount = categories
        .where((category) => !category.isArchived)
        .length;
    final archivedCount = categories.length - activeCount;

    return ListView(
      key: const ValueKey('settings-list'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
      children: [
        Center(
          child: Text(strings.settings, style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: 24),
        Center(
          child: CircleAvatar(
            radius: 38,
            backgroundColor: AppColors.primarySoft,
            child: Icon(
              Icons.account_balance_wallet_rounded,
              size: 36,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(child: Text(strings.appName, style: theme.textTheme.titleLarge)),
        const SizedBox(height: 22),
        AppCard(
          shadow: false,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.language, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: const ValueKey('settings-language'),
                isExpanded: true,
                initialValue: data.preferences.languageCode,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.language_rounded),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'id',
                    child: Text(strings.indonesian),
                  ),
                  DropdownMenuItem(value: 'en', child: Text(strings.english)),
                ],
                onChanged: (value) {
                  if (value != null) _setPreferences(languageCode: value);
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.primarySoft,
                    child: Icon(
                      Icons.palette_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(strings.themeColor, style: theme.textTheme.titleSmall),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final option in _themeOptions)
                    Tooltip(
                      message: option.label(strings),
                      child: InkWell(
                        key: ValueKey('theme-${option.key}'),
                        customBorder: const CircleBorder(),
                        onTap: () => _setPreferences(themeSeed: option.seed),
                        child: Container(
                          width: 42,
                          height: 42,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: data.preferences.themeSeed == option.seed
                                  ? theme.colorScheme.onSurface
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(option.seed),
                              shape: BoxShape.circle,
                            ),
                            child: data.preferences.themeSeed == option.seed
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  OutlinedButton.icon(
                    key: const ValueKey('theme-custom'),
                    onPressed: () =>
                        _chooseCustomTheme(data.preferences.themeSeed),
                    icon: const Icon(Icons.colorize_rounded, size: 18),
                    label: Text(strings.custom),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.categories, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    strings.manageCategories,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              key: const ValueKey('add-category'),
              onPressed: () => _openCategoryForm(),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 42),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(strings.add),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TypeToggle(
          keyPrefix: 'settings-',
          value: _categoryType,
          onChanged: (value) {
            if (value == _categoryType) return;
            setState(() => _categoryType = value);
          },
        ),
        const SizedBox(height: 8),
        Text(
          strings.isEnglish
              ? '$activeCount active${archivedCount > 0 ? ' · $archivedCount archived' : ''}'
              : '$activeCount aktif${archivedCount > 0 ? ' · $archivedCount diarsipkan' : ''}',
          key: const ValueKey('category-count-summary'),
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 8),
        if (categories.isEmpty)
          AppCard(
            shadow: false,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: EmptyState(
              icon: Icons.category_outlined,
              title: strings.isEnglish
                  ? 'No categories yet'
                  : 'Belum ada kategori',
              message: strings.isEnglish
                  ? 'Add a category to start recording transactions.'
                  : 'Tambahkan kategori agar kamu bisa mulai mencatat transaksi.',
              actionLabel: strings.addCategory,
              actionIcon: Icons.add_rounded,
              onAction: () => _openCategoryForm(),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
            ),
          )
        else
          AppCard(
            shadow: false,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Column(
              children: [
                for (var index = 0; index < categories.length; index++) ...[
                  _CategoryRow(
                    category: categories[index],
                    onEdit: () =>
                        _openCategoryForm(category: categories[index]),
                    onArchive: () => _archiveCategory(categories[index]),
                    onRestore: () => _restoreCategory(categories[index]),
                  ),
                  if (index != categories.length - 1)
                    const Divider(indent: 56, endIndent: 8),
                ],
              ],
            ),
          ),
        const SizedBox(height: 24),
        AppCard(
          shadow: false,
          bordered: false,
          color: AppColors.primarySoft,
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: AppColors.primaryDark,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  strings.isEnglish
                      ? 'Your financial data is stored locally on this device and remains available offline.'
                      : 'Semua data keuanganmu tersimpan secara lokal di perangkat ini dan tetap bisa diakses tanpa internet.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.onEdit,
    required this.onArchive,
    required this.onRestore,
  });

  final CategoryRecord category;
  final VoidCallback onEdit;
  final VoidCallback onArchive;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final archived = category.isArchived;
    final titleColor = archived
        ? AppColors.textSecondary
        : AppColors.textPrimary;

    return Row(
      children: [
        Expanded(
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey('category-tile-${category.id}'),
              onTap: onEdit,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    CategoryAvatar(
                      iconKey: category.iconKey,
                      colorValue: category.colorValue,
                      archived: archived,
                      size: 40,
                      iconSize: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  categoryDisplayName(
                                    category.name,
                                    category.iconKey,
                                    AppStrings.of(context),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: titleColor,
                                  ),
                                ),
                              ),
                              if (archived) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentSoft,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    strings.archivedLabel,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF9A6212),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            archived
                                ? strings.thisCategoryArchived
                                : strings.activeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          key: ValueKey('category-edit-${category.id}'),
          tooltip: strings.editCategory,
          onPressed: onEdit,
          icon: const Icon(Icons.edit_rounded, size: 19),
          color: AppColors.textSecondary,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        ),
        IconButton(
          key: ValueKey(
            archived
                ? 'category-restore-${category.id}'
                : 'category-archive-${category.id}',
          ),
          tooltip: archived ? strings.restoreCategory : strings.archiveCategory,
          onPressed: archived ? onRestore : onArchive,
          icon: Icon(
            archived ? Icons.unarchive_outlined : Icons.archive_outlined,
            size: 19,
          ),
          color: archived ? AppColors.primary : AppColors.textSecondary,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        ),
        const SizedBox(width: 2),
      ],
    );
  }
}

class _ThemeOption {
  const _ThemeOption(this.key, this.seed, this.label);
  final String key;
  final int seed;
  final String Function(AppStrings) label;
}

const _themeOptions = <_ThemeOption>[
  _ThemeOption('violet', defaultThemeSeed, _violetLabel),
  _ThemeOption('green', 0xFF0E6F5C, _greenLabel),
  _ThemeOption('teal', 0xFF00897B, _tealLabel),
  _ThemeOption('blue', 0xFF1976D2, _blueLabel),
  _ThemeOption('indigo', 0xFF3F51B5, _indigoLabel),
  _ThemeOption('purple', 0xFF7E57C2, _purpleLabel),
  _ThemeOption('pink', 0xFFD81B60, _pinkLabel),
  _ThemeOption('red', 0xFFD84343, _redLabel),
  _ThemeOption('orange', 0xFFEF6C00, _orangeLabel),
];

String _violetLabel(AppStrings strings) => 'Violet';
String _greenLabel(AppStrings strings) => strings.green;
String _tealLabel(AppStrings strings) => strings.teal;
String _blueLabel(AppStrings strings) => strings.blue;
String _indigoLabel(AppStrings strings) => strings.indigo;
String _purpleLabel(AppStrings strings) => strings.purple;
String _pinkLabel(AppStrings strings) => strings.pink;
String _redLabel(AppStrings strings) => strings.red;
String _orangeLabel(AppStrings strings) => strings.orange;
