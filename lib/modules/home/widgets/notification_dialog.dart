import 'dart:ui';
import 'package:flutter/material.dart';

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../Theme/app_colors.dart';

class NotificationDialog extends StatelessWidget {
  const NotificationDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final dialogWidth = 270.px;
    final dialogHeight = 184.px;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.zero,
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              width: dialogWidth,
              height: dialogHeight,
              decoration: BoxDecoration(
                color: const Color(0x703F3636).withOpacity(0.1),
                backgroundBlendMode: BlendMode.overlay,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0x701A1919).withOpacity(0.44),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    // Content area
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Column(
                          children: [
                            Text(
                              '"ADBlocker" Would Like to\nSend You Notifications',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          height: 22 / 17,
                          letterSpacing: -0.41,
                          color: AppColors.primaryTextColor,
                        ),
                            ),
                            SizedBox(height: 0.8.h),
                            Text(
                              'Notifications may include alerts,\nsounds, and icon badges. These can\nbe configured in Settings.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontSize: 13.px,
                                height: 18 / 13,
                                letterSpacing: -0.08,
                                color: AppColors.primaryTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Divider
                    Container(
                      height: 0.5,
                      color: AppColors.dividerColor,
                    ),
                    // Buttons
                    SizedBox(
                      height: 44,
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                color: Colors.transparent,
                                alignment: Alignment.center,
                                child: Text(
                                  'Don\'t Allow',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    height: 22 / 17,
                                    letterSpacing: -0.41,
                                    color: AppColors.notificationTextColor ,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 0.5,
                            color: const Color(0x3DFFFFFF),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                color: Colors.transparent,
                                alignment: Alignment.center,
                                child: Text(
                                  'Allow',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    height: 22 / 17,
                                    letterSpacing: -0.41,
                                    color: AppColors.notificationTextColor ,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}