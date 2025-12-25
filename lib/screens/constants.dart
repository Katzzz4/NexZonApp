import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class AppColors {
  static const Color primary = Color(0xFF007AFF); // Warna biru iOS style
  static const Color secondary = Color(0xFF34C759); // Hijau
  static const Color accent = Color(0xFFFF9500); // Oranye
  static const Color error = Color(0xFFFF3B30); // Merah
  static const Color warning = Color(0xFFFFCC00); // Kuning
  
  // Neutral colors
  static const Color background = Color(0xFFF2F2F7);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textTertiary = Color(0xFFC7C7CC);
  
  // Border colors
  static const Color borderLight = Color(0xFFE5E5EA);
  static const Color borderDark = Color(0xFFD1D1D6);
}

class AppTextStyles {
  static TextStyle get heading1 => TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get heading2 => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get body1 => TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get body2 => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );
  
  static TextStyle get caption => TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.normal,
    color: AppColors.textTertiary,
  );
  
  static TextStyle get button => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
}