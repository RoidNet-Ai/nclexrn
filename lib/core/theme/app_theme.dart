import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';

/// Clinical teal theme, large bold type, Almarai for Arabic + Latin.
ThemeData appTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppConfig.seed,
    brightness: brightness,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Almarai',
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall
          ?.copyWith(fontSize: 26, fontWeight: FontWeight.w800),
      titleLarge: base.textTheme.titleLarge
          ?.copyWith(fontSize: 22, fontWeight: FontWeight.w800),
      titleMedium: base.textTheme.titleMedium
          ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 17, height: 1.45),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.4),
      labelLarge: base.textTheme.labelLarge
          ?.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        textStyle: const TextStyle(
            fontFamily: 'Almarai', fontSize: 17, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(
            fontFamily: 'Almarai', fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}

/// Programmatic ECG pulse line: the app's lively clinical motif.
class EcgLine extends StatelessWidget {
  const EcgLine({super.key, this.color, this.height = 44});
  final Color? color;
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _EcgPainter(
              color ?? Theme.of(context).colorScheme.primary),
        ),
      );
}

class _EcgPainter extends CustomPainter {
  _EcgPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final y = size.height * 0.55;
    final w = size.width;
    final path = Path()..moveTo(0, y);
    // Two heartbeat complexes across the width.
    for (final start in [0.08, 0.58]) {
      final x = w * start;
      path
        ..lineTo(x, y)
        ..lineTo(x + w * 0.04, y - size.height * 0.18)
        ..lineTo(x + w * 0.07, y + size.height * 0.12)
        ..lineTo(x + w * 0.10, y - size.height * 0.48)
        ..lineTo(x + w * 0.13, y + size.height * 0.28)
        ..lineTo(x + w * 0.16, y)
        ..lineTo(x + w * 0.24, y);
    }
    path.lineTo(w, y);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_EcgPainter old) => old.color != color;
}
