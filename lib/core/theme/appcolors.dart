import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF3B9CEB);
  static const Color lightBlueGradientStart = Color(0xFF3FA9F5);
  static const Color lightBlueGradientEnd = Color(0xFF3FA9F5); // Adjusted for the bottom gradient shine

  static const Color white = Colors.white;
  static const Color textDark = Color(0xFF2D3142);
  static const Color textLight = Color(0xFF9C9EB9);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF3FA9F5),
      Color(0xFF46C2F7),
    ],
  );
}