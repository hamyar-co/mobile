import 'package:flutter/material.dart';

/// Brand palette — kept in lock-step with the marketing site
/// (apps/landing/tailwind.config.ts). Primary green #166F4E, accent #22C55E,
/// light #E6F4EC, neutral surface #F1F5F3. See CLAUDE.md "design system".
class AppColors {
  AppColors._();

  // Primary palette (landing brand)
  static const primary = Color(0xFF166F4E); // Brand green - buttons, active
  static const primaryDark = Color(0xFF0F3D2E); // App bar, dark elements
  static const primaryLight = Color(0xFFE6F4EC); // Light green bg, chips

  // Accent (bright green) - success, CTAs, highlights
  static const accent = Color(0xFF22C55E);

  // Text & background
  static const navy = Color(0xFF1A2E1F); // Headings (near-black green)
  static const navyLight = Color(0xFF3D5C47); // Secondary headings

  // Surfaces
  static const background = Color(0xFFF1F5F3); // Page background (neutral)
  static const surface = Color(0xFFFFFFFF); // White cards
  static const surfaceVariant = Color(0xFFE6F4EC); // Light green variant

  // Text
  static const textPrimary = Color(0xFF1A2E1F);
  static const textSecondary = Color(0xFF3D5C47);
  static const textHint = Color(0xFF6B8F78);

  // Borders
  static const border = Color(0xFFE3EBE6);
  static const borderDark = Color(0xFFD0E8D9); // Connectors, dividers

  // Semantic
  static const success = Color(0xFF22C55E);
  static const error = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);
  static const info = Color(0xFF3B82F6);

  // Body text
  static const textBody = Color(0xFF5A7A64); // About description (landing)
  static const textFooter = Color(0xFF4A6652); // Footer copyright
  static const footerDot = Color(0xFF3D5A44); // Bullet separator
  static const footerDivider = Color(0xFF2D3F31); // Dark footer divider line

  // Gradients
  static const gradientGreen = LinearGradient(
    colors: [Color(0xFF166F4E), Color(0xFF22C55E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradientNavy = LinearGradient(
    colors: [Color(0xFF0F3D2E), Color(0xFF166F4E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadows
  static const cardShadow = BoxShadow(
    color: Color(0x0A000000), // black @ 4%
    blurRadius: 16,
    offset: Offset(0, 4),
  );
  static const categoryShadow = BoxShadow(
    color: Color(0x0A000000), // black @ 4%
    blurRadius: 10,
    offset: Offset(0, 3),
  );
  static const stepGlow = BoxShadow(
    color: Color(0x4D166F4E), // primary @ 30%
    blurRadius: 10,
    offset: Offset(0, 4),
  );
}
