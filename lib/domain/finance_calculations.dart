import '../data/database.dart';
import 'models.dart';
import 'transaction_type.dart';
import 'wallet.dart';

/// Awal bulan (tanggal 1, pukul 00.00 waktu lokal).
DateTime monthStart(DateTime date) => DateTime(date.year, date.month);

/// Menggeser bulan sebanyak [delta] bulan.
DateTime addMonths(DateTime month, int delta) =>
    DateTime(month.year, month.month + delta);

/// Jumlah hari dalam bulan dari [month].
int daysInMonth(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

/// Kunci bulan dengan format `yyyy-MM`.
String monthKey(DateTime month) =>
    '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}';

/// Kunci hari dengan format `yyyy-MM-dd`.
String dayKeyFor(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

class WalletBalances {
  const WalletBalances({required this.cash, required this.balance});

  final int cash;
  final int balance;
}

WalletBalances calculateWalletBalances(
  Iterable<TransactionWithCategory> transactions,
) {
  var cash = 0;
  var balance = 0;
  for (final item in transactions) {
    final tx = item.transaction;
    final amount = tx.amount;
    switch (tx.kind) {
      case TransactionKind.regular:
        final delta = tx.type == TransactionType.income ? amount : -amount;
        if (tx.wallet == Wallet.cash) {
          cash += delta;
        } else {
          balance += delta;
        }
      case TransactionKind.cashWithdrawal:
        balance -= amount + tx.adminFee;
        cash += amount;
      case TransactionKind.topUp:
        cash -= amount + tx.adminFee;
        balance += amount;
    }
  }
  return WalletBalances(cash: cash, balance: balance);
}

/// Saldo gabungan Cash dan Saldo.
int calculateBalance(Iterable<TransactionWithCategory> transactions) {
  final balances = calculateWalletBalances(transactions);
  return balances.cash + balances.balance;
}

const transactionEditWindow = Duration(minutes: 10);

bool canModifyTransaction(TransactionRecord transaction, DateTime now) {
  final age = now.difference(transaction.createdAt);
  return !age.isNegative && age < transactionEditWindow;
}

/// Ringkasan pemasukan dan pengeluaran untuk satu bulan.
class MonthTotals {
  const MonthTotals({
    required this.income,
    required this.expense,
    required this.count,
  });

  final int income;
  final int expense;
  final int count;

  int get net => income - expense;

  bool get isEmpty => count == 0;
}

/// Perbandingan nilai bulan berjalan terhadap bulan sebelumnya.
class AmountComparison {
  const AmountComparison({required this.current, required this.previous});

  final int current;
  final int previous;

  int get change => current - previous;

  /// Persentase perubahan; `null` jika bulan sebelumnya bernilai nol.
  double? get percentChange => previous == 0 ? null : change / previous * 100;

  bool get isFlat => change == 0;

  /// Ada kenaikan dari nol pada bulan sebelumnya.
  bool get isNewThisMonth => previous == 0 && current > 0;
}

/// Total satu kategori pada rincian bulanan.
class CategoryTotal {
  const CategoryTotal({
    required this.category,
    required this.amount,
    required this.share,
  });

  final CategoryRecord category;
  final int amount;

  /// Porsi terhadap total jenis transaksi terkait (0.0 - 1.0).
  final double share;
}

/// Rekap lengkap satu bulan.
class MonthlyRecap {
  const MonthlyRecap({
    required this.month,
    required this.totals,
    required this.previousTotals,
    required this.expenseByCategory,
    required this.incomeByCategory,
  });

  final DateTime month;
  final MonthTotals totals;
  final MonthTotals previousTotals;
  final List<CategoryTotal> expenseByCategory;
  final List<CategoryTotal> incomeByCategory;

  AmountComparison get incomeComparison =>
      AmountComparison(current: totals.income, previous: previousTotals.income);

  AmountComparison get expenseComparison => AmountComparison(
    current: totals.expense,
    previous: previousTotals.expense,
  );

  List<CategoryTotal> breakdownFor(TransactionType type) =>
      type == TransactionType.expense ? expenseByCategory : incomeByCategory;
}

/// Titik data tren bulanan.
class MonthlyTrendPoint {
  const MonthlyTrendPoint({
    required this.month,
    required this.income,
    required this.expense,
  });

  final DateTime month;
  final int income;
  final int expense;
}

/// Titik data arus kas harian dalam satu bulan.
class DailyCashflowPoint {
  const DailyCashflowPoint({
    required this.day,
    required this.income,
    required this.expense,
  });

  final int day;
  final int income;
  final int expense;

  bool get hasActivity => income > 0 || expense > 0;
}

MonthTotals _totalsForTransactions(
  Iterable<TransactionWithCategory> transactions,
) {
  var income = 0;
  var expense = 0;
  var count = 0;
  for (final item in transactions) {
    final tx = item.transaction;
    if (tx.kind == TransactionKind.regular) {
      if (tx.type == TransactionType.income) {
        income += tx.amount;
      } else {
        expense += tx.amount;
      }
      count++;
    } else if (tx.adminFee > 0) {
      expense += tx.adminFee;
      count++;
    }
  }
  return MonthTotals(income: income, expense: expense, count: count);
}

Iterable<TransactionWithCategory> transactionsInMonth(
  Iterable<TransactionWithCategory> transactions,
  DateTime month,
) {
  final prefix = monthKey(month);
  return transactions.where(
    (item) => item.transaction.dayKey.startsWith(prefix),
  );
}

/// Ringkasan total untuk satu bulan.
MonthTotals totalsForMonth(
  Iterable<TransactionWithCategory> transactions,
  DateTime month,
) => _totalsForTransactions(transactionsInMonth(transactions, month));

List<CategoryTotal> _categoryBreakdown(
  Iterable<TransactionWithCategory> transactions,
  TransactionType type,
) {
  final amountByCategory = <int, int>{};
  final categoryById = <int, CategoryRecord>{};

  for (final item in transactions) {
    final tx = item.transaction;
    final amount = tx.kind == TransactionKind.regular
        ? (tx.type == type ? tx.amount : 0)
        : (type == TransactionType.expense ? tx.adminFee : 0);
    if (amount <= 0) continue;
    final category = item.category;
    categoryById[category.id] = category;
    amountByCategory.update(
      category.id,
      (value) => value + amount,
      ifAbsent: () => amount,
    );
  }

  final total = amountByCategory.values.fold<int>(
    0,
    (sum, value) => sum + value,
  );
  if (total == 0) return const [];

  final result = [
    for (final entry in amountByCategory.entries)
      CategoryTotal(
        category: categoryById[entry.key]!,
        amount: entry.value,
        share: entry.value / total,
      ),
  ];

  result.sort((a, b) {
    final byAmount = b.amount.compareTo(a.amount);
    if (byAmount != 0) return byAmount;
    return a.category.name.compareTo(b.category.name);
  });
  return result;
}

/// Membangun rekap bulanan lengkap beserta pembanding bulan sebelumnya.
MonthlyRecap buildMonthlyRecap(
  Iterable<TransactionWithCategory> allTransactions,
  DateTime month,
) {
  final normalizedMonth = monthStart(month);
  final current = transactionsInMonth(
    allTransactions,
    normalizedMonth,
  ).toList();
  final previous = transactionsInMonth(
    allTransactions,
    addMonths(normalizedMonth, -1),
  ).toList();

  return MonthlyRecap(
    month: normalizedMonth,
    totals: _totalsForTransactions(current),
    previousTotals: _totalsForTransactions(previous),
    expenseByCategory: _categoryBreakdown(current, TransactionType.expense),
    incomeByCategory: _categoryBreakdown(current, TransactionType.income),
  );
}

/// Rincian kategori untuk satu bulan dan satu jenis transaksi.
List<CategoryTotal> categoryBreakdownForMonth(
  Iterable<TransactionWithCategory> allTransactions,
  DateTime month,
  TransactionType type,
) => _categoryBreakdown(transactionsInMonth(allTransactions, month), type);

/// Tren bulanan, diurutkan dari bulan terlama sampai [endMonth].
List<MonthlyTrendPoint> buildMonthlyTrend(
  Iterable<TransactionWithCategory> allTransactions,
  DateTime endMonth,
  int monthCount,
) {
  final end = monthStart(endMonth);
  final points = <MonthlyTrendPoint>[];
  for (var offset = monthCount - 1; offset >= 0; offset--) {
    final month = addMonths(end, -offset);
    final totals = totalsForMonth(allTransactions, month);
    points.add(
      MonthlyTrendPoint(
        month: month,
        income: totals.income,
        expense: totals.expense,
      ),
    );
  }
  return points;
}

/// Arus kas harian untuk setiap hari dalam [month].
List<DailyCashflowPoint> buildDailyCashflow(
  Iterable<TransactionWithCategory> allTransactions,
  DateTime month,
) {
  final count = daysInMonth(month);
  final incomeByDay = List<int>.filled(count + 1, 0);
  final expenseByDay = List<int>.filled(count + 1, 0);
  final normalizedMonth = monthStart(month);

  for (final item in transactionsInMonth(allTransactions, normalizedMonth)) {
    final tx = item.transaction;
    final day = tx.date.day;
    if (day < 1 || day > count) continue;
    if (tx.kind == TransactionKind.regular) {
      if (tx.type == TransactionType.income) {
        incomeByDay[day] += tx.amount;
      } else {
        expenseByDay[day] += tx.amount;
      }
    } else {
      expenseByDay[day] += tx.adminFee;
    }
  }

  return [
    for (var day = 1; day <= count; day++)
      DailyCashflowPoint(
        day: day,
        income: incomeByDay[day],
        expense: expenseByDay[day],
      ),
  ];
}

/// Menyaring transaksi untuk halaman riwayat.
List<TransactionWithCategory> filterTransactions(
  Iterable<TransactionWithCategory> transactions, {
  DateTime? month,
  TransactionType? type,
  int? categoryId,
}) {
  final prefix = month == null ? null : monthKey(month);
  return transactions.where((item) {
    final tx = item.transaction;
    if (prefix != null && !tx.dayKey.startsWith(prefix)) return false;
    if (type != null && tx.type != type) return false;
    if (categoryId != null && tx.categoryId != categoryId) return false;
    return true;
  }).toList();
}

/// Mengelompokkan transaksi berdasarkan `dayKey` dengan urutan tetap.
Map<String, List<TransactionWithCategory>> groupTransactionsByDay(
  Iterable<TransactionWithCategory> transactions,
) {
  final grouped = <String, List<TransactionWithCategory>>{};
  for (final item in transactions) {
    grouped.putIfAbsent(item.transaction.dayKey, () => []).add(item);
  }
  return grouped;
}
