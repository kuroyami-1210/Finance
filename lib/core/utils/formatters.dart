import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final NumberFormat _decimal = NumberFormat.decimalPattern('id_ID');

String _twoDigits(int value) => value.toString().padLeft(2, '0');

String _formatFixedTrimmed(double value, int maxDecimals) {
  final fixed = value.toStringAsFixed(maxDecimals);
  final parts = fixed.split('.');
  if (parts.length == 1) return parts[0];
  var decimals = parts[1];
  while (decimals.endsWith('0')) {
    decimals = decimals.substring(0, decimals.length - 1);
  }
  return decimals.isEmpty ? parts[0] : '${parts[0]},$decimals';
}

/// Format angka ribuan, contoh: `1250000` menjadi `1.250.000`.
String formatThousands(int value) => _decimal.format(value);

/// Format rupiah lengkap, contoh: `-Rp 12.500`.
String formatRupiah(int amount) {
  final sign = amount < 0 ? '-' : '';
  return '${sign}Rp ${_decimal.format(amount.abs())}';
}

/// Format rupiah dengan tanda eksplisit, contoh: `+Rp 50.000`, `-Rp 10.000`.
String formatSignedRupiah(int amount) {
  if (amount == 0) return 'Rp 0';
  final sign = amount > 0 ? '+' : '-';
  return '$sign${formatRupiah(amount.abs())}';
}

/// Format angka pendek untuk label grafik, contoh: `1,5 jt`, `250 rb`.
String formatCompactNumber(num value) {
  final negative = value < 0;
  final absolute = value.abs();
  final String text;
  if (absolute >= 1e12) {
    text = '${_formatFixedTrimmed(absolute / 1e12, 1)} T';
  } else if (absolute >= 1e9) {
    text = '${_formatFixedTrimmed(absolute / 1e9, 1)} M';
  } else if (absolute >= 1e6) {
    text = '${_formatFixedTrimmed(absolute / 1e6, 1)} jt';
  } else if (absolute >= 1e3) {
    text = '${_formatFixedTrimmed(absolute / 1e3, 1)} rb';
  } else {
    text = absolute.round().toString();
  }
  return negative ? '-$text' : text;
}

/// Format porsi (0.0 - 1.0) menjadi persentase, contoh: `32,5%`.
String formatSharePercent(double share) =>
    '${_formatFixedTrimmed(share * 100, 1)}%';

/// Format persentase perubahan bertanda, contoh: `+12,5%`, `-4%`, `0%`.
String formatSignedPercent(double percent) {
  final sign = percent > 0
      ? '+'
      : percent < 0
      ? '-'
      : '';
  return '$sign${_formatFixedTrimmed(percent.abs(), 1)}%';
}

/// Membaca kembali nominal dari teks yang sudah diformat.
int parseRupiahInput(String text) {
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return 0;
  return int.tryParse(digits) ?? 0;
}

String get _dateLocale => Intl.defaultLocale ?? 'id';
bool get _isEnglishDateLocale => _dateLocale.startsWith('en');

const _monthNamesId = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];
const _monthNamesEn = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const _shortMonthNamesId = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];
const _shortMonthNamesEn = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const _dayNamesId = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
const _dayNamesEn = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// Nama bulan dan tahun, contoh: `Desember 2026`.
String formatMonthYear(DateTime month) =>
    '${(_isEnglishDateLocale ? _monthNamesEn : _monthNamesId)[month.month - 1]} ${month.year}';

/// Nama bulan singkat, contoh: `Des`.
String formatShortMonthName(DateTime month) => (_isEnglishDateLocale
    ? _shortMonthNamesEn
    : _shortMonthNamesId)[month.month - 1];

/// Nama hari dan tanggal lengkap, contoh: `Senin, 28 Desember 2026`.
String formatFullDate(DateTime date) =>
    '${(_isEnglishDateLocale ? _dayNamesEn : _dayNamesId)[date.weekday - 1]}, ${date.day} ${(_isEnglishDateLocale ? _monthNamesEn : _monthNamesId)[date.month - 1]} ${date.year}';

/// Tanggal singkat, contoh: `28 Des 2026`.
String formatShortDate(DateTime date) =>
    '${date.day} ${(_isEnglishDateLocale ? _shortMonthNamesEn : _shortMonthNamesId)[date.month - 1]} ${date.year}';

/// Tanggal singkat tanpa tahun, contoh: `28 Des`.
String formatDayMonth(DateTime date) =>
    '${date.day} ${(_isEnglishDateLocale ? _shortMonthNamesEn : _shortMonthNamesId)[date.month - 1]}';

/// Judul kelompok tanggal pada riwayat transaksi.
String formatDateGroupTitle(String dayKey, {DateTime? today}) {
  final now = today ?? DateTime.now();
  final todayKey =
      '${now.year}-${_twoDigits(now.month)}-${_twoDigits(now.day)}';
  final yesterday = now.subtract(const Duration(days: 1));
  final yesterdayKey =
      '${yesterday.year}-${_twoDigits(yesterday.month)}-${_twoDigits(yesterday.day)}';
  if (dayKey == todayKey) {
    return _dateLocale.startsWith('en') ? 'Today' : 'Hari ini';
  }
  if (dayKey == yesterdayKey) {
    return _dateLocale.startsWith('en') ? 'Yesterday' : 'Kemarin';
  }
  final parsed = DateTime.tryParse(dayKey);
  if (parsed == null) return dayKey;
  return formatFullDate(parsed);
}

/// Memformat input nominal agar selalu menampilkan pemisah ribuan.
class RupiahInputFormatter extends TextInputFormatter {
  const RupiahInputFormatter({this.maxDigits = 15});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > maxDigits) {
      digits = digits.substring(0, maxDigits);
    }
    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }
    digits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final formatted = formatThousands(int.parse(digits));
    // Hitung digit di kanan kursor agar perubahan titik ribuan tidak
    // memindahkan kursor ke akhir saat mengoreksi angka di tengah.
    int mapOffset(int offset) {
      if (offset < 0 || offset >= newValue.text.length) return formatted.length;
      var remaining = newValue.text
          .substring(offset)
          .replaceAll(RegExp(r'[^0-9]'), '')
          .length;
      var position = formatted.length;
      while (position > 0 && remaining > 0) {
        position--;
        if (formatted[position] != '.') remaining--;
      }
      if (position > 0 &&
          formatted[position - 1] == '.' &&
          (offset == 0 || newValue.text[offset - 1] != '.')) {
        position--;
      }
      return position;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection(
        baseOffset: mapOffset(newValue.selection.baseOffset),
        extentOffset: mapOffset(newValue.selection.extentOffset),
      ),
    );
  }
}
