/// AppTypography — Dark Sci-Fi type scale
library;

import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static const String primaryFont = 'Inter';
  static const String displayFont = 'Orbitron';

  static TextStyle get titleXL => const TextStyle(
    fontFamily: displayFont, fontSize: 24, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: 1.2, height: 1.3,
  );

  static TextStyle get titleLarge => const TextStyle(
    fontFamily: displayFont, fontSize: 20, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, letterSpacing: 1.0, height: 1.3,
  );

  static TextStyle get titleM => const TextStyle(
    fontFamily: primaryFont, fontSize: 18, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, height: 1.4,
  );

  static TextStyle get titleSmall => const TextStyle(
    fontFamily: primaryFont, fontSize: 16, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, height: 1.4,
  );

  static TextStyle get bodyPrimary => const TextStyle(
    fontFamily: primaryFont, fontSize: 14, fontWeight: FontWeight.w400,
    color: AppColors.textPrimary, height: 1.5,
  );

  static TextStyle get bodySecondary => const TextStyle(
    fontFamily: primaryFont, fontSize: 14, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, height: 1.5,
  );

  static TextStyle get bodySmall => const TextStyle(
    fontFamily: primaryFont, fontSize: 12, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, height: 1.4,
  );

  static TextStyle get caption => const TextStyle(
    fontFamily: primaryFont, fontSize: 11, fontWeight: FontWeight.w400,
    color: AppColors.textMuted, height: 1.3, letterSpacing: 0.5,
  );

  static TextStyle get button => const TextStyle(
    fontFamily: displayFont, fontSize: 14, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, letterSpacing: 1.0,
  );

  static TextStyle get hudLabel => const TextStyle(
    fontFamily: primaryFont, fontSize: 11, fontWeight: FontWeight.w600,
    color: AppColors.textSecondary, letterSpacing: 0.8,
  );

  static TextStyle get hudValue => const TextStyle(
    fontFamily: displayFont, fontSize: 13, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get chatMessage => const TextStyle(
    fontFamily: primaryFont, fontSize: 13, fontWeight: FontWeight.w400,
    color: AppColors.textPrimary, height: 1.4,
  );

  static TextStyle get chatUsername => const TextStyle(
    fontFamily: primaryFont, fontSize: 13, fontWeight: FontWeight.w700,
    color: AppColors.info, height: 1.4,
  );

  static TextStyle get damageNumber => const TextStyle(
    fontFamily: displayFont, fontSize: 18, fontWeight: FontWeight.w900,
    color: AppColors.danger, shadows: [
      Shadow(color: Colors.black, blurRadius: 4, offset: Offset(1, 1)),
    ],
  );
}
