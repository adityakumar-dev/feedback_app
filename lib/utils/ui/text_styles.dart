import 'package:flutter/material.dart';
import 'colors.dart';

class AppTextStyles {
  static const TextStyle heroDisplay = TextStyle(
    fontFamily: 'Inter',
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -0.76, // -0.02em * 38
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.4, // 28px line-height / 20px font-size
    letterSpacing: -0.2, // -0.01em * 20
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMain = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5, // 24px / 16px
    letterSpacing: 0.0,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyEmphasis = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.5, // 24px / 16px
    letterSpacing: 0.0,
    color: AppColors.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.38, // 18px / 13px
    letterSpacing: 0.13, // 0.01em * 13
    color: AppColors.textSecondary,
  );

  static const TextStyle labelCaps = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.45, // 16px / 11px
    letterSpacing: 0.55, // 0.05em * 11
    color: AppColors.textSecondary,
  );
}
