import 'package:flutter/material.dart';

/// AutiLearn brand palette: softened blue and sunshine.
/// Keep these tokens as the single source of truth for app-wide colours.
abstract final class AppColors {
  // Brand colours: softened versions of #597CFF, #FFDA2C and #ACBEFF.
  static const Color primary = Color(0xFF6F8BEB); // soft brand blue
  static const Color primaryDark = Color(0xFF4969CC); // accessible action blue
  static const Color sunshine = Color(0xFFF5D96A); // softened yellow
  static const Color softBlue = Color(0xFFB8C7F5); // softened light blue

  // Neutrals.
  static const Color background = Color(0xFFF5F7FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF29344D);
  static const Color mutedText = Color(0xFF667085);
  static const Color border = Color(0xFFE4E9F5);

  // Soft module surfaces and readable accents.
  static const Color alphabetSurface = Color(0xFFF9E9EC);
  static const Color alphabetAccent = Color(0xFF9C6272);
  static const Color numbersSurface = Color(0xFFEAF0FC);
  static const Color numbersAccent = Color(0xFF526FB8);
  static const Color shapesSurface = Color(0xFFFFF5D9);
  static const Color shapesAccent = Color(0xFF92762D);
  static const Color animalsSurface = Color(0xFFEAF1E8);
  static const Color animalsAccent = Color(0xFF617B5C);
  static const Color successSurface = Color(0xFFE8F2E9);
  static const Color successText = Color(0xFF456B4B);
}
