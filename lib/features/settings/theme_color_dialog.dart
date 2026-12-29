import 'dart:math' as math;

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
  late double _saturation;
  late double _lightness;

  @override
  void initState() {
    super.initState();
    final initial = HSLColor.fromColor(Color(widget.initialSeed));
    _hue = initial.hue;
    _saturation = initial.saturation.clamp(0.2, 1.0);
    _lightness = initial.lightness.clamp(0.28, 0.72);
  }

  Color get _color =>
      HSLColor.fromAHSL(1, _hue, _saturation, _lightness).toColor();

  void _selectColor(Offset position, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final delta = position - center;
    final radius = math.min(size.width, size.height) / 2;
    final hue = (delta.direction * 180 / math.pi + 360) % 360;
    final saturation = (delta.distance / radius).clamp(0.0, 1.0);
    setState(() {
      _hue = hue;
      _saturation = saturation;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return AlertDialog(
      title: Text(strings.custom),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: 220,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                return GestureDetector(
                  key: const ValueKey('theme-color-wheel'),
                  onPanDown: (details) =>
                      _selectColor(details.localPosition, size),
                  onPanUpdate: (details) =>
                      _selectColor(details.localPosition, size),
                  child: CustomPaint(
                    painter: _ColorWheelPainter(
                      hue: _hue,
                      saturation: _saturation,
                    ),
                    child: const SizedBox.expand(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          CircleAvatar(
            radius: 18,
            backgroundColor: _color,
            child: const Icon(
              Icons.palette_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.brightness_6_outlined, color: _color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Slider(
                  key: const ValueKey('theme-lightness-slider'),
                  value: _lightness,
                  min: 0.25,
                  max: 0.75,
                  divisions: 100,
                  label: strings.brightness,
                  activeColor: _color,
                  onChanged: (value) => setState(() => _lightness = value),
                ),
              ),
            ],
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

class _ColorWheelPainter extends CustomPainter {
  const _ColorWheelPainter({required this.hue, required this.saturation});

  final double hue;
  final double saturation;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final bounds = Rect.fromCircle(center: center, radius: radius);
    canvas.save();
    canvas.clipPath(Path()..addOval(bounds));
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const SweepGradient(
          colors: [
            Color(0xFFFF0000),
            Color(0xFFFF00FF),
            Color(0xFF0000FF),
            Color(0xFF00FFFF),
            Color(0xFF00FF00),
            Color(0xFFFFFF00),
            Color(0xFFFF0000),
          ],
        ).createShader(bounds),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          colors: [Colors.white, Color(0x00FFFFFF)],
        ).createShader(bounds),
    );
    canvas.restore();

    final angle = hue * math.pi / 180;
    final marker =
        center + Offset(math.cos(angle), math.sin(angle)) * radius * saturation;
    canvas.drawCircle(marker, 10, Paint()..color = Colors.white);
    canvas.drawCircle(
      marker,
      7,
      Paint()..color = HSLColor.fromAHSL(1, hue, saturation, 0.5).toColor(),
    );
    canvas.drawCircle(
      marker,
      7,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.black.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _ColorWheelPainter oldDelegate) =>
      hue != oldDelegate.hue || saturation != oldDelegate.saturation;
}
