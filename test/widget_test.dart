import 'package:finance_application/app.dart';
import 'package:finance_application/core/utils/formatters.dart';
import 'package:finance_application/data/database.dart';
import 'package:finance_application/domain/finance_calculations.dart';
import 'package:finance_application/domain/transaction_type.dart';
import 'package:finance_application/domain/wallet.dart';
import 'package:finance_application/providers/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_finance_repository.dart';

CategoryRecord _categoryBy(
  List<CategoryRecord> categories,
  String name,
  TransactionType type,
) {
  return categories.firstWhere(
    (category) => category.name == name && category.type == type,
  );
}

Future<void> _pumpApp(
  WidgetTester tester,
  FakeFinanceRepository repository,
) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(repository.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [financeRepositoryProvider.overrideWithValue(repository)],
      child: const FinanceApp(),
    ),
  );
  await tester.pumpAndSettle();
}

String _textOf(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(ValueKey(key))).data!;
}

Future<void> _scrollTo(
  WidgetTester tester,
  Finder target, {
  required String listKey,
  double delta = 220,
}) async {
  final scrollable = find.descendant(
    of: find.byKey(ValueKey(listKey)),
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(target, delta, scrollable: scrollable);
  await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> _clearSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menambah transaksi dari beranda dan menghitung saldo utama', (
    tester,
  ) async {
    final repository = FakeFinanceRepository();
    await _pumpApp(tester, repository);

    expect(_textOf(tester, 'home-cash-balance'), 'Rp 0');
    expect(_textOf(tester, 'home-saldo-balance'), 'Rp 0');
    expect(find.text('Belum ada transaksi'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-add-transaction')));
    await tester.pumpAndSettle();
    expect(find.text('Catat Transaksi'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('save-transaction')));
    await tester.pumpAndSettle();
    expect(find.text('Nominal wajib diisi.'), findsOneWidget);
    expect(repository.transactions, isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('amount-field')),
      '250000',
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('note-field')),
      220,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('transaction-form-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.enterText(
      find.byKey(const ValueKey('note-field')),
      'Makan siang',
    );
    await tester.pump();
    expect(find.text('250.000'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('save-transaction')));
    await tester.pumpAndSettle();

    expect(find.text('Catat Transaksi'), findsNothing);
    expect(_textOf(tester, 'home-cash-balance'), 'Rp 0');
    expect(_textOf(tester, 'home-saldo-balance'), '-Rp 250.000');
    expect(find.text('Makan siang'), findsOneWidget);
    expect(find.text('-Rp 250.000'), findsWidgets);

    final saved = repository.transactions;
    expect(saved, hasLength(1));
    expect(saved.single.transaction.amount, 250000);
    expect(saved.single.transaction.note, 'Makan siang');
    expect(saved.single.transaction.type, TransactionType.expense);
    expect(saved.single.category.name, 'Makan');
    expect(saved.single.transaction.dayKey, dayKeyFor(DateTime.now()));
  });

  testWidgets(
    'tarik tunai memindahkan saldo ke cash dan mencatat biaya admin',
    (tester) async {
      final repository = FakeFinanceRepository();
      await _pumpApp(tester, repository);
      await tester.tap(find.byKey(const ValueKey('home-add-transaction')));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('transaction-kind-cashWithdrawal')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Saldo → Cash'), findsOneWidget);
      expect(find.byKey(const ValueKey('transaction-wallet')), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('amount-field')),
        '100000',
      );
      await tester.enterText(
        find.byKey(const ValueKey('admin-fee-field')),
        '2500',
      );
      await tester.tap(find.byKey(const ValueKey('save-transaction')));
      await tester.pumpAndSettle();

      expect(_textOf(tester, 'home-cash-balance'), 'Rp 100.000');
      expect(_textOf(tester, 'home-saldo-balance'), '-Rp 102.500');
      expect(
        repository.transactions.single.transaction.kind,
        TransactionKind.cashWithdrawal,
      );
      expect(repository.transactions.single.transaction.adminFee, 2500);
    },
  );

  testWidgets('nominal di beranda dapat disembunyikan termasuk biaya admin', (
    tester,
  ) async {
    final repository = FakeFinanceRepository();
    final food = _categoryBy(
      repository.categories,
      'Makan',
      TransactionType.expense,
    );
    await repository.addTransaction(
      type: TransactionType.expense,
      amount: 100000,
      categoryId: food.id,
      date: DateTime.now(),
      kind: TransactionKind.cashWithdrawal,
      adminFee: 2500,
      note: '',
    );
    await _pumpApp(tester, repository);
    expect(_textOf(tester, 'home-total-balance'), '-Rp 2.500');
    final toggle = find.byKey(const ValueKey('home-toggle-amounts'));
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.textContaining('Rp '), findsNothing);
    expect(_textOf(tester, 'home-cash-balance'), '••••••');
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(_textOf(tester, 'home-total-balance'), '-Rp 2.500');
    expect(_textOf(tester, 'home-saldo-balance'), '-Rp 102.500');
  });

  testWidgets(
    'pencarian riwayat mengikuti filter dan Lihat semua menghapusnya',
    (tester) async {
      final repository = FakeFinanceRepository();
      final food = _categoryBy(
        repository.categories,
        'Makan',
        TransactionType.expense,
      );
      final salary = _categoryBy(
        repository.categories,
        'Gaji',
        TransactionType.income,
      );
      await repository.addTransaction(
        type: TransactionType.expense,
        amount: 15000,
        categoryId: food.id,
        date: DateTime.now(),
        note: 'Nasi goreng',
      );
      await repository.addTransaction(
        type: TransactionType.income,
        amount: 50000,
        categoryId: salary.id,
        date: DateTime.now(),
        note: 'Bonus',
      );
      await _pumpApp(tester, repository);
      await tester.tap(find.byKey(const ValueKey('nav-history')));
      await tester.pumpAndSettle();
      final search = find.byKey(const ValueKey('history-search'));
      await tester.enterText(search, '  GORENG ');
      await tester.pumpAndSettle();
      expect(find.text('Nasi goreng'), findsOneWidget);
      expect(find.text('Bonus'), findsNothing);
      await tester.enterText(search, 'gaji');
      await tester.pumpAndSettle();
      expect(find.text('Bonus'), findsOneWidget);
      expect(find.text('Nasi goreng'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('filter-type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pengeluaran').last);
      await tester.pumpAndSettle();
      expect(find.text('Tidak ada transaksi yang cocok'), findsOneWidget);
      await tester.tap(find.byTooltip('Hapus pencarian'));
      await tester.pumpAndSettle();
      expect(find.text('Nasi goreng'), findsOneWidget);
      expect(find.text('Bonus'), findsNothing);
      await tester.enterText(search, 'gaji');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-home')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('home-see-all')));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(search).controller!.text, isEmpty);
      expect(find.text('2 transaksi tercatat'), findsOneWidget);
      expect(find.text('Bonus'), findsOneWidget);
      expect(find.text('Nasi goreng'), findsOneWidget);
    },
  );

  testWidgets('simpan tetap terlihat di atas keyboard pada layar kecil', (
    tester,
  ) async {
    final repository = FakeFinanceRepository();
    await _pumpApp(tester, repository);
    tester.view.physicalSize = const Size(360, 720);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home-add-transaction')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('type-income')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('transaction-kind-topUp')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('transaction-kind-regular')));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    final save = find.byKey(const ValueKey('save-transaction'));
    expect(tester.getBottomLeft(save).dy, lessThanOrEqualTo(420));
    await tester.enterText(find.byKey(const ValueKey('amount-field')), '50000');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(
      repository.transactions.single.transaction.type,
      TransactionType.income,
    );
    expect(repository.transactions.single.transaction.wallet, Wallet.balance);
  });

  testWidgets('pintasan beranda menyiapkan jenis transaksi dan nominal cepat', (
    tester,
  ) async {
    final repository = FakeFinanceRepository();
    await _pumpApp(tester, repository);
    for (final shortcut in [
      'home-add-income',
      'home-top-up',
      'home-withdraw',
    ]) {
      await tester.tap(find.byKey(ValueKey(shortcut)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('preset-50000')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('amount-field')),
          matching: find.text('50.000'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('save-transaction')));
      await tester.pumpAndSettle();
      await _clearSnackBar(tester);
    }
    final saved = repository.transactions.map((item) => item.transaction);
    expect(saved, hasLength(3));
    expect(saved.every((tx) => tx.amount == 50000), isTrue);
    final income = saved.singleWhere(
      (tx) => tx.kind == TransactionKind.regular,
    );
    expect(income.type, TransactionType.income);
    expect(
      saved.singleWhere((tx) => tx.kind == TransactionKind.topUp).wallet,
      Wallet.cash,
    );
    expect(
      saved
          .singleWhere((tx) => tx.kind == TransactionKind.cashWithdrawal)
          .wallet,
      Wallet.balance,
    );
    expect(_textOf(tester, 'home-total-balance'), 'Rp 50.000');
  });

  testWidgets('riwayat: filter jenis, ubah, dan hapus transaksi', (
    tester,
  ) async {
    final repository = FakeFinanceRepository();
    final categories = repository.categories;
    final food = _categoryBy(categories, 'Makan', TransactionType.expense);
    final transport = _categoryBy(
      categories,
      'Transportasi',
      TransactionType.expense,
    );
    final salary = _categoryBy(categories, 'Gaji', TransactionType.income);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final previousMonthDate = DateTime(now.year, now.month - 1, 15);
    await repository.addTransaction(
      type: TransactionType.income,
      amount: 1000000,
      categoryId: salary.id,
      date: today,
      note: 'Gaji bulanan',
    );
    await repository.addTransaction(
      type: TransactionType.expense,
      amount: 45000,
      categoryId: food.id,
      date: today,
      note: 'Makan siang',
    );
    await repository.addTransaction(
      type: TransactionType.expense,
      amount: 20000,
      categoryId: transport.id,
      date: previousMonthDate,
      note: 'Ojek bulan lalu',
    );
    await _pumpApp(tester, repository);

    await tester.tap(find.byKey(const ValueKey('nav-history')));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Transaksi'), findsOneWidget);
    expect(find.text('3 transaksi tercatat'), findsOneWidget);
    expect(find.text('Gaji bulanan'), findsOneWidget);
    expect(find.text('Makan siang'), findsOneWidget);
    expect(find.text('Ojek bulan lalu'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('filter-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pengeluaran').last);
    await tester.pumpAndSettle();
    expect(find.text('Menampilkan 2 dari 3 transaksi'), findsOneWidget);
    expect(find.text('Gaji bulanan'), findsNothing);
    expect(find.text('Makan siang'), findsOneWidget);
    expect(find.text('Ojek bulan lalu'), findsOneWidget);

    await tester.tap(find.text('Makan siang'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Transaksi'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('amount-field')), '55000');
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('note-field')),
      220,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('transaction-form-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.enterText(
      find.byKey(const ValueKey('note-field')),
      'Makan malam',
    );
    await tester.tap(find.byKey(const ValueKey('save-transaction')));
    await tester.pumpAndSettle();
    await _clearSnackBar(tester);

    expect(find.text('Makan malam'), findsOneWidget);
    expect(find.text('Makan siang'), findsNothing);
    expect(find.text('-Rp 55.000'), findsOneWidget);

    await tester.tap(find.text('Makan malam'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('delete-transaction')));
    await tester.pumpAndSettle();
    expect(find.text('Hapus transaksi?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    await _clearSnackBar(tester);

    expect(find.text('Makan malam'), findsNothing);
    expect(find.text('Menampilkan 1 dari 2 transaksi'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('filter-reset')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('filter-reset')));
    await tester.pumpAndSettle();
    expect(find.text('2 transaksi tercatat'), findsOneWidget);
    expect(find.text('Gaji bulanan'), findsOneWidget);
    expect(find.text('Ojek bulan lalu'), findsOneWidget);
    expect(repository.transactions, hasLength(2));
  });

  testWidgets('rekap bulanan dan grafik memakai data bulan terpilih', (
    tester,
  ) async {
    final repository = FakeFinanceRepository();
    final categories = repository.categories;
    final food = _categoryBy(categories, 'Makan', TransactionType.expense);
    final transport = _categoryBy(
      categories,
      'Transportasi',
      TransactionType.expense,
    );
    final salary = _categoryBy(categories, 'Gaji', TransactionType.income);

    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    final previousMonthDate = DateTime(now.year, now.month - 1, 15);
    await repository.addTransaction(
      type: TransactionType.income,
      amount: 1000000,
      categoryId: salary.id,
      date: now,
      note: 'Gaji',
    );
    await repository.addTransaction(
      type: TransactionType.expense,
      amount: 250000,
      categoryId: food.id,
      date: now,
      note: 'Belanja makan',
    );
    await repository.addTransaction(
      type: TransactionType.income,
      amount: 500000,
      categoryId: salary.id,
      date: previousMonthDate,
      note: 'Gaji lalu',
    );
    await repository.addTransaction(
      type: TransactionType.expense,
      amount: 100000,
      categoryId: transport.id,
      date: previousMonthDate,
      note: 'Ojek lalu',
    );
    await _pumpApp(tester, repository);

    await _scrollTo(
      tester,
      find.byKey(const ValueKey('home-recap-card')),
      listKey: 'home-list',
    );
    await tester.tap(find.byKey(const ValueKey('home-recap-card')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('monthly-spending')), findsOneWidget);
    expect(_textOf(tester, 'recap-net-total'), 'Rp 750.000');
    expect(_textOf(tester, 'recap-income-amount'), 'Rp 1.000.000');
    expect(_textOf(tester, 'recap-expense-amount'), 'Rp 250.000');
    expect(_textOf(tester, 'recap-income-comparison'), '+Rp 500.000 (+100%)');
    expect(_textOf(tester, 'recap-expense-comparison'), '+Rp 150.000 (+150%)');

    await tester.tap(find.byKey(const ValueKey('recap-open-history')));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Transaksi'), findsOneWidget);
    expect(find.text('Menampilkan 2 dari 4 transaksi'), findsOneWidget);
    expect(find.text(formatMonthYear(currentMonth)), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('nav-recap')));
    await tester.pumpAndSettle();

    await _scrollTo(
      tester,
      find.byKey(const ValueKey('recap-type-income')),
      listKey: 'recap-monthly-list',
    );
    await tester.tap(find.byKey(const ValueKey('recap-type-income')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('breakdown-row-${salary.id}')), findsOneWidget);
    expect(find.byKey(ValueKey('breakdown-row-${food.id}')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('recap-tab-charts')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('trend-card')), findsOneWidget);
    expect(
      find.textContaining('6 bulan hingga ${formatMonthYear(currentMonth)}'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('trend-range-3')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('3 bulan hingga ${formatMonthYear(currentMonth)}'),
      findsOneWidget,
    );

    await _scrollTo(
      tester,
      find.byKey(const ValueKey('chart-type-income')),
      listKey: 'recap-charts-list',
    );
    expect(_textOf(tester, 'donut-total'), 'Rp 250.000');
    await tester.tap(find.byKey(const ValueKey('chart-type-income')));
    await tester.pumpAndSettle();
    expect(_textOf(tester, 'donut-total'), 'Rp 1.000.000');

    await _scrollTo(
      tester,
      find.byKey(const ValueKey('daily-card')),
      listKey: 'recap-charts-list',
    );
    expect(find.text('Arus Kas Harian'), findsOneWidget);
    expect(find.text('Belum ada arus kas'), findsNothing);
  });

  testWidgets('pengaturan: bahasa, tema, dan kategori', (tester) async {
    final repository = FakeFinanceRepository();
    await _pumpApp(tester, repository);

    await tester.tap(find.byKey(const ValueKey('nav-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Saldo Awal'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('theme-blue')));
    await tester.pumpAndSettle();
    expect(repository.preferences.themeSeed, 0xFF1976D2);

    await tester.tap(find.byKey(const ValueKey('theme-custom')));
    await tester.pumpAndSettle();
    final colorWheel = find.byKey(const ValueKey('theme-color-wheel'));
    expect(colorWheel, findsOneWidget);
    await tester.drag(colorWheel, const Offset(65, -40));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('theme-custom-save')));
    await tester.pumpAndSettle();
    expect(repository.preferences.themeSeed, isNot(0xFF1976D2));

    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();
    expect(repository.preferences.languageCode, 'en');
    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bahasa Indonesia').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('add-category')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('category-name-field')),
      'Makan',
    );
    await tester.tap(find.byKey(const ValueKey('save-category')));
    await tester.pumpAndSettle();
    expect(find.text('Nama kategori sudah digunakan.'), findsOneWidget);
    expect(find.byKey(const ValueKey('category-name-field')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('category-name-field')),
      'Kopi',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('category-icon-coffee')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('save-category')));
    await tester.pumpAndSettle();
    await _clearSnackBar(tester);

    final kopi = repository.categories.firstWhere(
      (category) =>
          category.name == 'Kopi' && category.type == TransactionType.expense,
    );
    expect(kopi.iconKey, 'coffee');
    expect(kopi.isArchived, isFalse);

    await _scrollTo(
      tester,
      find.byKey(ValueKey('category-tile-${kopi.id}')),
      listKey: 'settings-list',
    );
    await tester.tap(find.byKey(ValueKey('category-tile-${kopi.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Ubah Kategori'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('category-name-field')),
      'Kopi Susu',
    );
    await tester.tap(find.byKey(const ValueKey('save-category')));
    await tester.pumpAndSettle();
    await _clearSnackBar(tester);

    expect(
      repository.categories
          .firstWhere((category) => category.id == kopi.id)
          .name,
      'Kopi Susu',
    );

    await _scrollTo(
      tester,
      find.byKey(ValueKey('category-archive-${kopi.id}')),
      listKey: 'settings-list',
    );
    await tester.tap(find.byKey(ValueKey('category-archive-${kopi.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Arsipkan kategori?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-archive-category')));
    await tester.pumpAndSettle();
    await _clearSnackBar(tester);

    expect(
      repository.categories
          .firstWhere((category) => category.id == kopi.id)
          .isArchived,
      isTrue,
    );

    await _scrollTo(
      tester,
      find.byKey(ValueKey('category-restore-${kopi.id}')),
      listKey: 'settings-list',
    );
    expect(find.text('Kopi Susu'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('category-restore-${kopi.id}')));
    await tester.pumpAndSettle();
    await _clearSnackBar(tester);

    expect(
      repository.categories
          .firstWhere((category) => category.id == kopi.id)
          .isArchived,
      isFalse,
    );

    await _scrollTo(
      tester,
      find.byKey(const ValueKey('settings-type-income')),
      listKey: 'settings-list',
      delta: -220,
    );
    await tester.tap(find.byKey(const ValueKey('settings-type-income')));
    await tester.pumpAndSettle();
    expect(_textOf(tester, 'category-count-summary'), '4 aktif');
    expect(find.text('Gaji'), findsOneWidget);
    expect(find.text('Kopi Susu'), findsNothing);
  });

  testWidgets(
    'rekap kosong menampilkan empty state dan tidak bisa ke bulan depan',
    (tester) async {
      final repository = FakeFinanceRepository();
      await _pumpApp(tester, repository);

      await tester.tap(find.byKey(const ValueKey('nav-recap')));
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final currentMonth = DateTime(now.year, now.month);
      final previousMonth = addMonths(currentMonth, -1);

      expect(_textOf(tester, 'recap-net-total'), 'Rp 0');
      expect(
        find.text('Belum ada transaksi di ${formatMonthYear(currentMonth)}'),
        findsOneWidget,
      );
      expect(find.text('Catat Transaksi'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('month-next')))
            .onPressed,
        isNull,
      );

      await tester.tap(find.byKey(const ValueKey('month-prev')));
      await tester.pumpAndSettle();
      expect(
        find.text('Belum ada transaksi di ${formatMonthYear(previousMonth)}'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('month-next')))
            .onPressed,
        isNotNull,
      );

      await tester.tap(find.byKey(const ValueKey('recap-tab-charts')));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada data tren'), findsOneWidget);
      expect(find.text('Belum ada pengeluaran'), findsOneWidget);

      await _scrollTo(
        tester,
        find.byKey(const ValueKey('daily-card')),
        listKey: 'recap-charts-list',
      );
      expect(find.text('Belum ada arus kas'), findsOneWidget);
    },
  );
}
