import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';

class ThemeColorDialog extends StatefulWidget {
  const ThemeColorDialog({super.key, required this.initialSeed});

  final int initialSeed;

  @override
  State<ThemeColorDialog> createState() => _ThemeColorDialogState();
}

class _ThemeColorDialogState extends State<ThemeColorDialog> {
  late double _hue;

  @override
  void initState() {
    super.initState();
    _hue = HSLColor.fromColor(Color(widget.initialSeed)).hue;
  }

  Color get _color => HSLColor.fromAHSL(1, _hue, 0.68, 0.42).toColor();

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return AlertDialog(
      title: Text(strings.custom),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: _color,
            child: const Icon(Icons.palette_rounded, color: Colors.white),
          ),
          const SizedBox(height: 18),
          Slider(
            key: const ValueKey('theme-hue-slider'),
            value: _hue,
            max: 360,
            divisions: 360,
            activeColor: _color,
            onChanged: (value) => setState(() => _hue = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        FilledButton(
          key: const ValueKey('theme-custom-save'),
          onPressed: () => Navigator.of(context).pop(_color.toARGB32()),
          child: Text(strings.saveChanges),
        ),
      ],
    );
  }
}
