import 'package:flutter/painting.dart';

/// The app's colors, named by role. Use these instead of color literals.
abstract final class AppColors {
  /// Brand blue (`ThemeData.primaryColor`, `colorScheme.primary`).
  static const primary = Color.fromARGB(255, 148, 209, 228);

  /// Darker blue for links and highlights (`colorScheme.secondary`).
  static const accent = Color.fromRGBO(13, 170, 220, 1);

  static const surface = Color.fromRGBO(255, 255, 255, 1);

  /// Background of round icon buttons and home cards.
  static const buttonGrey = Color.fromRGBO(242, 242, 242, 1);

  /// Settings cards.
  static const cardGrey = Color.fromRGBO(245, 245, 245, 1);

  /// Item cards and the "add item" placeholder.
  static const itemGrey = Color(0xFFF4F4F4);

  /// Header of the FAQ web view (matches that site).
  static const faqHeader = Color.fromRGBO(249, 249, 249, 1);

  /// The minus badge on a friend's color circle.
  static const removeBadge = Color(0xFFDEDEDE);

  /// Secondary text on white (50 % black).
  static const textSecondary = Color.fromRGBO(0, 0, 0, 0.5);

  // iOS-style label colors (#3C3C43 at different opacities).
  static const labelSecondary = Color.fromRGBO(60, 60, 67, 0.6);
  static const labelTertiary = Color.fromRGBO(60, 60, 67, 0.3);
  static const separator = Color.fromRGBO(60, 60, 67, 0.1);
}
