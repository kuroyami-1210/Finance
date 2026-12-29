import 'package:material_ui/material_ui.dart';

import '../../domain/finance_calculations.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Hasil pemilihan bulan. [month] bernilai `null` jika pengguna memilih
/// "Semua Bulan" (hanya tersedia jika [allowClear] aktif).
class MonthPickerResult {
  const MonthPickerResult(this.month);

  final DateTime? month;
}

/// Menampilkan dialog pemilih bulan dan tahun.
Future<MonthPickerResult?> showMonthPicker(
  BuildContext context, {
  required DateTime initialMonth,
  DateTime? lastMonth,
  DateTime? firstMonth,
  bool allowClear = false,
  String? clearLabel,
  DateTime? selectedMonth,
}) {
  final strings = AppStrings.of(context);
  return showDialog<MonthPickerResult>(
    context: context,
    builder: (_) => _MonthPickerDialog(
      initialMonth: monthStart(initialMonth),
      selectedMonth: selectedMonth == null ? null : monthStart(selectedMonth),
      firstMonth: monthStart(firstMonth ?? DateTime(2000, 1)),
      lastMonth: monthStart(lastMonth ?? DateTime(2100, 12)),
      allowClear: allowClear,
      clearLabel: clearLabel ?? strings.allMonths,
    ),
  );
}

/// Pemilih bulan dengan tombol sebelumnya/berikutnya.
class MonthSelector extends StatelessWidget {
  const MonthSelector({
    super.key,
    required this.month,
    required this.onPrevious,
    required this.onTapMonth,
    this.onNext,
  });

  final DateTime month;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onTapMonth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('month-prev'),
            tooltip: strings.previousMonth,
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left_rounded),
            color: AppColors.textPrimary,
          ),
          Expanded(
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const ValueKey('month-label'),
                onTap: onTapMonth,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          formatMonthYear(month),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            key: const ValueKey('month-next'),
            tooltip: strings.nextMonth,
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right_rounded),
            color: AppColors.textPrimary,
          ),
        ],
      ),
    );
  }
}

class _MonthPickerDialog extends StatefulWidget {
  const _MonthPickerDialog({
    required this.initialMonth,
    required this.selectedMonth,
    required this.firstMonth,
    required this.lastMonth,
    required this.allowClear,
    required this.clearLabel,
  });

  final DateTime initialMonth;
  final DateTime? selectedMonth;
  final DateTime firstMonth;
  final DateTime lastMonth;
  final bool allowClear;
  final String clearLabel;

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  late int _year;

  @override
  void initState() {
    super.initState();
    _year = widget.initialMonth.year.clamp(
      widget.firstMonth.year,
      widget.lastMonth.year,
    );
  }

  bool get _canGoPrevious => _year > widget.firstMonth.year;

  bool get _canGoNext => _year < widget.lastMonth.year;

  bool _isDisabled(int month) {
    final candidate = DateTime(_year, month);
    return candidate.isBefore(monthStart(widget.firstMonth)) ||
        candidate.isAfter(monthStart(widget.lastMonth));
  }

  bool _isSelected(int month) {
    final selected = widget.selectedMonth;
    return selected != null &&
        selected.year == _year &&
        selected.month == month;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.isEnglish ? 'Select month' : 'Pilih Bulan',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: strings.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('picker-prev-year'),
                    tooltip: strings.previousYear,
                    onPressed: _canGoPrevious
                        ? () => setState(() => _year--)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text(
                      '$_year',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 17,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('picker-next-year'),
                    tooltip: strings.nextYear,
                    onPressed: _canGoNext
                        ? () => setState(() => _year++)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.15,
                children: [
                  for (var month = 1; month <= 12; month++)
                    _MonthCell(
                      key: ValueKey('month-$month'),
                      label: _monthName(month, strings.isEnglish),
                      selected: _isSelected(month),
                      enabled: !_isDisabled(month),
                      onTap: () =>
                          Navigator.of(context)
                              .pop(MonthPickerResult(DateTime(_year, month))),
                    ),
                ],
              ),
              if (widget.allowClear) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () =>
                        Navigator.of(context)
                            .pop(const MonthPickerResult(null)),
                    child: Text(widget.clearLabel),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _monthName(int month, bool isEnglish) {
    const names = [
      ['January', 'Januari'],
      ['February', 'Februari'],
      ['March', 'Maret'],
      ['April', 'April'],
      ['May', 'Mei'],
      ['June', 'Juni'],
      ['July', 'Juli'],
      ['August', 'Agustus'],
      ['September', 'September'],
      ['October', 'Oktober'],
      ['November', 'November'],
      ['December', 'Desember'],
    ];
    return names[month - 1][isEnglish ? 0 : 1];
  }
}

class _MonthCell extends StatelessWidget {
  const _MonthCell({
    super.key,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = selected
        ? AppColors.primary
        : enabled
        ? AppColors.chipBackground
        : AppColors.chipBackground.withValues(alpha: 0.45);
    final textColor = selected
        ? Colors.white
        : enabled
        ? AppColors.textPrimary
        : const Color(0xFFB5C0BB);

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: selected
                  ? FontWeight.w700
                  : enabled
                  ? FontWeight.w600
                  : FontWeight.w400,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
