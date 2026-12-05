import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography tokens using Newsreader for editorial serif headlines and
/// Inter for UI body, labels, inputs, and buttons, with Ethiopic fallback.
abstract final class AppTextStyles {
  static const List<String> _ethiopicFallback = <String>[
    'Noto Sans Ethiopic',
    'Abyssinica SIL',
  ];

  static TextStyle _serif({
    required double fontSize,
    required double height,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double letterSpacing = -0.3,
  }) {
    return GoogleFonts.newsreader(
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    ).copyWith(fontFamilyFallback: _ethiopicFallback);
  }

  static TextStyle _sans({
    required double fontSize,
    required double height,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    ).copyWith(fontFamilyFallback: _ethiopicFallback);
  }

  /// "Efoy" brand wordmark in editorial serif.
  static TextStyle wordmark({Color color = AppColors.onDark}) => _serif(
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w500,
    color: color,
    letterSpacing: -0.4,
  );

  /// "እፎይ" Amharic wordmark with Ethiopic font fallback.
  static TextStyle wordmarkAmharic({Color color = AppColors.onDarkMuted}) =>
      _sans(
        fontSize: 17,
        height: 1.2,
        fontWeight: FontWeight.w400,
        color: color,
      );

  /// Large hero display headline (e.g., Welcome screen).
  static TextStyle display({Color color = AppColors.onDark}) => _serif(
    fontSize: 38,
    height: 1.14,
    fontWeight: FontWeight.w400,
    color: color,
    letterSpacing: -0.6,
  );

  /// Screen title headline (e.g., Login, Register, Home, Appointments).
  static TextStyle headline({Color color = AppColors.ink}) => _serif(
    fontSize: 30,
    height: 1.2,
    fontWeight: FontWeight.w400,
    color: color,
    letterSpacing: -0.4,
  );

  /// Section or card title.
  static TextStyle title({Color color = AppColors.ink}) => _sans(
    fontSize: 18,
    height: 1.35,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: -0.1,
  );

  /// Standard body copy.
  static TextStyle body({Color color = AppColors.ink}) => _sans(
    fontSize: 15,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: color,
  );

  /// Slightly larger supporting body copy.
  static TextStyle bodyLarge({Color color = AppColors.ink}) => _sans(
    fontSize: 16,
    height: 1.48,
    fontWeight: FontWeight.w400,
    color: color,
  );

  /// Field labels, chips, and compact UI labels.
  static TextStyle label({Color color = AppColors.ink}) => _sans(
    fontSize: 14,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: color,
  );

  /// Primary and secondary button text.
  static TextStyle button({Color color = AppColors.onDark}) => _sans(
    fontSize: 16,
    height: 1.25,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 0.1,
  );

  /// Small footer notes, timestamps, and disclaimers.
  static TextStyle caption({Color color = AppColors.mutedText}) => _sans(
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: color,
  );

  /// Builds a Material [TextTheme] mapped from Efoy typography tokens.
  static TextTheme buildTextTheme({required bool isDark}) {
    final primaryColor = isDark ? AppColors.onDark : AppColors.ink;
    final secondaryColor = isDark
        ? AppColors.onDarkMuted
        : AppColors.subtleText;

    return TextTheme(
      displayLarge: display(color: primaryColor),
      displayMedium: wordmark(color: primaryColor),
      headlineLarge: headline(color: primaryColor),
      headlineMedium: headline(color: primaryColor).copyWith(fontSize: 26),
      titleLarge: title(color: primaryColor),
      titleMedium: title(color: primaryColor).copyWith(fontSize: 16),
      bodyLarge: bodyLarge(color: primaryColor),
      bodyMedium: body(color: primaryColor),
      bodySmall: caption(color: secondaryColor),
      labelLarge: button(color: primaryColor),
      labelMedium: label(color: primaryColor),
      labelSmall: caption(color: secondaryColor),
    );
  }
}
