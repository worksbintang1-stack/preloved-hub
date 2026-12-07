import 'package:flutter/material.dart';

class AppColors {
  // PRIMARY COLORS - Navy Blue & Charcoal
  static const Color primary = Color(0xFF1E3A5F); // Navy Blue
  static const Color primaryLight = Color(0xFF2C5282); // Navy Blue Light
  static const Color primaryDark = Color(0xFF0F1E30); // Navy Blue Dark
  
  static const Color secondary = Color(0xFF2C3E50); // Charcoal
  static const Color secondaryLight = Color(0xFF485563); // Charcoal Light
  
  // ACCENT COLORS
  static const Color accent = Color(0xFF3498DB); // Blue Accent
  static const Color accentLight = Color(0xFF5DADE2); // Blue Accent Light
  
  // BACKGROUND & SURFACE
  static const Color background = Color(0xFFF5F7FA); // Light Gray Background
  static const Color surface = Color(0xFFFFFFFF); // White Surface
  static const Color surfaceLight = Color(0xFFF8F9FA); // Ultra Light Gray
  static const Color surfaceDark = Color(0xFFE8EAED); // Medium Gray
  
  // TEXT COLORS
  static const Color textPrimary = Color(0xFF1A202C); // Dark Text
  static const Color textSecondary = Color(0xFF4A5568); // Medium Text
  static const Color textLight = Color(0xFF718096); // Light Text
  static const Color textOnPrimary = Color(0xFFFFFFFF); // White on Primary
  
  // STATUS COLORS
  static const Color success = Color(0xFF10B981); // Green
  static const Color error = Color(0xFFEF4444); // Red
  static const Color warning = Color(0xFFF59E0B); // Amber
  static const Color info = Color(0xFF3B82F6); // Blue
  
  // FUNCTIONAL COLORS
  static const Color border = Color(0xFFE2E8F0); // Border Gray
  static const Color divider = Color(0xFFCBD5E0); // Divider Gray
  static const Color shadow = Color(0x1A000000); // Shadow 10% Black
  static const Color overlay = Color(0x80000000); // Overlay 50% Black
  
  // GRADIENTS
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E3A5F), Color(0xFF2C5282)],
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3498DB), Color(0xFF5DADE2)],
  );
  
  // Legacy compatibility (keep old names but map to new colors)
  static const Color cardColor = surface;
  static const Color textColor = textPrimary; // Legacy name
}

// TYPOGRAPHY
class AppTypography {
  static const String fontFamily = 'Inter';
  
  // Heading Styles
  static const TextStyle h1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );
  
  static const TextStyle h2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
    height: 1.3,
  );
  
  static const TextStyle h3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
    height: 1.4,
  );
  
  static const TextStyle h4 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );
  
  // Body Styles
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.5,
  );
  
  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.5,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.textLight,
    height: 1.5,
  );
  
  // Label Styles
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
  );
  
  static const TextStyle label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.5,
  );
  
  // Button Styles
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );
}

// SPACING
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

// BORDER RADIUS
class AppRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double pill = 999.0;
}

// SHADOWS
class AppShadows {
  static const BoxShadow sm = BoxShadow(
    color: AppColors.shadow,
    blurRadius: 2,
    offset: Offset(0, 1),
  );
  
  static const BoxShadow md = BoxShadow(
    color: AppColors.shadow,
    blurRadius: 4,
    offset: Offset(0, 2),
  );
  
  static const BoxShadow lg = BoxShadow(
    color: AppColors.shadow,
    blurRadius: 8,
    offset: Offset(0, 4),
  );
  
  static const BoxShadow xl = BoxShadow(
    color: AppColors.shadow,
    blurRadius: 16,
    offset: Offset(0, 8),
  );
}
