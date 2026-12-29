import 'package:material_ui/material_ui.dart';

class AppStrings {
  const AppStrings(this.isEnglish);

  final bool isEnglish;

  static AppStrings of(BuildContext context) =>
      AppStrings(Localizations.localeOf(context).languageCode == 'en');

  String get appName => 'Keuangan Saya';
  String get home => isEnglish ? 'Home' : 'Beranda';
  String get history => isEnglish ? 'History' : 'Riwayat';
  String get recap => isEnglish ? 'Reports' : 'Rekap';
  String get settings => isEnglish ? 'Settings' : 'Pengaturan';
  String get mainBalance => isEnglish ? 'Main Balance' : 'Saldo Utama';
  String get income => isEnglish ? 'Income' : 'Pemasukan';
  String get expense => isEnglish ? 'Expense' : 'Pengeluaran';
  String get recentTransactions =>
      isEnglish ? 'Recent Transactions' : 'Transaksi Terbaru';
  String get seeAll => isEnglish ? 'See all' : 'Lihat semua';
  String get noTransactions =>
      isEnglish ? 'No transactions yet' : 'Belum ada transaksi';
  String get transactionPrompt => isEnglish
      ? 'Tap Add to record your first income or expense.'
      : 'Tekan tombol Catat untuk menambahkan pemasukan atau pengeluaran pertamamu.';
  String get thisMonthRecap =>
      isEnglish ? 'This Month’s Report' : 'Rekap Bulan Ini';
  String get language => isEnglish ? 'Language' : 'Bahasa';
  String get themeColor => isEnglish ? 'Theme color' : 'Tema warna';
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
  String get amount => isEnglish ? 'Amount' : 'Nominal';
  String get category => isEnglish ? 'Category' : 'Kategori';
  String get date => isEnglish ? 'Date' : 'Tanggal';
  String get noteOptional =>
      isEnglish ? 'Note (optional)' : 'Catatan (opsional)';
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
  String get close => isEnglish ? 'Close' : 'Tutup';
}
