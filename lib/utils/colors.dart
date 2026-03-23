import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Canonical colors
  // Restored primary color to the original green (alpha FF)
  static const Color primary = Color(0xFF4CAF50);
  static const Color accent = Color(0xFF000000); // Black

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // Make green an alias to primary so previous usages map to the canonical color
  static const Color green = primary;

  // Backward-compatible aliases (use the canonical names where possible)
  static const Color backgroundColor = white;
  static const Color whiteColor = white;
  static const Color blackColor = black;
  static const Color greenColor = green;
  static const Color successGreen = green;
}
