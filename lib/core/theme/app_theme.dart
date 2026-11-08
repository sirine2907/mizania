import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: AppColors.violet,
      onPrimary: AppColors.surface,
      secondary: AppColors.coral,
      onSecondary: AppColors.surface,
      tertiary: AppColors.yellow,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      surfaceContainerHighest: AppColors.surface2,
      error: AppColors.coral,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: AppTextStyles.fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: TextTheme(
        headlineMedium: AppTextStyles.h1.copyWith(color: AppColors.ink),
        titleLarge: AppTextStyles.h2.copyWith(color: AppColors.ink),
        bodyLarge: AppTextStyles.bodyRegular.copyWith(color: AppColors.ink),
        bodyMedium: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
        labelLarge: AppTextStyles.labelSemiBold.copyWith(color: AppColors.ink),
        bodySmall: AppTextStyles.captionMedium.copyWith(color: AppColors.muted),
      ),
    );
  }
}
