import 'package:material_ui/material_ui.dart';

class AppStrings {
  const AppStrings(this.isEnglish);

  final bool isEnglish;

  static AppStrings of(BuildContext context) =>
      AppStrings(Localizations.localeOf(context).languageCode == 'en');

  String greeting(int hour) {
    if (hour < 11) return isEnglish ? 'Good morning' : 'Selamat pagi';
    if (hour < 15) return isEnglish ? 'Good afternoon' : 'Selamat siang';
    if (hour < 18) return isEnglish ? 'Good afternoon' : 'Selamat sore';
    return isEnglish ? 'Good evening' : 'Selamat malam';
  }

  String get appName => 'MyDuit';
  String get home => isEnglish ? 'Home' : 'Beranda';
  String get history => isEnglish ? 'History' : 'Riwayat';
  String get recap => isEnglish ? 'Reports' : 'Rekap';
  String get settings => isEnglish ? 'Settings' : 'Pengaturan';
  String get mainBalance => isEnglish ? 'Main Balance' : 'Saldo Utama';
  String get totalBalance => isEnglish ? 'Total balance' : 'Total saldo';
  String get hideAmounts => isEnglish ? 'Hide amounts' : 'Sembunyikan nominal';
  String get showAmounts => isEnglish ? 'Show amounts' : 'Tampilkan nominal';
  String get searchHistory =>
      isEnglish ? 'Search notes or categories' : 'Cari catatan atau kategori';
  String get clearSearch => isEnglish ? 'Clear search' : 'Hapus pencarian';
  String get walletCash => isEnglish ? 'Cash' : 'Cash';
  String get walletBalance => isEnglish ? 'Balance' : 'Saldo';
  String get transactionKindRegular => isEnglish ? 'Regular' : 'Biasa';
  String get transactionKindCashWithdrawal =>
      isEnglish ? 'Cash Withdrawal' : 'Tarik Tunai';
  String get transactionKindTopUp => isEnglish ? 'Top Up' : 'Top Up';
  String get incomeTo => isEnglish ? 'Income to' : 'Masuk ke';
  String get expenseFrom => isEnglish ? 'Pay from' : 'Bayar dari';
  String get transferDirectionCashWithdrawal =>
      isEnglish ? 'Balance → Cash' : 'Saldo → Cash';
  String get transferDirectionTopUp =>
      isEnglish ? 'Cash → Balance' : 'Cash → Saldo';
  String get adminFee => isEnglish ? 'Admin Fee' : 'Biaya Admin';
  String get category => isEnglish ? 'Category' : 'Kategori';
  String get amount => isEnglish ? 'Amount' : 'Nominal';
  String get date => isEnglish ? 'Date' : 'Tanggal';
  String get noteOptional =>
      isEnglish ? 'Note (optional)' : 'Catatan (opsional)';
  String get income => isEnglish ? 'Income' : 'Pemasukan';
  String get expense => isEnglish ? 'Expense' : 'Pengeluaran';
  String get recentTransactions =>
      isEnglish ? 'Recent Transactions' : 'Transaksi Terbaru';
  String get seeAll => isEnglish ? 'See all' : 'Lihat semua';
  String get noTransactions =>
      isEnglish ? 'No transactions yet' : 'Belum ada transaksi';
  String get transactionPrompt => isEnglish
      ? 'Choose an action above to record your first transaction.'
      : 'Pilih salah satu tombol di atas untuk mencatat transaksi pertama.';
  String get thisMonthRecap =>
      isEnglish ? 'This Month’s Report' : 'Rekap Bulan Ini';
  String get language => isEnglish ? 'Language' : 'Bahasa';
  String get themeColor => isEnglish ? 'Theme color' : 'Tema warna';
  String get brightness => isEnglish ? 'Brightness' : 'Kecerahan';
  String get categories => isEnglish ? 'Categories' : 'Kategori';
  String get manageCategories => isEnglish
      ? 'Manage income and expense categories.'
      : 'Kelola kategori pemasukan dan pengeluaran.';
  String get add => isEnglish ? 'Add' : 'Tambah';
  String get active => isEnglish ? 'active' : 'aktif';
  String get archived => isEnglish ? 'archived' : 'diarsipkan';
  String get indonesian => 'Bahasa Indonesia';
  String get english => 'English';
  String get custom => isEnglish ? 'Custom' : 'Kustom';
  String get green => isEnglish ? 'Green' : 'Hijau';
  String get teal => isEnglish ? 'Teal' : 'Teal';
  String get blue => isEnglish ? 'Blue' : 'Biru';
  String get indigo => 'Indigo';
  String get purple => isEnglish ? 'Purple' : 'Ungu';
  String get pink => isEnglish ? 'Pink' : 'Pink';
  String get red => isEnglish ? 'Red' : 'Merah';
  String get orange => isEnglish ? 'Orange' : 'Oranye';
  String get transactionHistory =>
      isEnglish ? 'Transaction History' : 'Riwayat Transaksi';
  String get allMonths => isEnglish ? 'All months' : 'Semua bulan';
  String get allTypes => isEnglish ? 'All types' : 'Semua jenis';
  String get allCategories => isEnglish ? 'All categories' : 'Semua kategori';
  String get reset => isEnglish ? 'Reset' : 'Reset';
  String get noMatchingTransactions =>
      isEnglish ? 'No matching transactions' : 'Tidak ada transaksi yang cocok';
  String get resetFilters => isEnglish ? 'Reset filters' : 'Reset Filter';
  String get transaction => isEnglish ? 'Transaction' : 'Transaksi';
  String get editTransaction =>
      isEnglish ? 'Edit Transaction' : 'Edit Transaksi';
  String get addTransaction =>
      isEnglish ? 'Add Transaction' : 'Catat Transaksi';
  String get transactionType =>
      isEnglish ? 'Transaction type' : 'Jenis Transaksi';
  String get saveTransaction =>
      isEnglish ? 'Save transaction' : 'Simpan Transaksi';
  String get saveChanges => isEnglish ? 'Save changes' : 'Simpan Perubahan';
  String get delete => isEnglish ? 'Delete' : 'Hapus';
  String get cancel => isEnglish ? 'Cancel' : 'Batal';
  String get lockedTitle =>
      isEnglish ? 'Transaction details' : 'Detail Transaksi';
  String get lockedMessage => isEnglish
      ? 'This transaction is over 10 minutes old and can no longer be edited or deleted.'
      : 'Transaksi ini sudah lebih dari 10 menit sehingga tidak dapat diubah atau dihapus.';
  String get recordedAt => isEnglish ? 'Recorded at' : 'Dicatat pada';
  String get monthly => isEnglish ? 'Monthly' : 'Bulanan';
  String get charts => isEnglish ? 'Charts' : 'Grafik';
  String get expenseBreakdown =>
      isEnglish ? 'Expense breakdown' : 'Rincian Pengeluaran';
  String get incomeBreakdown =>
      isEnglish ? 'Income breakdown' : 'Rincian Pemasukan';
  String get themePreview => isEnglish ? 'Preview' : 'Pratinjau';
  String get difference => isEnglish ? 'Difference' : 'Selisih';
  String get thisMonth => isEnglish ? 'This month' : 'Bulan ini';
  String get wallet => isEnglish ? 'Wallet' : 'Dompet';
  String get addCategory => isEnglish ? 'Add category' : 'Tambah kategori';
  String get categoryName => isEnglish ? 'Category name' : 'Nama kategori';
  String get archivedLabel => isEnglish ? 'Archived' : 'Diarsipkan';
  String get activeLabel => isEnglish ? 'Active' : 'Aktif';
  String get thisCategoryArchived => isEnglish
      ? 'This category is hidden from new transactions'
      : 'Tidak tampil di pilihan transaksi baru';
  String get editCategory => isEnglish ? 'Edit Category' : 'Ubah Kategori';
  String get restoreCategory =>
      isEnglish ? 'Restore category' : 'Pulihkan kategori';
  String get archiveCategory =>
      isEnglish ? 'Archive category' : 'Arsipkan kategori';
  String get addButton => isEnglish ? 'Add' : 'Tambah';
  String get incomeExpenseCategories => isEnglish
      ? 'Manage income and expense categories.'
      : 'Kelola kategori pemasukan dan pengeluaran.';
  String trendSubtitle(int months, String month) => isEnglish
      ? 'Income vs expense · $months months through $month'
      : 'Pemasukan vs pengeluaran · $months bulan hingga $month';
  String get monthTrend => isEnglish ? 'Monthly Trend' : 'Tren Bulanan';
  String get categoryComposition =>
      isEnglish ? 'Category Breakdown' : 'Komposisi Kategori';
  String get dailyCashFlow => isEnglish ? 'Daily Cash Flow' : 'Arus Kas Harian';
  String get noTrendData => isEnglish ? 'No trend data' : 'Belum ada data tren';
  String trendEmptyMessage(int months) => isEnglish
      ? 'Transactions from the last $months months will appear here as a chart.'
      : 'Transaksi dalam $months bulan terakhir akan tampil sebagai grafik di sini.';
  String get noExpenseData =>
      isEnglish ? 'No expenses yet' : 'Belum ada pengeluaran';
  String get noIncomeData =>
      isEnglish ? 'No income yet' : 'Belum ada pemasukan';
  String get chartEmptyMessage => isEnglish
      ? 'Recorded transactions will appear in this chart.'
      : 'Transaksi yang dicatat akan dirinci di sini.';
  String categoryChartSubtitle(bool isExpense, String month) => isEnglish
      ? '${isExpense ? 'Expenses' : 'Income'} by category · $month'
      : '${isExpense ? 'Pengeluaran' : 'Pemasukan'} per kategori · $month';
  String categoryChartEmptyMessage(bool isExpense) => isEnglish
      ? 'Category ${isExpense ? 'expense' : 'income'} breakdown for this month will appear here.'
      : 'Komposisi kategori ${isExpense ? 'pengeluaran' : 'pemasukan'} bulan ini akan muncul di sini.';
  String get dailyCashFlowSubtitle => isEnglish
      ? 'Income vs expense per day'
      : 'Pemasukan vs pengeluaran per hari';
  String get dailyCashFlowEmptyMessage => isEnglish
      ? 'Daily transactions this month will appear as a cash flow chart.'
      : 'Transaksi harian di bulan ini akan tampil sebagai grafik arus kas.';
  String get noCashFlow =>
      isEnglish ? 'No cash flow data' : 'Belum ada arus kas';
  String get viewHistory => isEnglish ? 'View history' : 'Lihat riwayat';
  String get categoryDetails =>
      isEnglish ? 'Category Details' : 'Rincian Kategori';
  String get noTransactionsForMonth => isEnglish
      ? 'No transactions this month'
      : 'Belum ada transaksi di bulan ini';
  String get previousMonth => isEnglish ? 'Previous month' : 'Bulan sebelumnya';
  String get nextMonth => isEnglish ? 'Next month' : 'Bulan berikutnya';
  String get previousYear => isEnglish ? 'Previous year' : 'Tahun sebelumnya';
  String get nextYear => isEnglish ? 'Next year' : 'Tahun berikutnya';
  String get close => isEnglish ? 'Close' : 'Tutup';
  String get errorLoadingData =>
      isEnglish ? 'Failed to load data' : 'Gagal memuat data';
  String get expenseType => isEnglish ? 'Expense' : 'Pengeluaran';
  String get incomeType => isEnglish ? 'Income' : 'Pemasukan';
  String get historySummaryFiltered => isEnglish
      ? 'Showing {shown} of {total} transactions'
      : 'Menampilkan {shown} dari {total} transaksi';
  String get historySummaryTotal => isEnglish
      ? '{total} transactions recorded'
      : '{total} transaksi tercatat';
  String get selected => isEnglish ? 'Selected' : 'Terpilih';
  String get transactionCount => isEnglish ? 'transactions' : 'transaksi';
  String get historyEmptyMessage => isEnglish
      ? 'Transactions you record will appear here.'
      : 'Transaksi yang kamu catat akan muncul di sini.';
  String get changeOrResetFilters => isEnglish
      ? 'Change or reset filters to see other transactions.'
      : 'Coba ubah atau reset filter untuk melihat transaksi lainnya.';
  String get allMonthsTitle => isEnglish ? 'All months' : 'Semua Bulan';
  String get transactionKindTitle =>
      isEnglish ? 'Transaction type' : 'Jenis Transaksi';
  String get categoryIncomeSuffix => isEnglish ? 'Income' : 'Pemasukan';
  String get amountRequired =>
      isEnglish ? 'Amount is required.' : 'Nominal wajib diisi.';
  String get amountMustBePositive => isEnglish
      ? 'Amount must be greater than 0.'
      : 'Nominal harus lebih dari 0.';
  String get chooseDate => isEnglish ? 'Choose date' : 'Pilih Tanggal';
  String get choose => isEnglish ? 'Choose' : 'Pilih';
  String get noActiveCategoriesSettings => isEnglish
      ? 'No active categories. Add a category in Settings first.'
      : 'Belum ada kategori aktif. Tambahkan kategori di Pengaturan terlebih dahulu.';
  String get transactionChangesSaved => isEnglish
      ? 'Transaction changes saved.'
      : 'Perubahan transaksi disimpan.';
  String get transactionSaved =>
      isEnglish ? 'Transaction saved.' : 'Transaksi berhasil disimpan.';
  String get transactionSaveFailed => isEnglish
      ? 'Could not save transaction. Please try again.'
      : 'Gagal menyimpan transaksi. Silakan coba lagi.';
  String get deleteTransactionQuestion =>
      isEnglish ? 'Delete transaction?' : 'Hapus transaksi?';
  String get deleteTransactionWarning => isEnglish
      ? 'This transaction will be permanently deleted and the main balance will be adjusted automatically.'
      : 'Transaksi ini akan dihapus permanen dan saldo utama akan disesuaikan secara otomatis.';
  String get transactionDeleted =>
      isEnglish ? 'Transaction deleted.' : 'Transaksi dihapus.';
  String get transactionDeleteFailed => isEnglish
      ? 'Could not delete transaction.'
      : 'Gagal menghapus transaksi.';
  String get deleteTransaction =>
      isEnglish ? 'Delete transaction' : 'Hapus transaksi';
  String get saving => isEnglish ? 'Saving...' : 'Menyimpan...';
  String get categoryTypeExpense => isEnglish ? 'expense' : 'pengeluaran';
  String get categoryTypeIncome => isEnglish ? 'income' : 'pemasukan';
  String get noActiveCategoryForType => isEnglish
      ? 'No active {type} categories. Add or restore a category first.'
      : 'Belum ada kategori aktif untuk {type}. Tambahkan atau pulihkan kategori terlebih dahulu.';
  String get openSettings => isEnglish ? 'Open Settings' : 'Buka Pengaturan';
  String get exampleLunch =>
      isEnglish ? 'Example: Lunch' : 'Contoh: Makan siang';
  String get exampleSalary =>
      isEnglish ? 'Example: Monthly salary' : 'Contoh: Gaji bulanan';
  String get recapTitle => isEnglish ? 'Financial Report' : 'Rekap Keuangan';
  String get recapSubtitle => isEnglish
      ? 'Monthly summary and your financial charts'
      : 'Ringkasan bulanan dan grafik keuanganmu';
  String get categoryBreakdownDescription => isEnglish
      ? 'See which categories spend the most or bring in the most income.'
      : 'Lihat kategori mana yang paling banyak menyerap atau memberi pemasukan.';
  String get emptyTransactionsForMonth => isEnglish
      ? 'No transactions in {month}'
      : 'Belum ada transaksi di {month}';
  String get startRecordingTransactions => isEnglish
      ? 'Record income or expenses to fill this month’s report.'
      : 'Mulai catat pemasukan atau pengeluaran agar rekap bulan ini terisi.';
  String get surplus => isEnglish ? 'Surplus' : 'Surplus';
  String get deficit => isEnglish ? 'Deficit' : 'Defisit';
  String get balanced => isEnglish ? 'Balanced' : 'Seimbang';
  String get monthDifference =>
      isEnglish ? 'Monthly difference' : 'Selisih Bulan';
  String get incomeMinusExpense =>
      isEnglish ? 'Income - expense' : 'Pemasukan - pengeluaran';
  String get unchangedZero => isEnglish ? 'Unchanged · Rp 0' : 'Tetap · Rp 0';
  String get newValue => isEnglish ? 'new' : 'baru';
  String get noDataLastMonth =>
      isEnglish ? 'No data last month' : 'Belum ada data bulan lalu';
  String get fromLastMonth => isEnglish ? 'from last month' : 'dari bulan lalu';
  String get monthAbbreviation => isEnglish ? 'mo' : 'bln';
  String get categoriesLabel => isEnglish ? 'categories' : 'kategori';
  String get totalExpense => isEnglish ? 'Total expense' : 'Total Pengeluaran';
  String get totalIncome => isEnglish ? 'Total income' : 'Total Pemasukan';
  String get categoryCount => isEnglish ? 'categories' : 'kategori';
  String get historyForMonth =>
      isEnglish ? 'View history for {month}' : 'Lihat Riwayat {month}';
  String get dailyTransactionsChartEmpty => isEnglish
      ? 'Daily transactions this month will appear as a cash flow chart.'
      : 'Transaksi harian di bulan ini akan tampil sebagai grafik arus kas.';
}
