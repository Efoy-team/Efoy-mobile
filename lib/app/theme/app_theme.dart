import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Application themes for light (default) and dark-surface (Welcome / Zemede) screens.
abstract final class AppTheme {
  static ThemeData get light => _buildTheme(isDark: false);

  static ThemeData get dark => _buildTheme(isDark: true);

  static ThemeData _buildTheme({required bool isDark}) {
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final onSurface = isDark ? AppColors.onDark : AppColors.ink;
    final secondaryText = isDark ? AppColors.onDarkMuted : AppColors.subtleText;
    final errorColor = isDark ? AppColors.errorOnDark : AppColors.error;
    final textTheme = AppTextStyles.buildTextTheme(isDark: isDark);

    final colorScheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: AppColors.brandBrown,
      onPrimary: AppColors.onDark,
      secondary: AppColors.brandBrown,
      onSecondary: AppColors.onDark,
      error: errorColor,
      onError: AppColors.onDark,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: isDark
          ? AppColors.darkCardSurface
          : AppColors.cream,
      outline: isDark ? AppColors.onDarkMuted : AppColors.divider,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
      borderSide: BorderSide(
        color: isDark
            ? AppColors.onDarkMuted.withValues(alpha: 0.25)
            : AppColors.divider,
        width: AppSpacing.borderWidth,
      ),
    );

    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
      borderSide: const BorderSide(color: AppColors.brandBrown, width: 1.5),
    );

    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
      borderSide: BorderSide(color: errorColor, width: AppSpacing.borderWidth),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surface,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.title(color: onSurface),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandBrown,
          foregroundColor: AppColors.onDark,
          disabledBackgroundColor: AppColors.brandBrown.withValues(alpha: 0.5),
          disabledForegroundColor: AppColors.onDark.withValues(alpha: 0.8),
          elevation: 0,
          minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.button(color: AppColors.onDark),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          backgroundColor: Colors.transparent,
          elevation: 0,
          minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
          side: BorderSide(
            color: isDark ? AppColors.onDark : AppColors.ink,
            width: AppSpacing.borderWidth,
          ),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.button(color: onSurface),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.brandBrown,
          minimumSize: const Size(
            AppSpacing.minTapTarget,
            AppSpacing.minTapTarget,
          ),
          textStyle: AppTextStyles.label(color: AppColors.brandBrown),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkCardSurface : AppColors.cream,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        hintStyle: AppTextStyles.body(color: AppColors.mutedText),
        labelStyle: AppTextStyles.label(color: secondaryText),
        errorStyle: AppTextStyles.caption(color: errorColor),
        errorMaxLines: 2,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: focusedBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder.copyWith(
          borderSide: BorderSide(color: errorColor, width: 1.5),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.brandBrown,
        selectionColor: AppColors.brandBrown.withValues(alpha: 0.2),
        selectionHandleColor: AppColors.brandBrown,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
