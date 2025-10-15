// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
// lib/theme/colors.dart
class AppColors {
  // Primary Colors
  static const Color primaryBlue = Color(0xFF00AEEF);
  static const Color primaryDark = Color(0xFF0A0A0A);
  static const Color primaryLight = Color(0xFFF5F5F5);
  
  // Gradient Colors
  static const Color gradientStart = Color(0xFF00AEEF);
  static const Color gradientEnd = Color(0xFF0078D4);
  static const Color gradientPurple = Color(0xFF667EEA);
  static const Color gradientTeal = Color(0xFF00F2FE);
  
  // Surface Colors
  static const Color surfaceDark = Color(0xFF1A1A1A);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceCard = Color(0xFF2A2A2A);
  
  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textDark = Color(0xFF333333);
  
  // Accent Colors
  static const Color accentGreen = Color(0xFF00D4AA);
  static const Color accentPurple = Color(0xFF9D50FF);
  static const Color accentRed = Color(0xFFFF4757);
  static const Color accentYellow = Color(0xFFFFD166);
  
  // State Colors
  static const Color success = Color(0xFF00D4AA);
  static const Color warning = Color(0xFFFFD166);
  static const Color error = Color(0xFFFF4757);
  static const Color info = Color(0xFF00AEEF);
}

class Gradients {
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppColors.gradientStart, AppColors.gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient neonGradient = LinearGradient(
    colors: [AppColors.primaryBlue, AppColors.gradientPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    colors: [AppColors.surfaceCard, Color(0xFF3A3A3A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}