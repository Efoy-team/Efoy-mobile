import 'package:flutter/material.dart';

/// Semantic color tokens derived from the Efoy patient app designs.
abstract final class AppColors {
  /// Primary brand accent for primary CTAs, links, and active states.
  static const Color brandBrown = Color(0xFF8B5A3C);

  /// Warm deep charcoal-brown used on Welcome and Zemede conversation screens.
  static const Color darkSurface = Color(0xFF2B2621);

  /// Slightly deeper dark surface used for dark cards on light screens.
  static const Color darkCardSurface = Color(0xFF1F1B17);

  /// Default light screen background.
  static const Color lightSurface = Color(0xFFFFFFFF);

  /// Warm cream surface for cards, chat bubbles, and input fills.
  static const Color cream = Color(0xFFF3F1EB);

  /// Subtle warm gray for secondary sections and containers.
  static const Color softGray = Color(0xFFF4F2EF);

  /// Warm beige fill for avatar initial circles.
  static const Color avatarFill = Color(0xFFE7DDD4);

  /// Primary text color on light surfaces.
  static const Color ink = Color(0xFF1B1B1B);

  /// Secondary readable text color on light surfaces.
  static const Color subtleText = Color(0xFF666666);

  /// Primary text color on dark surfaces.
  static const Color onDark = Color(0xFFFFFFFF);

  /// Softer off-white body text color on dark surfaces.
  static const Color onDarkMuted = Color(0xFFE9E2DA);

  /// Muted caption and hint text color.
  static const Color mutedText = Color(0xFF9F9F9F);

  /// Hairline divider and subtle border color.
  static const Color divider = Color(0xFFE4E4E4);

  /// Subtle border for cards on dark surfaces.
  static const Color darkCardBorder = Color(0x24E9E2DA);

  /// Calm, readable warm red for validation and error states.
  static const Color error = Color(0xFFB84A39);

  /// Softer red for error text on dark surfaces if needed.
  static const Color errorOnDark = Color(0xFFE88D7D);
}
