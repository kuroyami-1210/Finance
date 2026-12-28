import 'package:drift/drift.dart';

import '../domain/finance_calculations.dart';
import '../domain/models.dart';
import '../domain/transaction_type.dart';
import 'database.dart';

/// Akses data keuangan di atas Drift.
class FinanceRepository {
  FinanceRepository(this._db);

  final AppDatabase _db;

  Stream<AppSettingsRecord> watchSettings() =>
      _db.select(_db.appSettings).watchSingle();

  Stream<List<CategoryRecord>> watchCategories() {
    final query = _db.select(_db.categories)
      ..orderBy([
        (table) => OrderingTerm.asc(table.type),
        (table) => OrderingTerm.asc(table.sortOrder),
        (table) => OrderingTerm.asc(table.id),
      ]);
    return query.watch();
  }

  Stream<List<TransactionWithCategory>> watchTransactions() {
    final query = _db.select(_db.transactions).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.transactions.categoryId),
      ),
    ])..orderBy([
        OrderingTerm.desc(_db.transactions.date),
        OrderingTerm.desc(_db.transactions.id),
      ]);

    return query.watch().map(
      (rows) => [
        for (final row in rows)
          TransactionWithCategory(
            transaction: row.readTable(_db.transactions),
            category: row.readTable(_db.categories),
          ),
      ],
    );
  }

  Future<void> setInitialBalance(int value) async {
    final updated = await (_db.update(_db.appSettings)
          ..where((table) => table.id.equals(1)))
        .write(AppSettingsCompanion(initialBalance: Value(value)));
    if (updated == 0) {
      await _db.into(_db.appSettings).insert(
            AppSettingsCompanion.insert(
              id: const Value(1),
              initialBalance: Value(value),
            ),
          );
    }
  }

  Future<int> addTransaction({
    required TransactionType type,
    required int amount,
    required int categoryId,
    required DateTime date,
    required String note,
  }) {
    final now = DateTime.now();
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return _db.into(_db.transactions).insert(
          TransactionsCompanion.insert(
            type: type,
            amount: amount,
            categoryId: categoryId,
            date: normalizedDate,
            dayKey: dayKeyFor(normalizedDate),
            note: Value(note.trim()),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<void> updateTransaction({
    required int id,
    required TransactionType type,
    required int amount,
    required int categoryId,
    required DateTime date,
    required String note,
  }) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    await (_db.update(_db.transactions)
          ..where((table) => table.id.equals(id)))
        .write(
      TransactionsCompanion(
        type: Value(type),
        amount: Value(amount),
        categoryId: Value(categoryId),
        date: Value(normalizedDate),
        dayKey: Value(dayKeyFor(normalizedDate)),
        note: Value(note.trim()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteTransaction(int id) async {
    await (_db.delete(_db.transactions)..where((table) => table.id.equals(id)))
        .go();
  }

  Future<int> addCategory({
    required String name,
    required TransactionType type,
    required String iconKey,
    required int colorValue,
  }) async {
    final existing = await (_db.select(_db.categories)
          ..where((table) => table.type.equalsValue(type)))
        .get();
    var nextOrder = 0;
    for (final category in existing) {
      if (category.sortOrder >= nextOrder) {
        nextOrder = category.sortOrder + 1;
      }
    }
    return _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            name: name.trim(),
            type: type,
            iconKey: iconKey,
            colorValue: colorValue,
            sortOrder: Value(nextOrder),
          ),
        );
  }

  Future<void> updateCategory({
    required int id,
    required String name,
    required String iconKey,
    required int colorValue,
  }) async {
    await (_db.update(_db.categories)
          ..where((table) => table.id.equals(id)))
        .write(
      CategoriesCompanion(
        name: Value(name.trim()),
        iconKey: Value(iconKey),
        colorValue: Value(colorValue),
      ),
    );
  }

  Future<void> setCategoryArchived(int id, bool archived) async {
    await (_db.update(_db.categories)
          ..where((table) => table.id.equals(id)))
        .write(CategoriesCompanion(isArchived: Value(archived)));
  }
}
