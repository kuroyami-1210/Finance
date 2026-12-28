import 'package:material_ui/material_ui.dart';

import '../categories/category_visuals.dart';
import '../theme/app_theme.dart';

/// Lingkaran ikon berwarna milik sebuah kategori.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.iconKey,
    required this.colorValue,
    this.size = 42,
    this.iconSize,
    this.archived = false,
  });

  final String iconKey;
  final int colorValue;
  final double size;
  final double? iconSize;
  final bool archived;

  @override
  Widget build(BuildContext context) {
    final color = archived ? AppColors.textSecondary : Color(colorValue);
    final background = archived
        ? AppColors.chipBackground
        : Color(colorValue).withValues(alpha: 0.14);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Icon(
        categoryIconFor(iconKey),
        size: iconSize ?? size * 0.5,
        color: color,
      ),
    );
  }
}
