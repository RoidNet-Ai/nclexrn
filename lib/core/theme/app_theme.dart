import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';

/// Clinical nursing identity: clean white, medical teal-green, warm coral
/// pulse, soft very-rounded cards and pill buttons. Deliberately unlike a
/// generic question-list template: patient rounds, vitals and ECG motif.
ThemeData appTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppConfig.seed,
    brightness: brightness,
  ).copyWith(
    primary: dark ? const Color(0xFF5FD3C6) : AppConfig.seed,
    onPrimary: dark ? AppConfig.ink : Colors.white,
    secondary: AppConfig.accent,
    onSecondary: Colors.white,
    tertiary: AppConfig.deep,
    surface: dark ? const Color(0xFF0C2426) : Colors.white,
    onSurface: dark ? const Color(0xFFEAF6F5) : AppConfig.ink,
    surfaceContainerLowest: dark ? const Color(0xFF0C2426) : Colors.white,
    surfaceContainerLow: dark ? const Color(0xFF123336) : AppConfig.mint,
    primaryContainer: dark ? const Color(0xFF14524F) : const Color(0xFFD9F2EE),
    onPrimaryContainer: dark ? const Color(0xFFEAF6F5) : AppConfig.deep,
    secondaryContainer: dark ? const Color(0xFF5A2E28) : const Color(0xFFFFE3DD),
    onSecondaryContainer: dark ? const Color(0xFFFFE3DD) : const Color(0xFF8A3324),
    outlineVariant: dark ? const Color(0xFF2A4A4D) : const Color(0xFFCFE8E4),
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Almarai',
    fontFamilyFallback: const ['BalooBhaijaan2'],
    scaffoldBackgroundColor: dark ? const Color(0xFF081B1D) : const Color(0xFFFBFEFE),
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: base.scaffoldBackgroundColor,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Almarai',
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
      ),
    ),
    textTheme: base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall
          ?.copyWith(fontSize: 28, fontWeight: FontWeight.w800, height: 1.25),
      titleLarge: base.textTheme.titleLarge
          ?.copyWith(fontSize: 23, fontWeight: FontWeight.w800, height: 1.3),
      titleMedium: base.textTheme.titleMedium
          ?.copyWith(fontSize: 19, fontWeight: FontWeight.w800, height: 1.35),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 17, height: 1.5),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.45),
      labelLarge: base.textTheme.labelLarge
          ?.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(32),
        side: BorderSide(color: scheme.outlineVariant, width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      side: BorderSide(color: scheme.outlineVariant),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(58),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        textStyle: const TextStyle(
            fontFamily: 'Almarai', fontSize: 17, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        foregroundColor: scheme.primary,
        side: BorderSide(color: scheme.primary, width: 1.6),
        textStyle: const TextStyle(
            fontFamily: 'Almarai', fontSize: 16, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    ),
  );
}

/// Original programmatic clinical badge: layered soft blobs, a heart with a
/// coral ECG pulse and a small medical cross. No copied artwork.
class ClinicalBadge extends StatelessWidget {
  const ClinicalBadge({super.key, this.size = 150, this.icon});
  final double size;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(size * 0.48),
                topRight: Radius.circular(size * 0.36),
                bottomLeft: Radius.circular(size * 0.36),
                bottomRight: Radius.circular(size * 0.52),
              ),
            ),
          ),
          PositionedDirectional(
            end: size * 0.08,
            top: size * 0.08,
            child: Container(
              width: size * 0.30,
              height: size * 0.30,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Icon(icon ?? Icons.favorite,
              size: size * 0.46, color: scheme.primary),
          Positioned(
            bottom: size * 0.20,
            left: size * 0.18,
            right: size * 0.18,
            child: EcgLine(color: AppConfig.accent, height: size * 0.22),
          ),
          PositionedDirectional(
            start: size * 0.10,
            top: size * 0.10,
            child: Container(
              padding: EdgeInsets.all(size * 0.045),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add,
                  size: size * 0.16, color: AppConfig.accent),
            ),
          ),
        ],
      ),
    );
  }
}

/// Programmatic ECG pulse line with a coral endpoint: the clinical motif.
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
    canvas.drawCircle(
      Offset(w - 4, y),
      5,
      Paint()..color = AppConfig.accent,
    );
  }

  @override
  bool shouldRepaint(_EcgPainter old) => old.color != color;
}
