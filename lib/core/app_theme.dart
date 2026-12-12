import 'package:flutter/material.dart';

/// The app's fixed palette. The app is light-only.
abstract final class AppColors {
  static const primary = Color(0xFF0E7A5F);
  static const primaryLight = Color(0xFF169070);
  static const primaryDark = Color(0xFF0A5845);
  static const ink = Color(0xFF13302A);
  static const muted = Color(0xFF5F726C);
  static const mint = Color(0xFFE3F3EC);
  static const mintStrong = Color(0xFFBFE2D4);
  static const surfaceTint = Color(0xFFF5FAF8);
  static const background = Color(0xFFF0F7F4);
  static const backgroundTop = Color(0xFFE3F2EC);
  static const border = Color(0xFFDCE7E2);
  static const fieldBorder = Color(0xFFCFDCD6);
  static const fieldFill = Color(0xFFF2FAF6);
  static const track = Color(0xFFE2EAE7);
  static const bubble = Color(0xFFEAF0EE);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.mint,
    onPrimaryContainer: AppColors.primaryDark,
    secondaryContainer: AppColors.mint,
    onSecondaryContainer: AppColors.primaryDark,
    surface: Colors.white,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.muted,
    outlineVariant: AppColors.border,
  );
  final base = ThemeData(colorScheme: scheme);
  final fieldShape = OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: const BorderSide(color: AppColors.mintStrong),
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    cardTheme: CardThemeData(
      elevation: 6,
      shadowColor: AppColors.primary.withValues(alpha: 0.10),
      surfaceTintColor: Colors.transparent,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: fieldShape,
      enabledBorder: fieldShape,
      focusedBorder: fieldShape.copyWith(
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
      errorBorder: fieldShape.copyWith(
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: fieldShape.copyWith(
        borderSide: BorderSide(color: scheme.error, width: 1.6),
      ),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 8,
      activeTrackColor: AppColors.primary,
      inactiveTrackColor: AppColors.track,
      thumbColor: AppColors.primary,
      overlayColor: AppColors.primary.withValues(alpha: 0.12),
      thumbShape: const RingThumbShape(),
      trackShape: const RoundedRectSliderTrackShape(),
      tickMarkShape: SliderTickMarkShape.noTickMark,
      showValueIndicator: ShowValueIndicator.alwaysVisible,
      valueIndicatorShape: const RectangularSliderValueIndicatorShape(),
      valueIndicatorColor: AppColors.primary,
      valueIndicatorTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : Colors.white,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.ink,
        ),
        side: const WidgetStatePropertyAll(
          BorderSide(color: AppColors.fieldBorder),
        ),
        textStyle: WidgetStatePropertyAll(
          base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
  );
}

/// A slider thumb with a white ring and a soft shadow.
class RingThumbShape extends SliderComponentShape {
  const RingThumbShape({this.radius = 13});

  final double radius;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      Size.fromRadius(radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    final outer = radius + activationAnimation.value * 2;
    canvas.drawShadow(
      Path()..addOval(Rect.fromCircle(center: center, radius: outer)),
      Colors.black,
      3,
      true,
    );
    canvas.drawCircle(center, outer, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      outer - 3.5,
      Paint()..color = sliderTheme.thumbColor ?? AppColors.primary,
    );
  }
}
