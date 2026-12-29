import '../data/database.dart';

/// Transaksi beserta kategori yang sudah di-join dari database.
class TransactionWithCategory {
  const TransactionWithCategory({
    required this.transaction,
    required this.category,
  });

  final TransactionRecord transaction;
  final CategoryRecord category;
}

/// Seluruh data keuangan yang dibutuhkan UI.
class FinanceData {
  const FinanceData({
    required this.preferences,
    required this.categories,
    required this.transactions,
  });

  final AppPreferencesRecord preferences;
  final List<CategoryRecord> categories;
  final List<TransactionWithCategory> transactions;

  CategoryRecord? categoryById(int? id) {
    if (id == null) return null;
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }
}
