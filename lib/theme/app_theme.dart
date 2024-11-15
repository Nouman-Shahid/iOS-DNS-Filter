import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'app_colors.dart';
import 'app_text_theme.dart';

class AppTheme{
  ThemeData get appTheme{
    return ThemeData(
      fontFamily: 'SF Pro',
      scaffoldBackgroundColor: Colors.transparent,

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        landscapeLayout: BottomNavigationBarLandscapeLayout.centered,
        backgroundColor: Colors.transparent,
        selectedItemColor: Colors.white,
        unselectedItemColor: AppColors.unselectedTabColor,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),



      textTheme: TextTheme(
        displayLarge: AppTextStyles().displayLarge,
        displayMedium: AppTextStyles().displayMedium,
        displaySmall: AppTextStyles().displaySmall,
        headlineLarge: AppTextStyles().headlineLarge,
        headlineMedium: AppTextStyles().headlineMedium,
        headlineSmall: AppTextStyles().headlineSmall,
       // titleLarge: AppTextStyles().titleLarge,
        //titleMedium: AppTextStyles().titleMedium,
        titleSmall: AppTextStyles().titleSmall,
        bodyLarge: AppTextStyles().bodyLarge,
        bodyMedium: AppTextStyles().bodyMedium,
        bodySmall: AppTextStyles().bodySmall,
        labelLarge: AppTextStyles().labelLarge,
      ),

    );
  }
}