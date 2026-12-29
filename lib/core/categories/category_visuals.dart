import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';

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
  CategoryIconOption(
    key: 'food',
    label: 'Makan',
    icon: Icons.restaurant_rounded,
  ),
  CategoryIconOption(
    key: 'coffee',
    label: 'Kopi',
    icon: Icons.local_cafe_rounded,
  ),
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
  CategoryIconOption(
    key: 'bill',
    label: 'Tagihan',
    icon: Icons.receipt_long_rounded,
  ),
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
  CategoryIconOption(
    key: 'education',
    label: 'Pendidikan',
    icon: Icons.school_rounded,
  ),
  CategoryIconOption(
    key: 'family',
    label: 'Keluarga',
    icon: Icons.family_restroom_rounded,
  ),
  CategoryIconOption(
    key: 'gift',
    label: 'Hadiah',
    icon: Icons.card_giftcard_rounded,
  ),
  CategoryIconOption(
    key: 'salary',
    label: 'Gaji',
    icon: Icons.payments_rounded,
  ),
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
  CategoryIconOption(
    key: 'savings',
    label: 'Tabungan',
    icon: Icons.savings_rounded,
  ),
  CategoryIconOption(
    key: 'travel',
    label: 'Liburan',
    icon: Icons.flight_rounded,
  ),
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
  CategoryIconOption(
    key: 'transfer',
    label: 'Transfer',
    icon: Icons.swap_horiz_rounded,
  ),
  CategoryIconOption(
    key: 'topup',
    label: 'Top Up',
    icon: Icons.add_card_rounded,
  ),
  CategoryIconOption(
    key: 'wallet',
    label: 'Dompet digital',
    icon: Icons.account_balance_wallet_rounded,
  ),
  CategoryIconOption(
    key: 'bank',
    label: 'Bank',
    icon: Icons.account_balance_rounded,
  ),
  CategoryIconOption(
    key: 'qris',
    label: 'QRIS',
    icon: Icons.qr_code_scanner_rounded,
  ),
  CategoryIconOption(
    key: 'atm',
    label: 'Tarik tunai',
    icon: Icons.local_atm_rounded,
  ),
  CategoryIconOption(
    key: 'pulsa',
    label: 'Pulsa',
    icon: Icons.smartphone_rounded,
  ),
  CategoryIconOption(
    key: 'internet',
    label: 'Internet',
    icon: Icons.wifi_rounded,
  ),
  CategoryIconOption(
    key: 'electricity',
    label: 'Listrik',
    icon: Icons.bolt_rounded,
  ),
  CategoryIconOption(
    key: 'water',
    label: 'Air',
    icon: Icons.water_drop_rounded,
  ),
  CategoryIconOption(
    key: 'gas',
    label: 'Gas',
    icon: Icons.local_fire_department_rounded,
  ),
  CategoryIconOption(
    key: 'installment',
    label: 'Cicilan',
    icon: Icons.credit_card_rounded,
  ),
  CategoryIconOption(
    key: 'insurance',
    label: 'Asuransi',
    icon: Icons.health_and_safety_rounded,
  ),
  CategoryIconOption(key: 'tax', label: 'Pajak', icon: Icons.gavel_rounded),
  CategoryIconOption(
    key: 'parking',
    label: 'Parkir',
    icon: Icons.local_parking_rounded,
  ),
  CategoryIconOption(
    key: 'fuel',
    label: 'Bensin',
    icon: Icons.local_gas_station_rounded,
  ),
  CategoryIconOption(key: 'toll', label: 'Tol', icon: Icons.toll_rounded),
  CategoryIconOption(
    key: 'delivery',
    label: 'Kurir',
    icon: Icons.local_shipping_rounded,
  ),
  CategoryIconOption(
    key: 'cashback',
    label: 'Refund',
    icon: Icons.currency_exchange_rounded,
  ),
  CategoryIconOption(key: 'rent', label: 'Sewa', icon: Icons.key_rounded),
  CategoryIconOption(
    key: 'clothing',
    label: 'Pakaian',
    icon: Icons.checkroom_rounded,
  ),
  CategoryIconOption(
    key: 'beauty',
    label: 'Kecantikan',
    icon: Icons.spa_rounded,
  ),
  CategoryIconOption(
    key: 'electronics',
    label: 'Elektronik',
    icon: Icons.devices_rounded,
  ),
  CategoryIconOption(
    key: 'laundry',
    label: 'Laundry',
    icon: Icons.local_laundry_service_rounded,
  ),
  CategoryIconOption(
    key: 'kids',
    label: 'Anak',
    icon: Icons.child_care_rounded,
  ),
  CategoryIconOption(key: 'toys', label: 'Mainan', icon: Icons.toys_rounded),
  CategoryIconOption(
    key: 'books',
    label: 'Buku',
    icon: Icons.menu_book_rounded,
  ),
  CategoryIconOption(
    key: 'music',
    label: 'Musik',
    icon: Icons.music_note_rounded,
  ),
  CategoryIconOption(key: 'movie', label: 'Film', icon: Icons.movie_rounded),
  CategoryIconOption(
    key: 'donation',
    label: 'Donasi',
    icon: Icons.volunteer_activism_rounded,
  ),
  CategoryIconOption(
    key: 'business',
    label: 'Usaha',
    icon: Icons.storefront_rounded,
  ),
  CategoryIconOption(
    key: 'freelance',
    label: 'Freelance',
    icon: Icons.laptop_rounded,
  ),
  CategoryIconOption(
    key: 'dividend',
    label: 'Dividen',
    icon: Icons.paid_rounded,
  ),
  CategoryIconOption(
    key: 'cleaning',
    label: 'Kebersihan',
    icon: Icons.cleaning_services_rounded,
  ),
  CategoryIconOption(
    key: 'kitchen',
    label: 'Dapur',
    icon: Icons.kitchen_rounded,
  ),
  CategoryIconOption(
    key: 'repair',
    label: 'Perbaikan',
    icon: Icons.handyman_rounded,
  ),
  CategoryIconOption(
    key: 'other',
    label: 'Lainnya',
    icon: Icons.category_rounded,
  ),
];

final Map<String, IconData> _iconsByKey = {
  for (final option in categoryIconOptions) option.key: option.icon,
};

IconData categoryIconFor(String key) =>
    _iconsByKey[key] ?? Icons.category_rounded;

const _englishCategoryLabels = <String, String>{
  'food': 'Food',
  'coffee': 'Coffee',
  'transport': 'Transport',
  'shopping': 'Shopping',
  'bill': 'Bills',
  'home': 'Home',
  'health': 'Health',
  'entertainment': 'Entertainment',
  'education': 'Education',
  'family': 'Family',
  'gift': 'Gifts',
  'salary': 'Salary',
  'bonus': 'Bonus',
  'investment': 'Investments',
  'savings': 'Savings',
  'travel': 'Travel',
  'fitness': 'Fitness',
  'pets': 'Pets',
  'subscription': 'Subscriptions',
  'transfer': 'Transfer',
  'topup': 'Top Up',
  'wallet': 'Digital wallet',
  'bank': 'Bank',
  'qris': 'QRIS',
  'atm': 'Cash withdrawal',
  'pulsa': 'Mobile credit',
  'internet': 'Internet',
  'electricity': 'Electricity',
  'water': 'Water',
  'gas': 'Gas',
  'installment': 'Installments',
  'insurance': 'Insurance',
  'tax': 'Tax',
  'parking': 'Parking',
  'fuel': 'Fuel',
  'toll': 'Toll',
  'delivery': 'Delivery',
  'cashback': 'Refund',
  'rent': 'Rent',
  'clothing': 'Clothing',
  'beauty': 'Beauty',
  'electronics': 'Electronics',
  'laundry': 'Laundry',
  'kids': 'Kids',
  'toys': 'Toys',
  'books': 'Books',
  'music': 'Music',
  'movie': 'Movies',
  'donation': 'Donations',
  'business': 'Business',
  'freelance': 'Freelance',
  'dividend': 'Dividends',
  'cleaning': 'Cleaning',
  'kitchen': 'Kitchen',
  'repair': 'Repairs',
  'other': 'Other',
};

String categoryOptionLabel(CategoryIconOption option, AppStrings strings) =>
    strings.isEnglish
    ? _englishCategoryLabels[option.key] ?? option.label
    : option.label;

/// Translate only untouched built-in names; custom category names stay intact.
String categoryDisplayName(String name, String iconKey, AppStrings strings) {
  final option = categoryIconOptions.where((item) => item.key == iconKey);
  if (option.isEmpty || option.first.label != name) return name;
  return categoryOptionLabel(option.first, strings);
}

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
