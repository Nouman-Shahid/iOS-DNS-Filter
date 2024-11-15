import 'dart:ui';
import 'package:flutter/material.dart';

class AppColors {
  static Color blueGradient = Color(0xFF2A3AA7);
  static Color purpleGradient = Color(0xFF571B4A);
  static Color buttonBlueGradient = Color(0xFF2E72A9);
  static Color buttonPurpleGradient = Color(0xFF691493);
  static Color buttonPinkGradient = Color(0xFF820F76);

  static Color premiumButtonColor = Color(0xFF093839);

  // Container color
  static const Color bottomContainerColor = Color(0xFF101010);
  static const Color navBarColor = Color(0x4DCEC4C4);
  static const Color infoContainerColor = Color(0x99000000);
  static const Color safariContainerColor = Color(0xB2000000);
  static const Color dragBarColor = Color(0xFF333333);
  static const Color settingTileColor = Color(0xFF1C1C1E);
  static const Color dividerColor = Color(0x3DFFFFFF);
  static const Color subscriptionContainerColor = Color(0xFF1A1A1A);
  static const Color popularTagColor = Color(0xFF891385);
  static const Color notificationContainerColor = Color(0xE5020202);

  // Button gradient

  // Text colors
  static const Color primaryTextColor = Colors.white;
  static const Color secondaryTextColor = Color(0xFFB7B1B1);
  static const Color grayTextColor = Color(0xFF888888);
  static const Color subtitleColor = Color(0xFF5E5D5D);
  static Color notificationTextColor = Color(0xFF007AFF);
  static Color pinkAdblockerColor = Color(0xFFE462E0);
  static const Color paywallSubtitleColor = Color(0x99FFFFFF);
  static const Color priceColor = Color(0xFFEB4AE2);
  static const Color priceSubtitleColor = Color(0xFF9F9F9F);

  // Indicator colors
  static const Color activeIndicatorColor = Color(0xDEFFFFFF);
  static final Color inactiveIndicatorColor = Color(0xFF585454);

  static const Color buttonBackgroundColor = Color(0x1FFFFFFF);
  static const Color unselectedTabColor = Color(0xFFCCBDC9);

  static const Color activeSwitchColor = Color(0xFC23BE15);
  static const Color inactiveSwitchColor = Color(0xFFFF0000);

  static LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.blueGradient,
      AppColors.purpleGradient,
    ],
    stops: [0.23, 0.62],
  );

  static LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      AppColors.buttonBlueGradient,
      AppColors.buttonPurpleGradient,
      AppColors.buttonPinkGradient,
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static LinearGradient safariGradient = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    stops: const [0.2286, 0.3135, 0.4254, 0.6086, 0.7587],
    colors: const [
      Color(0xFF6F1E78),
      Color(0xFF55195B),
      Color(0xFF4B1351),
      Color(0xFF2B1133),
      Color(0xFF140617),
    ],
  );

  static const dnsGradient = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    stops: [0.0414, 0.8742],
    colors: [
      Color(0xFF4B0326),
      Color(0xFF27182D),
    ],
  );

  static const infoTileGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF201B1B),
      Color(0xFF1E1E31),
    ],
    stops: [0.0, 0.9585],
  );
}
