import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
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

  Future<void> _editInitialBalance(int current) async {
    final value = await showDialog<int>(
      context: context,
      builder: (_) => _InitialBalanceDialog(current: current),
    );
    if (value == null || !mounted) return;

    try {
      await ref.read(financeRepositoryProvider).setInitialBalance(value);
      if (!mounted) return;
      _showMessage('Saldo awal diperbarui.');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal memperbarui saldo awal. Silakan coba lagi.');
    }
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
          ? 'Kategori berhasil ditambahkan.'
          : 'Perubahan kategori disimpan.',
    );
  }

  Future<void> _archiveCategory(CategoryRecord category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Arsipkan kategori?'),
        content: Text(
          'Kategori "${category.name}" tidak akan muncul saat mencatat transaksi baru. '
          'Transaksi lama dan rekap tetap aman, dan kamu bisa memulihkannya kapan saja.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const ValueKey('confirm-archive-category'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Arsipkan'),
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
      _showMessage('Kategori "${category.name}" diarsipkan.');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal mengarsipkan kategori. Silakan coba lagi.');
    }
  }

  Future<void> _restoreCategory(CategoryRecord category) async {
    try {
      await ref
          .read(financeRepositoryProvider)
          .setCategoryArchived(category.id, false);
      if (!mounted) return;
      _showMessage('Kategori "${category.name}" dipulihkan.');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal memulihkan kategori. Silakan coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = widget.data;
    final categories = [
      for (final category in data.categories)
        if (category.type == _categoryType) category,
    ]..sort((a, b) {
        if (a.isArchived != b.isArchived) return a.isArchived ? 1 : -1;
        final byOrder = a.sortOrder.compareTo(b.sortOrder);
        if (byOrder != 0) return byOrder;
        return a.id.compareTo(b.id);
      });
    final activeCount = categories.where((category) => !category.isArchived).length;
    final archivedCount = categories.length - activeCount;

    return ListView(
      key: const ValueKey('settings-list'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
      children: [
        Text('Pengaturan', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          'Atur saldo awal dan kelola kategori transaksimu.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 20),
        _InitialBalanceCard(
          initialBalance: data.settings.initialBalance,
          onEdit: () => _editInitialBalance(data.settings.initialBalance),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kategori', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Kelola kategori pemasukan dan pengeluaran.',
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
                textStyle: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Tambah'),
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
          '$activeCount aktif'
          '${archivedCount > 0 ? ' · $archivedCount diarsipkan' : ''}',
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
              title: 'Belum ada kategori',
              message:
                  'Tambahkan kategori agar kamu bisa mulai mencatat transaksi.',
              actionLabel: 'Tambah Kategori',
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
                    onEdit: () => _openCategoryForm(category: categories[index]),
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
          child: const Row(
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
                  'Semua data keuanganmu tersimpan secara lokal di perangkat ini dan tetap bisa diakses tanpa internet.',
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

class _InitialBalanceCard extends StatelessWidget {
  const _InitialBalanceCard({
    required this.initialBalance,
    required this.onEdit,
  });

  final int initialBalance;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      shadow: false,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 21,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Saldo Awal',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatRupiah(initialBalance),
                        key: const ValueKey('settings-initial-balance'),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                key: const ValueKey('edit-initial-balance'),
                onPressed: onEdit,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: const Icon(Icons.edit_rounded, size: 16),
                label: const Text('Ubah'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 17,
                  color: AppColors.textSecondary,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Saldo utama dihitung dari saldo awal + seluruh pemasukan - pengeluaran. '
                    'Saldo utama tidak dapat diubah langsung.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AppColors.textSecondary,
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
    final archived = category.isArchived;
    final titleColor = archived ? AppColors.textSecondary : AppColors.textPrimary;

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
                                  category.name,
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
                                  child: const Text(
                                    'Diarsipkan',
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
                                ? 'Tidak tampil di pilihan transaksi baru'
                                : 'Aktif',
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
          tooltip: 'Ubah kategori',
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
          tooltip: archived ? 'Pulihkan kategori' : 'Arsipkan kategori',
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

class _InitialBalanceDialog extends StatefulWidget {
  const _InitialBalanceDialog({required this.current});

  final int current;

  @override
  State<_InitialBalanceDialog> createState() => _InitialBalanceDialogState();
}

class _InitialBalanceDialogState extends State<_InitialBalanceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.current == 0 ? '' : formatThousands(widget.current),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Saldo awal wajib diisi.';
    return null;
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    Navigator.of(context).pop(parseRupiahInput(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Saldo Awal'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Masukkan saldo awal sebelum transaksi pertama dicatat.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const ValueKey('initial-balance-field'),
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: const [RupiahInputFormatter()],
              validator: _validate,
              onFieldSubmitted: (_) => _submit(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
              decoration: const InputDecoration(
                prefixText: 'Rp ',
                hintText: '0',
                prefixStyle: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const ValueKey('save-initial-balance'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 18),
          ),
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
