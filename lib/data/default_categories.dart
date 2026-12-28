import '../domain/transaction_type.dart';

/// Data kategori bawaan yang ditanam saat database pertama kali dibuat.
class DefaultCategory {
  const DefaultCategory({
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorValue,
    required this.sortOrder,
  });

  final String name;
  final TransactionType type;
  final String iconKey;
  final int colorValue;
  final int sortOrder;
}

const defaultCategories = <DefaultCategory>[
  // Pengeluaran
  DefaultCategory(
    name: 'Makan',
    type: TransactionType.expense,
    iconKey: 'food',
    colorValue: 0xFFF97316,
    sortOrder: 0,
  ),
  DefaultCategory(
    name: 'Transportasi',
    type: TransactionType.expense,
    iconKey: 'transport',
    colorValue: 0xFF3B82F6,
    sortOrder: 1,
  ),
  DefaultCategory(
    name: 'Belanja',
    type: TransactionType.expense,
    iconKey: 'shopping',
    colorValue: 0xFF8B5CF6,
    sortOrder: 2,
  ),
  DefaultCategory(
    name: 'Tagihan',
    type: TransactionType.expense,
    iconKey: 'bill',
    colorValue: 0xFFF59E0B,
    sortOrder: 3,
  ),
  DefaultCategory(
    name: 'Kesehatan',
    type: TransactionType.expense,
    iconKey: 'health',
    colorValue: 0xFFEC4899,
    sortOrder: 4,
  ),
  DefaultCategory(
    name: 'Hiburan',
    type: TransactionType.expense,
    iconKey: 'entertainment',
    colorValue: 0xFF06B6D4,
    sortOrder: 5,
  ),
  DefaultCategory(
    name: 'Pendidikan',
    type: TransactionType.expense,
    iconKey: 'education',
    colorValue: 0xFF6366F1,
    sortOrder: 6,
  ),
  DefaultCategory(
    name: 'Lainnya',
    type: TransactionType.expense,
    iconKey: 'other',
    colorValue: 0xFF64748B,
    sortOrder: 7,
  ),

  // Pemasukan
  DefaultCategory(
    name: 'Gaji',
    type: TransactionType.income,
    iconKey: 'salary',
    colorValue: 0xFF10B981,
    sortOrder: 0,
  ),
  DefaultCategory(
    name: 'Bonus',
    type: TransactionType.income,
    iconKey: 'bonus',
    colorValue: 0xFF14B8A6,
    sortOrder: 1,
  ),
  DefaultCategory(
    name: 'Investasi',
    type: TransactionType.income,
    iconKey: 'investment',
    colorValue: 0xFF84CC16,
    sortOrder: 2,
  ),
  DefaultCategory(
    name: 'Lainnya',
    type: TransactionType.income,
    iconKey: 'other',
    colorValue: 0xFF64748B,
    sortOrder: 3,
  ),
];
