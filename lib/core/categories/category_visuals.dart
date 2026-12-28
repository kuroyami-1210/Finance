import 'package:material_ui/material_ui.dart';

/// Pilihan ikon untuk kategori.
class CategoryIconOption {
  const CategoryIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}

const categoryIconOptions = <CategoryIconOption>[
  CategoryIconOption(key: 'food', label: 'Makan', icon: Icons.restaurant_rounded),
  CategoryIconOption(key: 'coffee', label: 'Kopi', icon: Icons.local_cafe_rounded),
  CategoryIconOption(
    key: 'transport',
    label: 'Transportasi',
    icon: Icons.directions_car_rounded,
  ),
  CategoryIconOption(
    key: 'shopping',
    label: 'Belanja',
    icon: Icons.shopping_bag_rounded,
  ),
  CategoryIconOption(key: 'bill', label: 'Tagihan', icon: Icons.receipt_long_rounded),
  CategoryIconOption(key: 'home', label: 'Rumah', icon: Icons.home_rounded),
  CategoryIconOption(
    key: 'health',
    label: 'Kesehatan',
    icon: Icons.medical_services_rounded,
  ),
  CategoryIconOption(
    key: 'entertainment',
    label: 'Hiburan',
    icon: Icons.sports_esports_rounded,
  ),
  CategoryIconOption(key: 'education', label: 'Pendidikan', icon: Icons.school_rounded),
  CategoryIconOption(
    key: 'family',
    label: 'Keluarga',
    icon: Icons.family_restroom_rounded,
  ),
  CategoryIconOption(key: 'gift', label: 'Hadiah', icon: Icons.card_giftcard_rounded),
  CategoryIconOption(key: 'salary', label: 'Gaji', icon: Icons.payments_rounded),
  CategoryIconOption(
    key: 'bonus',
    label: 'Bonus',
    icon: Icons.workspace_premium_rounded,
  ),
  CategoryIconOption(
    key: 'investment',
    label: 'Investasi',
    icon: Icons.trending_up_rounded,
  ),
  CategoryIconOption(key: 'savings', label: 'Tabungan', icon: Icons.savings_rounded),
  CategoryIconOption(key: 'travel', label: 'Liburan', icon: Icons.flight_rounded),
  CategoryIconOption(
    key: 'fitness',
    label: 'Olahraga',
    icon: Icons.fitness_center_rounded,
  ),
  CategoryIconOption(key: 'pets', label: 'Hewan', icon: Icons.pets_rounded),
  CategoryIconOption(
    key: 'subscription',
    label: 'Langganan',
    icon: Icons.subscriptions_rounded,
  ),
  CategoryIconOption(key: 'other', label: 'Lainnya', icon: Icons.category_rounded),
];

final Map<String, IconData> _iconsByKey = {
  for (final option in categoryIconOptions) option.key: option.icon,
};

IconData categoryIconFor(String key) =>
    _iconsByKey[key] ?? Icons.category_rounded;

/// Palet warna yang bisa dipilih untuk kategori.
const categoryColorPalette = <int>[
  0xFFEF4444,
  0xFFF97316,
  0xFFF59E0B,
  0xFF84CC16,
  0xFF22C55E,
  0xFF10B981,
  0xFF14B8A6,
  0xFF06B6D4,
  0xFF3B82F6,
  0xFF6366F1,
  0xFF8B5CF6,
  0xFFD946EF,
  0xFFEC4899,
  0xFF64748B,
];
