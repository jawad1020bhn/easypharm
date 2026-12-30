// Design tokens for the whole app. Widgets read colours, text styles and radii
// from here (via the BuildContext helpers below), never from literals.
//
// Decisions (design-system orchestrator, section 4; android-design expressive dial):
// - Direction: restrained precision. Pharmacy stock is health-critical and dense,
//   so expression is limited to one hero block and one entrance motion.
// - Dynamic colour: OFF. One fixed seed builds both light and dark schemes.
// - Typeface: platform default (Roboto). A custom font is a brand decision, not
//   a default; it is not bundled yet.
// - Tonal depth: scaffold < container < raised container. Lines are the exception.
// - Shape: 28 hero, 16 card, 12 field, pill for status. No per-screen radii.
// - Numbers always use tabular figures so columns do not jitter.
// - Light and dark themes both ship; the system setting chooses.

import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

const _seed = Color(0xFF0F766E); // deep teal, the only brand colour

abstract final class AppRadius {
  static const hero = BorderRadius.all(Radius.circular(28));
  static const card = BorderRadius.all(Radius.circular(16));
  static const field = BorderRadius.all(Radius.circular(12));
  static const sheet = BorderRadius.vertical(top: Radius.circular(28));
  static const pill = BorderRadius.all(Radius.circular(999));
}

/// Motion tokens. Every animation must read these, and must be skipped when
/// the system asks for reduced motion (see [AppTokens.motionOff]).
abstract final class AppMotion {
  static const short = Duration(milliseconds: 180);
  static const reveal = Duration(milliseconds: 320);
  static const count = Duration(milliseconds: 600);
  static const staggerStep = Duration(milliseconds: 40);
  static const curve = Curves.easeOutCubic;
}

/// Semantic status colours that the core scheme does not provide.
/// Warning = low stock or expiring soon. Danger = expired or destructive.
@immutable
class AlertColors extends ThemeExtension<AlertColors> {
  const AlertColors({
    required this.warningBg,
    required this.warningFg,
    required this.dangerBg,
    required this.dangerFg,
  });

  final Color warningBg;
  final Color warningFg;
  final Color dangerBg;
  final Color dangerFg;

  static const light = AlertColors(
    warningBg: Color(0xFFFEF3C7),
    warningFg: Color(0xFF92400E),
    dangerBg: Color(0xFFFFE4E6),
    dangerFg: Color(0xFF9F1239),
  );

  static const dark = AlertColors(
    warningBg: Color(0xFF4A3A12),
    warningFg: Color(0xFFFDE68A),
    dangerBg: Color(0xFF4C1D2A),
    dangerFg: Color(0xFFFECDD3),
  );

  @override
  AlertColors copyWith({
    Color? warningBg,
    Color? warningFg,
    Color? dangerBg,
    Color? dangerFg,
  }) =>
      AlertColors(
        warningBg: warningBg ?? this.warningBg,
        warningFg: warningFg ?? this.warningFg,
        dangerBg: dangerBg ?? this.dangerBg,
        dangerFg: dangerFg ?? this.dangerFg,
      );

  @override
  AlertColors lerp(ThemeExtension<AlertColors>? other, double t) {
    if (other is! AlertColors) return this;
    return AlertColors(
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningFg: Color.lerp(warningFg, other.warningFg, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      dangerFg: Color.lerp(dangerFg, other.dangerFg, t)!,
    );
  }
}

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: Typography.material2021().englishLike.apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        color: scheme.onSurface,
      ),
    ),
    extensions: [brightness == Brightness.light ? AlertColors.light : AlertColors.dark],
  );
}

/// Shorthand for token access inside widgets.
extension AppTokens on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get type => Theme.of(this).textTheme;
  AlertColors get alerts => Theme.of(this).extension<AlertColors>()!;

  /// True when the user has turned off animations in system settings.
  bool get motionOff => MediaQuery.disableAnimationsOf(this);
}

/// Numbers that are compared or stacked in columns use tabular figures.
extension TabularNumbers on TextStyle {
  TextStyle get tabular => copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
