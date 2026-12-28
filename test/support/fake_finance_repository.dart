import 'dart:async';

import 'package:finance_application/data/database.dart';
import 'package:finance_application/data/default_categories.dart';
import 'package:finance_application/data/finance_repository.dart';
import 'package:finance_application/domain/finance_calculations.dart';
import 'package:finance_application/domain/models.dart';
import 'package:finance_application/domain/transaction_type.dart';

/// Repository palsu dengan state di memori untuk widget test.
///
/// Semua operasi selesai lewat microtask tanpa timer maupun I/O nyata sehingga
/// aman digunakan di dalam fake async milik `testWidgets`.
class FakeFinanceRepository implements FinanceRepository {
  FakeFinanceRepository() {
    for (final category in defaultCategories) {
      _categories.add(
        CategoryRecord(
          id: ++_nextCategoryId,
          name: category.name,
          type: category.type,
          iconKey: category.iconKey,
          colorValue: category.colorValue,
          sortOrder: category.sortOrder,
          isArchived: false,
          createdAt: DateTime(2026, 1, 1),
        ),
      );
    }
    _settings = const AppSettingsRecord(id: 1, initialBalance: 0);
  }

  final _settingsController = StreamController<AppSettingsRecord>.broadcast();
  final _categoriesController =
      StreamController<List<CategoryRecord>>.broadcast();
  final _transactionsController =
      StreamController<List<TransactionWithCategory>>.broadcast();

  late AppSettingsRecord _settings;
  final List<CategoryRecord> _categories = <CategoryRecord>[];
  final List<TransactionRecord> _transactions = <TransactionRecord>[];
  int _nextCategoryId = 0;
  int _nextTransactionId = 0;

  AppSettingsRecord get settings => _settings;

  List<CategoryRecord> get categories =>
      List<CategoryRecord>.unmodifiable(_sortedCategories());

  List<TransactionWithCategory> get transactions =>
      List<TransactionWithCategory>.unmodifiable(_joinedTransactions());

  @override
  Stream<AppSettingsRecord> watchSettings() async* {
    yield _settings;
    yield* _settingsController.stream;
  }

  @override
  Stream<List<CategoryRecord>> watchCategories() async* {
    yield List<CategoryRecord>.unmodifiable(_sortedCategories());
    yield* _categoriesController.stream;
  }

  @override
  Stream<List<TransactionWithCategory>> watchTransactions() async* {
    yield _joinedTransactions();
    yield* _transactionsController.stream;
  }

  @override
  Future<void> setInitialBalance(int value) async {
    _settings = AppSettingsRecord(id: 1, initialBalance: value);
    _settingsController.add(_settings);
  }

  @override
  Future<int> addTransaction({
    required TransactionType type,
    required int amount,
    required int categoryId,
    required DateTime date,
    required String note,
  }) async {
    final id = ++_nextTransactionId;
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final now = DateTime.now();
    _transactions.add(
      TransactionRecord(
        id: id,
        type: type,
        amount: amount,
        categoryId: categoryId,
        date: normalizedDate,
        dayKey: dayKeyFor(normalizedDate),
        note: note.trim(),
        createdAt: now,
        updatedAt: now,
      ),
    );
    _emitTransactions();
    return id;
  }

  @override
  Future<void> updateTransaction({
    required int id,
    required TransactionType type,
    required int amount,
    required int categoryId,
    required DateTime date,
    required String note,
  }) async {
    final index = _transactions.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final existing = _transactions[index];
    final normalizedDate = DateTime(date.year, date.month, date.day);
    _transactions[index] = TransactionRecord(
      id: existing.id,
      type: type,
      amount: amount,
      categoryId: categoryId,
      date: normalizedDate,
      dayKey: dayKeyFor(normalizedDate),
      note: note.trim(),
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
    );
    _emitTransactions();
  }

  @override
  Future<void> deleteTransaction(int id) async {
    _transactions.removeWhere((item) => item.id == id);
    _emitTransactions();
  }

  @override
  Future<int> addCategory({
    required String name,
    required TransactionType type,
    required String iconKey,
    required int colorValue,
  }) async {
    var nextOrder = 0;
    for (final category in _categories) {
      if (category.type == type && category.sortOrder >= nextOrder) {
        nextOrder = category.sortOrder + 1;
      }
    }
    final id = ++_nextCategoryId;
    _categories.add(
      CategoryRecord(
        id: id,
        name: name.trim(),
        type: type,
        iconKey: iconKey,
        colorValue: colorValue,
        sortOrder: nextOrder,
        isArchived: false,
        createdAt: DateTime.now(),
      ),
    );
    _emitCategories();
    return id;
  }

  @override
  Future<void> updateCategory({
    required int id,
    required String name,
    required String iconKey,
    required int colorValue,
  }) async {
    final index = _categories.indexWhere((category) => category.id == id);
    if (index < 0) return;
    final existing = _categories[index];
    _categories[index] = CategoryRecord(
      id: existing.id,
      name: name.trim(),
      type: existing.type,
      iconKey: iconKey,
      colorValue: colorValue,
      sortOrder: existing.sortOrder,
      isArchived: existing.isArchived,
      createdAt: existing.createdAt,
    );
    _emitCategories();
  }

  @override
  Future<void> setCategoryArchived(int id, bool archived) async {
    final index = _categories.indexWhere((category) => category.id == id);
    if (index < 0) return;
    final existing = _categories[index];
    _categories[index] = CategoryRecord(
      id: existing.id,
      name: existing.name,
      type: existing.type,
      iconKey: existing.iconKey,
      colorValue: existing.colorValue,
      sortOrder: existing.sortOrder,
      isArchived: archived,
      createdAt: existing.createdAt,
    );
    _emitCategories();
  }

  void dispose() {
    _settingsController.close();
    _categoriesController.close();
    _transactionsController.close();
  }

  void _emitCategories() {
    _categoriesController.add(
      List<CategoryRecord>.unmodifiable(_sortedCategories()),
    );
  }

  void _emitTransactions() {
    _transactionsController.add(_joinedTransactions());
  }

  List<CategoryRecord> _sortedCategories() {
    final sorted = [..._categories];
    sorted.sort((a, b) {
      final byType = a.type.index.compareTo(b.type.index);
      if (byType != 0) return byType;
      final byOrder = a.sortOrder.compareTo(b.sortOrder);
      if (byOrder != 0) return byOrder;
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  List<TransactionWithCategory> _joinedTransactions() {
    final categoryById = {
      for (final category in _categories) category.id: category,
    };
    final joined = <TransactionWithCategory>[];
    for (final transaction in _transactions) {
      final category = categoryById[transaction.categoryId];
      if (category == null) continue;
      joined.add(
        TransactionWithCategory(
          transaction: transaction,
          category: category,
        ),
      );
    }
    joined.sort((a, b) {
      final byDate = b.transaction.date.compareTo(a.transaction.date);
      if (byDate != 0) return byDate;
      return b.transaction.id.compareTo(a.transaction.id);
    });
    return joined;
  }
}
