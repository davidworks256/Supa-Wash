import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography scale built on the bundled Inter family.
abstract final class AppTypography {
  static const family = 'Inter';

  static TextTheme textTheme() => const TextTheme(
    displaySmall: TextStyle(
      fontFamily: family,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
      height: 1.2,
    ), // "Your orders", "Welcome back"
    headlineSmall: TextStyle(
      fontFamily: family,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
    ), // screen titles ("Track order")
    titleLarge: TextStyle(
      fontFamily: family,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
    ), // section headers ("Active order")
    titleMedium: TextStyle(
      fontFamily: family,
      fontSize: 17,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
    ), // card titles ("Order #1024")
    titleSmall: TextStyle(
      fontFamily: family,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    bodyLarge: TextStyle(
      fontFamily: family,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: AppColors.body,
    ), // default body
    bodyMedium: TextStyle(
      fontFamily: family,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.body,
    ),
    bodySmall: TextStyle(
      fontFamily: family,
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: AppColors.muted,
    ), // captions
    labelLarge: TextStyle(
      fontFamily: family,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    ), // button labels
    labelMedium: TextStyle(
      fontFamily: family,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    labelSmall: TextStyle(
      fontFamily: family,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.8,
      color: AppColors.muted,
    ), // uppercase micro-labels
  );
}
