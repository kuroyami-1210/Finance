import 'package:finance_application/data/database.dart';
import 'package:finance_application/domain/finance_calculations.dart';
import 'package:finance_application/domain/models.dart';
import 'package:finance_application/domain/transaction_type.dart';
import 'package:finance_application/domain/wallet.dart';
import 'package:flutter_test/flutter_test.dart';

CategoryRecord _category(int id, String name, TransactionType type) {
  return CategoryRecord(
    id: id,
    name: name,
    type: type,
    iconKey: 'other',
    colorValue: 0xFF64748B,
    sortOrder: id,
    isArchived: false,
    createdAt: DateTime(2026, 1, 1),
  );
}

TransactionWithCategory _tx(
  int id, {
  required TransactionType type,
  required int amount,
  required CategoryRecord category,
  required DateTime date,
  String note = '',
  Wallet wallet = Wallet.balance,
  TransactionKind kind = TransactionKind.regular,
  int adminFee = 0,
}) {
  final normalized = DateTime(date.year, date.month, date.day);
  return TransactionWithCategory(
    transaction: TransactionRecord(
      id: id,
      type: type,
      wallet: wallet,
      kind: kind,
      adminFee: adminFee,
      amount: amount,
      categoryId: category.id,
      date: normalized,
      dayKey: dayKeyFor(normalized),
      note: note,
      createdAt: normalized,
      updatedAt: normalized,
    ),
    category: category,
  );
}

void main() {
  final food = _category(1, 'Makan', TransactionType.expense);
  final transport = _category(2, 'Transportasi', TransactionType.expense);
  final salary = _category(3, 'Gaji', TransactionType.income);
  final bonus = _category(4, 'Bonus', TransactionType.income);

  group('calculateBalance', () {
    test('menghitung pemasukan - pengeluaran', () {
      final transactions = [
        _tx(
          1,
          type: TransactionType.income,
          amount: 500000,
          category: salary,
          date: DateTime(2026, 7, 1),
        ),
        _tx(
          2,
          type: TransactionType.expense,
          amount: 250000,
          category: food,
          date: DateTime(2026, 7, 2),
        ),
        _tx(
          3,
          type: TransactionType.expense,
          amount: 300000,
          category: transport,
          date: DateTime(2026, 7, 3),
        ),
      ];
      expect(calculateBalance(transactions), -50000);
    });

    test('saldo bisa menjadi negatif', () {
      final transactions = [
        _tx(
          1,
          type: TransactionType.expense,
          amount: 5000,
          category: food,
          date: DateTime(2026, 7, 1),
        ),
      ];
      expect(calculateBalance(transactions), -5000);
    });

    test('tanpa transaksi saldo nol', () {
      expect(calculateBalance(const []), 0);
    });
  });

  group('saldo Cash dan Saldo', () {
    test('transfer memindahkan dana dan memotong biaya admin dari sumber', () {
      final transactions = [
        _tx(
          1,
          type: TransactionType.income,
          amount: 500000,
          category: salary,
          date: DateTime(2026, 7, 1),
          wallet: Wallet.cash,
        ),
        _tx(
          2,
          type: TransactionType.expense,
          amount: 100000,
          category: food,
          date: DateTime(2026, 7, 2),
          kind: TransactionKind.cashWithdrawal,
          adminFee: 2500,
        ),
        _tx(
          3,
          type: TransactionType.expense,
          amount: 50000,
          category: food,
          date: DateTime(2026, 7, 3),
          kind: TransactionKind.topUp,
          adminFee: 1000,
        ),
      ];
      final result = calculateWalletBalances(transactions);
      expect(result.cash, 549000);
      expect(result.balance, -52500);
      expect(result.cash + result.balance, 496500);
    });

    test(
      'rekap transfer mengecualikan nominal dan mencatat admin sebagai expense',
      () {
        final transactions = [
          _tx(
            1,
            type: TransactionType.expense,
            amount: 100000,
            category: food,
            date: DateTime(2026, 7, 3),
            kind: TransactionKind.topUp,
            adminFee: 1000,
          ),
        ];
        final totals = totalsForMonth(transactions, DateTime(2026, 7));
        expect(totals.income, 0);
        expect(totals.expense, 1000);
        expect(totals.count, 1);
      },
    );
  });

  group('rekap bulanan', () {
    final transactions = [
      _tx(
        1,
        type: TransactionType.income,
        amount: 1000000,
        category: salary,
        date: DateTime(2026, 7, 1),
      ),
      _tx(
        2,
        type: TransactionType.expense,
        amount: 100000,
        category: food,
        date: DateTime(2026, 7, 2),
      ),
      _tx(
        3,
        type: TransactionType.expense,
        amount: 50000,
        category: food,
        date: DateTime(2026, 7, 10),
      ),
      _tx(
        4,
        type: TransactionType.expense,
        amount: 250000,
        category: transport,
        date: DateTime(2026, 7, 15),
      ),
      _tx(
        5,
        type: TransactionType.income,
        amount: 200000,
        category: bonus,
        date: DateTime(2026, 7, 20),
      ),
      _tx(
        6,
        type: TransactionType.expense,
        amount: 100000,
        category: food,
        date: DateTime(2026, 6, 5),
      ),
      _tx(
        7,
        type: TransactionType.income,
        amount: 800000,
        category: salary,
        date: DateTime(2026, 6, 1),
      ),
      _tx(
        8,
        type: TransactionType.expense,
        amount: 999999,
        category: food,
        date: DateTime(2026, 5, 1),
      ),
    ];

    test('total bulan berjalan dan bulan sebelumnya', () {
      final totals = totalsForMonth(transactions, DateTime(2026, 7));
      expect(totals.income, 1200000);
      expect(totals.expense, 400000);
      expect(totals.net, 800000);
      expect(totals.count, 5);
      expect(totals.isEmpty, isFalse);
    });

    test('buildMonthlyRecap mengisi perbandingan dan rincian kategori', () {
      final recap = buildMonthlyRecap(transactions, DateTime(2026, 7, 18));
      expect(recap.month, DateTime(2026, 7));
      expect(recap.totals.income, 1200000);
      expect(recap.totals.expense, 400000);
      expect(recap.previousTotals.income, 800000);
      expect(recap.previousTotals.expense, 100000);

      expect(recap.incomeComparison.change, 400000);
      expect(recap.incomeComparison.percentChange, closeTo(50, 0.0001));
      expect(recap.incomeComparison.isFlat, isFalse);
      expect(recap.incomeComparison.isNewThisMonth, isFalse);

      expect(recap.expenseComparison.change, 300000);
      expect(recap.expenseComparison.percentChange, closeTo(300, 0.0001));

      expect(recap.expenseByCategory.length, 2);
      expect(recap.expenseByCategory[0].category.id, transport.id);
      expect(recap.expenseByCategory[0].amount, 250000);
      expect(recap.expenseByCategory[0].share, closeTo(0.625, 0.0001));
      expect(recap.expenseByCategory[1].category.id, food.id);
      expect(recap.expenseByCategory[1].amount, 150000);
      expect(recap.expenseByCategory[1].share, closeTo(0.375, 0.0001));

      expect(recap.incomeByCategory.length, 2);
      expect(recap.incomeByCategory[0].category.id, salary.id);
      expect(recap.incomeByCategory[0].amount, 1000000);
      expect(recap.incomeByCategory[0].share, closeTo(5 / 6, 0.0001));
      expect(recap.incomeByCategory[1].category.id, bonus.id);
      expect(recap.incomeByCategory[1].share, closeTo(1 / 6, 0.0001));
    });

    test('perbandingan aman saat bulan lalu kosong atau nol', () {
      final noPrevious = buildMonthlyRecap(
        transactions.where((item) => item.transaction.date.month == 7),
        DateTime(2026, 7),
      );
      expect(noPrevious.previousTotals.income, 0);
      expect(noPrevious.incomeComparison.previous, 0);
      expect(noPrevious.incomeComparison.current, 1200000);
      expect(noPrevious.incomeComparison.change, 1200000);
      expect(noPrevious.incomeComparison.percentChange, isNull);
      expect(noPrevious.incomeComparison.isNewThisMonth, isTrue);

      final empty = buildMonthlyRecap(const [], DateTime(2026, 7));
      expect(empty.totals.isEmpty, isTrue);
      expect(empty.totals.net, 0);
      expect(empty.incomeComparison.change, 0);
      expect(empty.incomeComparison.percentChange, isNull);
      expect(empty.incomeComparison.isFlat, isTrue);
      expect(empty.incomeComparison.isNewThisMonth, isFalse);
      expect(empty.expenseByCategory, isEmpty);
      expect(empty.incomeByCategory, isEmpty);
    });

    test('categoryBreakdownForMonth menyaring jenis dan bulan', () {
      final income = categoryBreakdownForMonth(
        transactions,
        DateTime(2026, 7),
        TransactionType.income,
      );
      expect(income.map((entry) => entry.category.name), ['Gaji', 'Bonus']);
      final expense = categoryBreakdownForMonth(
        transactions,
        DateTime(2026, 6),
        TransactionType.expense,
      );
      expect(expense.length, 1);
      expect(expense.single.amount, 100000);
      expect(expense.single.share, 1);
    });
  });

  group('tren bulanan', () {
    final transactions = [
      _tx(
        1,
        type: TransactionType.income,
        amount: 500000,
        category: salary,
        date: DateTime(2025, 12, 10),
      ),
      _tx(
        2,
        type: TransactionType.expense,
        amount: 200000,
        category: food,
        date: DateTime(2026, 1, 10),
      ),
      _tx(
        3,
        type: TransactionType.income,
        amount: 900000,
        category: salary,
        date: DateTime(2026, 3, 10),
      ),
      _tx(
        4,
        type: TransactionType.expense,
        amount: 300000,
        category: food,
        date: DateTime(2026, 3, 11),
      ),
      _tx(
        5,
        type: TransactionType.income,
        amount: 1000000,
        category: salary,
        date: DateTime(2026, 6, 1),
      ),
      _tx(
        6,
        type: TransactionType.expense,
        amount: 400000,
        category: food,
        date: DateTime(2026, 6, 2),
      ),
      _tx(
        7,
        type: TransactionType.expense,
        amount: 999999,
        category: food,
        date: DateTime(2026, 7, 1),
      ),
    ];

    test('enam bulan berakhir di bulan terpilih', () {
      final points = buildMonthlyTrend(transactions, DateTime(2026, 6), 6);
      expect(points.length, 6);
      expect(points.first.month, DateTime(2026, 1));
      expect(points.last.month, DateTime(2026, 6));
      final byMonth = {
        for (final point in points) point.month: (point.income, point.expense),
      };
      expect(byMonth[DateTime(2026, 1)], (0, 200000));
      expect(byMonth[DateTime(2026, 2)], (0, 0));
      expect(byMonth[DateTime(2026, 3)], (900000, 300000));
      expect(byMonth[DateTime(2026, 5)], (0, 0));
      expect(byMonth[DateTime(2026, 6)], (1000000, 400000));
    });

    test('tiga dan dua belas bulan melewati batas tahun', () {
      final three = buildMonthlyTrend(transactions, DateTime(2026, 1), 3);
      expect(three.map((point) => point.month).toList(), [
        DateTime(2025, 11),
        DateTime(2025, 12),
        DateTime(2026, 1),
      ]);
      expect(three[1].income, 500000);

      final twelve = buildMonthlyTrend(transactions, DateTime(2026, 2), 12);
      expect(twelve.length, 12);
      expect(twelve.first.month, DateTime(2025, 3));
      expect(twelve.last.month, DateTime(2026, 2));
    });
  });

  group('arus kas harian', () {
    test('menjumlahkan pemasukan dan pengeluaran per hari', () {
      final transactions = [
        _tx(
          1,
          type: TransactionType.income,
          amount: 1000000,
          category: salary,
          date: DateTime(2026, 7, 2),
        ),
        _tx(
          2,
          type: TransactionType.expense,
          amount: 100000,
          category: food,
          date: DateTime(2026, 7, 2),
        ),
        _tx(
          3,
          type: TransactionType.expense,
          amount: 50000,
          category: food,
          date: DateTime(2026, 7, 15),
        ),
        _tx(
          4,
          type: TransactionType.expense,
          amount: 50000,
          category: food,
          date: DateTime(2026, 7, 15),
        ),
        _tx(
          5,
          type: TransactionType.income,
          amount: 9000000,
          category: salary,
          date: DateTime(2026, 6, 30),
        ),
      ];
      final points = buildDailyCashflow(transactions, DateTime(2026, 7));
      expect(points.length, 31);
      expect(points.first.day, 1);
      expect(points.last.day, 31);
      expect(points[0].hasActivity, isFalse);
      expect(points[1].income, 1000000);
      expect(points[1].expense, 100000);
      expect(points[1].hasActivity, isTrue);
      expect(points[14].expense, 100000);
      expect(points[14].income, 0);
      expect(points[30].hasActivity, isFalse);
    });

    test('jumlah hari mengikuti tahun kabisat', () {
      expect(buildDailyCashflow(const [], DateTime(2024, 2)).length, 29);
      expect(buildDailyCashflow(const [], DateTime(2026, 2)).length, 28);
      expect(buildDailyCashflow(const [], DateTime(2100, 2)).length, 28);
      expect(daysInMonth(DateTime(2026, 12)), 31);
    });
  });

  group('filter dan pengelompokan riwayat', () {
    final transactions = [
      _tx(
        1,
        type: TransactionType.income,
        amount: 1000000,
        category: salary,
        date: DateTime(2026, 7, 1),
        note: 'Gaji Juli',
      ),
      _tx(
        2,
        type: TransactionType.expense,
        amount: 50000,
        category: food,
        date: DateTime(2026, 7, 2),
        note: 'Makan siang',
      ),
      _tx(
        3,
        type: TransactionType.expense,
        amount: 20000,
        category: transport,
        date: DateTime(2026, 7, 2),
        note: 'Ojek',
      ),
      _tx(
        4,
        type: TransactionType.expense,
        amount: 75000,
        category: food,
        date: DateTime(2026, 7, 3),
        note: 'Makan malam',
      ),
      _tx(
        5,
        type: TransactionType.expense,
        amount: 100000,
        category: food,
        date: DateTime(2026, 6, 20),
        note: 'Makan Juni',
      ),
    ];

    test('filter bulan, jenis, dan kategori dapat digabung', () {
      expect(filterTransactions(transactions).length, 5);
      expect(
        filterTransactions(transactions, month: DateTime(2026, 7)).length,
        4,
      );
      expect(
        filterTransactions(
          transactions,
          type: TransactionType.income,
        ).map((item) => item.transaction.note),
        ['Gaji Juli'],
      );
      expect(
        filterTransactions(
          transactions,
          categoryId: food.id,
        ).map((item) => item.transaction.note),
        ['Makan siang', 'Makan malam', 'Makan Juni'],
      );
      expect(
        filterTransactions(
          transactions,
          month: DateTime(2026, 7),
          type: TransactionType.expense,
          categoryId: food.id,
        ).map((item) => item.transaction.note),
        ['Makan siang', 'Makan malam'],
      );
    });

    test('groupTransactionsByDay mempertahankan urutan kemunculan', () {
      final grouped = groupTransactionsByDay(transactions);
      expect(grouped.keys.toList(), [
        '2026-07-01',
        '2026-07-02',
        '2026-07-03',
        '2026-06-20',
      ]);
      expect(grouped['2026-07-02']!.length, 2);
      expect(grouped['2026-07-02']!.map((item) => item.transaction.note), [
        'Makan siang',
        'Ojek',
      ]);
    });
  });

  group('utilitas bulan', () {
    test('addMonths dan monthKey', () {
      expect(addMonths(DateTime(2026, 1), -1), DateTime(2025, 12));
      expect(addMonths(DateTime(2026, 12), 1), DateTime(2027, 1));
      expect(monthStart(DateTime(2026, 7, 28, 13, 45)), DateTime(2026, 7));
      expect(monthKey(DateTime(2026, 1)), '2026-01');
      expect(dayKeyFor(DateTime(2026, 2, 3)), '2026-02-03');
    });
  });
}
