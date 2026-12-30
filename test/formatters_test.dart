import 'package:finance_application/core/utils/formatters.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('format rupiah', () {
    test('formatRupiah memakai pemisah ribuan', () {
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(1250000), 'Rp 1.250.000');
      expect(formatRupiah(-12500), '-Rp 12.500');
    });

    test('formatSignedRupiah menampilkan tanda eksplisit', () {
      expect(formatSignedRupiah(50000), '+Rp 50.000');
      expect(formatSignedRupiah(-50000), '-Rp 50.000');
      expect(formatSignedRupiah(0), 'Rp 0');
    });

    test('formatThousands', () {
      expect(formatThousands(0), '0');
      expect(formatThousands(1250000), '1.250.000');
    });

    test('parseRupiahInput mengambil angka dari teks terformat', () {
      expect(parseRupiahInput('Rp 1.250.000'), 1250000);
      expect(parseRupiahInput('50.000'), 50000);
      expect(parseRupiahInput(''), 0);
      expect(parseRupiahInput('tidak ada angka'), 0);
    });
  });

  group('format ringkas dan persentase', () {
    test('formatCompactNumber', () {
      expect(formatCompactNumber(0), '0');
      expect(formatCompactNumber(950), '950');
      expect(formatCompactNumber(1000), '1 rb');
      expect(formatCompactNumber(1500), '1,5 rb');
      expect(formatCompactNumber(250000), '250 rb');
      expect(formatCompactNumber(1500000), '1,5 jt');
      expect(formatCompactNumber(2000000000), '2 M');
      expect(formatCompactNumber(1500000000000), '1,5 T');
      expect(formatCompactNumber(-2500), '-2,5 rb');
    });

    test('formatSharePercent dan formatSignedPercent', () {
      expect(formatSharePercent(0), '0%');
      expect(formatSharePercent(1), '100%');
      expect(formatSharePercent(0.325), '32,5%');
      expect(formatSharePercent(1 / 3), '33,3%');
      expect(formatSignedPercent(12.5), '+12,5%');
      expect(formatSignedPercent(-4), '-4%');
      expect(formatSignedPercent(0), '0%');
    });
  });

  group('format tanggal Indonesia', () {
    test('nama bulan, hari, dan tanggal', () {
      expect(formatMonthYear(DateTime(2026, 12, 1)), 'Desember 2026');
      expect(formatShortMonthName(DateTime(2026, 8)), 'Agu');
      expect(formatFullDate(DateTime(2026, 12, 28)), 'Senin, 28 Desember 2026');
      expect(formatShortDate(DateTime(2026, 12, 28)), '28 Des 2026');
      expect(formatDayMonth(DateTime(2026, 12, 28)), '28 Des');
    });

    test('judul kelompok tanggal', () {
      final today = DateTime(2026, 12, 28, 15, 30);
      expect(formatDateGroupTitle('2026-12-28', today: today), 'Hari ini');
      expect(formatDateGroupTitle('2026-12-27', today: today), 'Kemarin');
      expect(
        formatDateGroupTitle('2026-12-25', today: today),
        'Jumat, 25 Desember 2026',
      );
    });
  });

  group('RupiahInputFormatter', () {
    const formatter = RupiahInputFormatter();

    TextEditingValue format(String text) {
      return formatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );
    }

    test('memformat angka menjadi pemisah ribuan', () {
      expect(format('1250000').text, '1.250.000');
      expect(
        format('1250000').selection,
        const TextSelection.collapsed(offset: 9),
      );
      expect(format('50000').text, '50.000');
      expect(format('0').text, '0');
    });

    test('mengabaikan karakter non-angka dan nol di depan', () {
      expect(format('12a3').text, '123');
      expect(format('abc').text, '');
      expect(format('').text, '');
      expect(format('0005').text, '5');
      expect(format('000').text, '0');
    });

    test('kursor mengikuti digit yang diedit di tengah nominal', () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(text: '12.000'),
        const TextEditingValue(
          text: '152.000',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );
      expect(result.text, '152.000');
      expect(result.selection.baseOffset, 2);

      final regrouped = formatter.formatEditUpdate(
        result,
        const TextEditingValue(
          text: '1552.000',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      expect(regrouped.text, '1.552.000');
      expect(regrouped.selection.baseOffset, 4);
    });

    test('membatasi jumlah digit', () {
      const limited = RupiahInputFormatter(maxDigits: 5);
      final result = limited.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '1234567',
          selection: TextSelection.collapsed(offset: 7),
        ),
      );
      expect(result.text, '12.345');
    });
  });
}
