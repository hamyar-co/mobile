import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  // Display / Hero
  static const display = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: Colors.white,
    height: 1.4,
  );

  // Large headings
  static const heading = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  // Section titles (16px w700)
  static const title = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
  );

  // Body text (13-14px)
  static const body = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  // Small descriptive text (11-12px)
  static const caption = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // Button text (15-16px w700)
  static const button = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );
  static const buttonSmall = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  // Link / action text
  static const link = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.primary,
  );

  // Large amount display (wallet etc.)
  static const amount = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );

  // Stat value (18px w800)
  static const statValue = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: AppColors.primary,
  );

  // Description body (13px, about section)
  static const description = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 13,
    color: AppColors.textBody,
    height: 1.8,
  );

  // Greeting (20px w700)
  static const greeting = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  // Category label (11px w600)
  static const categoryLabel = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.navy,
  );

  // Step title (14px w700)
  static const stepTitle = TextStyle(
    fontFamily: 'Vazirmatn',
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
  );
}
