import 'package:drift/native.dart';
import 'package:finance_application/data/database.dart';
import 'package:finance_application/data/default_categories.dart';
import 'package:finance_application/data/finance_repository.dart';
import 'package:finance_application/domain/transaction_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late FinanceRepository repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = FinanceRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('database baru berisi kategori bawaan dan preferensi default', () async {
    final categories = await repository.watchCategories().first;
    expect(categories.length, defaultCategories.length);
    expect(
      categories.where((category) => category.type == TransactionType.expense),
      hasLength(8),
    );
    expect(
      categories.where((category) => category.type == TransactionType.income),
      hasLength(4),
    );
    expect(
      categories.any(
        (category) =>
            category.name == 'Makan' &&
            category.type == TransactionType.expense &&
            category.iconKey == 'food',
      ),
      isTrue,
    );
    expect(
      categories.any(
        (category) =>
            category.name == 'Gaji' &&
            category.type == TransactionType.income &&
            category.iconKey == 'salary',
      ),
      isTrue,
    );
    expect(categories.every((category) => !category.isArchived), isTrue);

    final preferences = await repository.watchPreferences().first;
    expect(preferences.id, 1);
    expect(preferences.languageCode, 'id');
    expect(preferences.themeSeed, 0xFF0E6F5C);
  });

  test('preferensi bahasa dan tema dapat diperbarui', () async {
    await repository.updatePreferences(
      languageCode: 'en',
      themeSeed: 0xFF1976D2,
    );
    final preferences = await repository.watchPreferences().first;
    expect(preferences.languageCode, 'en');
    expect(preferences.themeSeed, 0xFF1976D2);
  });

  test('tambah, ubah, dan hapus transaksi dengan kategori ter-join', () async {
    final categories = await repository.watchCategories().first;
    final food = categories.firstWhere(
      (category) =>
          category.name == 'Makan' && category.type == TransactionType.expense,
    );
    final salary = categories.firstWhere(
      (category) =>
          category.name == 'Gaji' && category.type == TransactionType.income,
    );

    final id = await repository.addTransaction(
      type: TransactionType.expense,
      amount: 45000,
      categoryId: food.id,
      date: DateTime(2026, 12, 28, 15, 45),
      note: '  Makan siang  ',
    );

    var items = await repository.watchTransactions().first;
    expect(items, hasLength(1));
    expect(items.single.transaction.id, id);
    expect(items.single.transaction.type, TransactionType.expense);
    expect(items.single.transaction.amount, 45000);
    expect(items.single.transaction.note, 'Makan siang');
    expect(items.single.transaction.date, DateTime(2026, 12, 28));
    expect(items.single.transaction.dayKey, '2026-12-28');
    expect(items.single.transaction.categoryId, food.id);
    expect(items.single.category.id, food.id);
    expect(items.single.category.name, 'Makan');

    await repository.updateTransaction(
      id: id,
      type: TransactionType.income,
      amount: 500000,
      categoryId: salary.id,
      date: DateTime(2026, 12, 27, 8),
      note: '  Gaji  ',
    );

    items = await repository.watchTransactions().first;
    expect(items.single.transaction.type, TransactionType.income);
    expect(items.single.transaction.amount, 500000);
    expect(items.single.transaction.categoryId, salary.id);
    expect(items.single.category.name, 'Gaji');
    expect(items.single.transaction.date, DateTime(2026, 12, 27));
    expect(items.single.transaction.dayKey, '2026-12-27');
    expect(items.single.transaction.note, 'Gaji');

    await repository.addTransaction(
      type: TransactionType.expense,
      amount: 10000,
      categoryId: food.id,
      date: DateTime(2026, 12, 28),
      note: 'Kopi',
    );
    items = await repository.watchTransactions().first;
    expect(items, hasLength(2));
    expect(items.first.transaction.note, 'Kopi');
    expect(items.last.transaction.note, 'Gaji');

    await repository.deleteTransaction(id);
    items = await repository.watchTransactions().first;
    expect(items, hasLength(1));
    expect(items.single.transaction.note, 'Kopi');
  });

  test('transaksi dengan kategori tidak dikenal ditolak foreign key', () async {
    await expectLater(
      repository.addTransaction(
        type: TransactionType.expense,
        amount: 10000,
        categoryId: 999999,
        date: DateTime(2026, 12, 28),
        note: '',
      ),
      throwsA(anything),
    );
    expect(await repository.watchTransactions().first, isEmpty);
  });

  test('transaksi hanya dapat diubah atau dihapus sebelum 10 menit', () async {
    var now = DateTime(2026, 12, 29, 12);
    repository = FinanceRepository(database, clock: () => now);
    final categories = await repository.watchCategories().first;
    final food = categories.firstWhere((category) => category.name == 'Makan');
    final id = await repository.addTransaction(
      type: TransactionType.expense,
      amount: 5000,
      categoryId: food.id,
      date: now,
      note: '',
    );

    now = now.add(const Duration(minutes: 9, seconds: 59));
    await repository.updateTransaction(
      id: id,
      type: TransactionType.expense,
      amount: 6000,
      categoryId: food.id,
      date: now,
      note: '',
    );

    now = DateTime(2026, 12, 29, 12).add(const Duration(minutes: 10));
    await expectLater(
      repository.updateTransaction(
        id: id,
        type: TransactionType.expense,
        amount: 7000,
        categoryId: food.id,
        date: now,
        note: '',
      ),
      throwsA(isA<TransactionLockedException>()),
    );
    await expectLater(
      repository.deleteTransaction(id),
      throwsA(isA<TransactionLockedException>()),
    );
  });

  test('kategori dapat ditambah, diubah, diarsipkan, dan dipulihkan', () async {
    final before = await repository.watchCategories().first;
    final maxExpenseOrder = before
        .where((category) => category.type == TransactionType.expense)
        .map((category) => category.sortOrder)
        .reduce((a, b) => a > b ? a : b);

    final id = await repository.addCategory(
      name: '  Kopi  ',
      type: TransactionType.expense,
      iconKey: 'coffee',
      colorValue: 0xFF8B5CF6,
    );

    var categories = await repository.watchCategories().first;
    expect(categories, hasLength(before.length + 1));
    var added = categories.firstWhere((category) => category.id == id);
    expect(added.name, 'Kopi');
    expect(added.type, TransactionType.expense);
    expect(added.iconKey, 'coffee');
    expect(added.colorValue, 0xFF8B5CF6);
    expect(added.sortOrder, maxExpenseOrder + 1);
    expect(added.isArchived, isFalse);

    await repository.updateCategory(
      id: id,
      name: '  Kopi & Camilan  ',
      iconKey: 'food',
      colorValue: 0xFFEC4899,
    );
    categories = await repository.watchCategories().first;
    added = categories.firstWhere((category) => category.id == id);
    expect(added.name, 'Kopi & Camilan');
    expect(added.type, TransactionType.expense);
    expect(added.iconKey, 'food');
    expect(added.colorValue, 0xFFEC4899);

    await repository.setCategoryArchived(id, true);
    categories = await repository.watchCategories().first;
    expect(
      categories.firstWhere((category) => category.id == id).isArchived,
      isTrue,
    );

    await repository.setCategoryArchived(id, false);
    categories = await repository.watchCategories().first;
    expect(
      categories.firstWhere((category) => category.id == id).isArchived,
      isFalse,
    );
    // Kategori tidak pernah dihapus permanen.
    expect(categories.any((category) => category.id == id), isTrue);
  });
}
