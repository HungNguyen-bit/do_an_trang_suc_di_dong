// lib/theme/app_theme.dart

import 'package:flutter/material.dart';

class AppTheme {
  // Màu Rose Gold/Copper
  static const Color primaryColor = Color(0xFFC7927C); 
  static const Color accentColor = Color(0xFFE56E9E); // Hồng mạnh hơn

  // Màu chữ
  static const Color textPrimaryColor = Color(0xFF212121);
  static const Color textSecondaryColor = Color(0xFF6A6A6A);
  
  // Màu nền/Divider
  static Color dividerColor = Colors.grey.shade300; 

  static final ThemeData lightTheme = ThemeData(
    // (Thực tế là Theme được định nghĩa trong main.dart, nhưng ta cần các biến này)
    primaryColor: primaryColor,
    dividerColor: dividerColor,
  );
}