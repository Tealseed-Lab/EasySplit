import 'package:easysplit_flutter/common/theme/app_colors.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
        fontFamily: 'Poppins',
        primaryColor: AppColors.primary,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.surface,
          // Material draws elevation shadows in this color; it is light grey
          // on purpose. Don't read it as a fill color: use AppColors.buttonGrey.
          shadow: AppColors.buttonGrey,
        ),
      );
}
