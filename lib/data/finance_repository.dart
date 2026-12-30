import 'package:drift/drift.dart';

import '../core/theme/defaults.dart';
import '../domain/finance_calculations.dart';
import '../domain/models.dart';
import '../domain/transaction_type.dart';
import '../domain/wallet.dart';
import 'database.dart';

/// Akses data keuangan di atas Drift.
class TransactionLockedException implements Exception {
  const TransactionLockedException();

  @override
  String toString() => 'Transaksi sudah melewati batas waktu perubahan.';
}

class FinanceRepository {
  FinanceRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  Stream<AppPreferencesRecord> watchPreferences() =>
      _db.select(_db.appPreferences).watchSingle();

  Future<void> updatePreferences({String? languageCode, int? themeSeed}) async {
    final updated =
        await (_db.update(
          _db.appPreferences,
        )..where((table) => table.id.equals(1))).write(
          AppPreferencesCompanion(
            languageCode: languageCode == null
                ? const Value.absent()
                : Value(languageCode),
            themeSeed: themeSeed == null
                ? const Value.absent()
                : Value(themeSeed),
          ),
        );
    if (updated == 0) {
      await _db
          .into(_db.appPreferences)
          .insert(
            AppPreferencesCompanion.insert(
              id: const Value(1),
              languageCode: Value(languageCode ?? 'id'),
              themeSeed: Value(themeSeed ?? defaultThemeSeed),
            ),
          );
    }
  }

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
    final query =
        _db.select(_db.transactions).join([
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

  Future<int> addTransaction({
    required TransactionType type,
    required int amount,
    required int categoryId,
    required DateTime date,
    required String note,
    Wallet wallet = Wallet.balance,
    TransactionKind kind = TransactionKind.regular,
    int adminFee = 0,
  }) {
    final now = _clock();
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return _db
        .into(_db.transactions)
        .insert(
          TransactionsCompanion.insert(
            type: type,
            wallet: Value(wallet),
            kind: Value(kind),
            adminFee: Value(adminFee),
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
    Wallet wallet = Wallet.balance,
    TransactionKind kind = TransactionKind.regular,
    int adminFee = 0,
  }) async {
    final existing = await (_db.select(
      _db.transactions,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    if (existing == null || !canModifyTransaction(existing, _clock())) {
      throw const TransactionLockedException();
    }
    final normalizedDate = DateTime(date.year, date.month, date.day);
    await (_db.update(
      _db.transactions,
    )..where((table) => table.id.equals(id))).write(
      TransactionsCompanion(
        type: Value(type),
        wallet: Value(wallet),
        kind: Value(kind),
        adminFee: Value(adminFee),
        amount: Value(amount),
        categoryId: Value(categoryId),
        date: Value(normalizedDate),
        dayKey: Value(dayKeyFor(normalizedDate)),
        note: Value(note.trim()),
        updatedAt: Value(_clock()),
      ),
    );
  }

  Future<void> deleteTransaction(int id) async {
    final existing = await (_db.select(
      _db.transactions,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    if (existing == null || !canModifyTransaction(existing, _clock())) {
      throw const TransactionLockedException();
    }
    await (_db.delete(
      _db.transactions,
    )..where((table) => table.id.equals(id))).go();
  }

  Future<int> addCategory({
    required String name,
    required TransactionType type,
    required String iconKey,
    required int colorValue,
  }) async {
    final existing = await (_db.select(
      _db.categories,
    )..where((table) => table.type.equalsValue(type))).get();
    var nextOrder = 0;
    for (final category in existing) {
      if (category.sortOrder >= nextOrder) {
        nextOrder = category.sortOrder + 1;
      }
    }
    return _db
        .into(_db.categories)
        .insert(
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
    await (_db.update(
      _db.categories,
    )..where((table) => table.id.equals(id))).write(
      CategoriesCompanion(
        name: Value(name.trim()),
        iconKey: Value(iconKey),
        colorValue: Value(colorValue),
      ),
    );
  }

  Future<void> setCategoryArchived(int id, bool archived) async {
    await (_db.update(_db.categories)..where((table) => table.id.equals(id)))
        .write(CategoriesCompanion(isArchived: Value(archived)));
  }
}
