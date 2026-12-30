import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/finance_repository.dart';
import '../domain/finance_calculations.dart';
import '../domain/models.dart';
import '../domain/transaction_type.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final financeRepositoryProvider = Provider<FinanceRepository>((ref) {
  return FinanceRepository(ref.watch(databaseProvider));
});

final preferencesProvider = StreamProvider<AppPreferencesRecord>((ref) {
  return ref.watch(financeRepositoryProvider).watchPreferences();
});

final categoriesProvider = StreamProvider<List<CategoryRecord>>((ref) {
  return ref.watch(financeRepositoryProvider).watchCategories();
});

final transactionsProvider = StreamProvider<List<TransactionWithCategory>>((
  ref,
) {
  return ref.watch(financeRepositoryProvider).watchTransactions();
});

/// Gabungan seluruh data yang dibutuhkan halaman utama.
final financeDataProvider = Provider<AsyncValue<FinanceData>>((ref) {
  final preferences = ref.watch(preferencesProvider);
  final categories = ref.watch(categoriesProvider);
  final transactions = ref.watch(transactionsProvider);

  if (preferences.hasError) {
    return AsyncError<FinanceData>(
      preferences.error!,
      preferences.stackTrace ?? StackTrace.empty,
    );
  }
  if (categories.hasError) {
    return AsyncError<FinanceData>(
      categories.error!,
      categories.stackTrace ?? StackTrace.empty,
    );
  }
  if (transactions.hasError) {
    return AsyncError<FinanceData>(
      transactions.error!,
      transactions.stackTrace ?? StackTrace.empty,
    );
  }
  if (preferences.hasValue && categories.hasValue && transactions.hasValue) {
    return AsyncData(
      FinanceData(
        preferences: preferences.requireValue,
        categories: categories.requireValue,
        transactions: transactions.requireValue,
      ),
    );
  }
  return const AsyncLoading<FinanceData>();
});

/// Memuat ulang seluruh stream data keuangan.
void refreshFinanceData(WidgetRef ref) {
  ref.invalidate(preferencesProvider);
  ref.invalidate(categoriesProvider);
  ref.invalidate(transactionsProvider);
}

/// Indeks tab navigasi bawah: 0 Beranda, 1 Riwayat, 2 Rekap, 3 Pengaturan.
class AppTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) {
    if (state != index) state = index;
  }
}

final selectedTabProvider = NotifierProvider<AppTabNotifier, int>(
  AppTabNotifier.new,
);

/// Indeks tab di halaman Rekap: 0 Bulanan, 1 Grafik.
class RecapTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) {
    if (state != index) state = index;
  }
}

final recapTabProvider = NotifierProvider<RecapTabNotifier, int>(
  RecapTabNotifier.new,
);

/// Bulan yang dipilih di halaman Rekap.
class SelectedMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => monthStart(DateTime.now());

  void select(DateTime month) {
    final normalized = monthStart(month);
    if (normalized.isAfter(monthStart(DateTime.now()))) return;
    if (state != normalized) state = normalized;
  }

  void previous() {
    state = addMonths(state, -1);
  }

  void next() {
    final candidate = addMonths(state, 1);
    if (!candidate.isAfter(monthStart(DateTime.now()))) {
      state = candidate;
    }
  }
}

final selectedMonthProvider = NotifierProvider<SelectedMonthNotifier, DateTime>(
  SelectedMonthNotifier.new,
);

/// Filter halaman riwayat transaksi.
class HistoryFilter {
  const HistoryFilter({
    this.month,
    this.type,
    this.categoryId,
    this.query = '',
  });

  final DateTime? month;
  final TransactionType? type;
  final int? categoryId;

  final String query;

  bool get isActive =>
      query.trim().isNotEmpty ||
      month != null ||
      type != null ||
      categoryId != null;
}

class HistoryFilterNotifier extends Notifier<HistoryFilter> {
  @override
  HistoryFilter build() => const HistoryFilter();

  void showMonth(DateTime month) {
    state = HistoryFilter(month: monthStart(month));
  }

  void setMonth(DateTime? month) {
    state = HistoryFilter(
      query: state.query,
      month: month == null ? null : monthStart(month),
      type: state.type,
      categoryId: state.categoryId,
    );
  }

  void setType(TransactionType? type) {
    state = HistoryFilter(
      query: state.query,
      month: state.month,
      type: type,
      categoryId: type == state.type ? state.categoryId : null,
    );
  }

  void setCategory(int? categoryId) {
    state = HistoryFilter(
      query: state.query,
      month: state.month,
      type: state.type,
      categoryId: categoryId,
    );
  }

  void setQuery(String query) {
    state = HistoryFilter(
      month: state.month,
      type: state.type,
      categoryId: state.categoryId,
      query: query,
    );
  }

  void reset() {
    state = const HistoryFilter();
  }
}

final historyFilterProvider =
    NotifierProvider<HistoryFilterNotifier, HistoryFilter>(
      HistoryFilterNotifier.new,
    );
