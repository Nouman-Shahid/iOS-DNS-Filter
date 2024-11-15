import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sizer/sizer.dart';

import '../../../Theme/app_colors.dart';

class SettingItemWidget extends StatelessWidget {
  final String assetPath;
  final String title;
  final String? subtitle;
  final bool hasArrow;
  final bool hasCopy;
  final bool showDivider;

  const SettingItemWidget({
    super.key,
    required this.assetPath,
    required this.title,
    this.subtitle,
    this.hasArrow = false,
    this.hasCopy = false,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListTile(
          //dense: true,
          leading: SvgPicture.asset(assetPath),
          minLeadingWidth: 40,
          title: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 19.px,
                height: 22 / 19,
                letterSpacing: -0.41
            ),
          ),
          trailing: hasArrow
              ? Icon(
            Icons.chevron_right,
            color: Colors.grey[600],
            size: 24,
          )
              : null,
        ),
        if (showDivider) // Only show if showDivider is true
          Positioned(
            left: 70,
            right: 25,
            bottom: 0,
            child: Container(
              height: 2.px,
              color: AppColors.buttonBackgroundColor,
            ),
          ),
      ],
    );
  }
}