import 'package:flutter/painting.dart';

/// NeoBank App Color Palette - Antigravity Design System
class AppColors {
  AppColors._();

  // Primary Gradient
  static const Color primaryGradientStart = Color(0xFF667EEA);
  static const Color primaryGradientEnd = Color(0xFF764BA2);
  
  // Dark Theme Base
  static const Color darkBackground = Color(0xFF0A0A0F);
  static const Color darkSurface = Color(0xFF12121A);
  static const Color darkCard = Color(0xFF1A1A24);
  
  // Glassmorphism
  static const Color glassBackground = Color(0x14FFFFFF); // 8% white
  static const Color glassBorder = Color(0x33FFFFFF); // 20% white
  static const Color glassHighlight = Color(0x0DFFFFFF); // 5% white
  
  // Accent Colors
  static const Color accentGold = Color(0xFFD4AF37);
  static const Color accentCyan = Color(0xFF00D9FF);
  static const Color accentPink = Color(0xFFFF6B9D);
  
  // Status Colors
  static const Color success = Color(0xFF00D09C);
  static const Color warning = Color(0xFFFFB347);
  static const Color error = Color(0xFFFF4757);
  static const Color info = Color(0xFF3498DB);
  
  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xB3FFFFFF); // 70% white
  static const Color textTertiary = Color(0x66FFFFFF); // 40% white
  static const Color textDisabled = Color(0x33FFFFFF); // 20% white
  
  // Card Colors (for credit cards)
  static const List<List<Color>> cardGradients = [
    [Color(0xFF1E3A5F), Color(0xFF0F1C2E)], // Navy
    [Color(0xFF2D1B4E), Color(0xFF1A0F2E)], // Deep Purple
    [Color(0xFF0F2027), Color(0xFF203A43)], // Dark Teal
    [Color(0xFF232526), Color(0xFF414345)], // Charcoal
    [Color(0xFF4A1942), Color(0xFF1A0A14)], // Wine
  ];

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryGradientStart, primaryGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFD4AF37), Color(0xFFF4E5B2), Color(0xFFD4AF37)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF00D09C), Color(0xFF00B386)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const RadialGradient glowGradient = RadialGradient(
    colors: [
      Color(0x33667EEA),
      Color(0x00667EEA),
    ],
    radius: 0.8,
  );
}
