import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sizer/sizer.dart';
import '../../../Theme/app_colors.dart';

enum InstructionType {
  safariAdBlocker,
  dnsProtection,
}

/// Indicator Status based on logic:
/// Red = disabled from app
/// Yellow = enabled from app but not in settings (needs manual activation)
/// Green = enabled in both app and settings
enum IndicatorStatus {
  red, // Disabled from app
  yellow, // Enabled in app but not in settings
  green, // Enabled in both app and settings
}

class InstructionStep {
  final String svgAsset;
  final List<InlineSpan> textSpans;

  InstructionStep({
    required this.svgAsset,
    required this.textSpans,
  });
}

class GeneralizedInstructionsSheet extends StatelessWidget {
  final InstructionType type;
  final IndicatorStatus indicatorStatus;

  const GeneralizedInstructionsSheet({
    Key? key,
    required this.type,
    required this.indicatorStatus,
  }) : super(key: key);

  String get _title {
    switch (type) {
      case InstructionType.safariAdBlocker:
        return 'Enable Ad Blocker in Safari';
      case InstructionType.dnsProtection:
        return 'Enable DNS Protection';
    }
  }

  String get _subtitle {
    switch (type) {
      case InstructionType.safariAdBlocker:
        return 'Follow these steps to block ads\nin safari';
      case InstructionType.dnsProtection:
        return 'Follow these steps to activate phone\nwide dns blocking';
    }
  }

  String get _footerText {
    switch (type) {
      case InstructionType.safariAdBlocker:
        return 'You can enable or disable this\nanytime in safari settings.';
      case InstructionType.dnsProtection:
        return 'You can enable or disable this\nanytime in settings';
    }
  }

  String get _indicatorAsset {
    switch (indicatorStatus) {
      case IndicatorStatus.green:
        return 'assets/icons/green_indicator.svg';
      case IndicatorStatus.yellow:
        return 'assets/icons/yellow_indicator.svg';
      case IndicatorStatus.red:
        return 'assets/icons/red_indicator.svg';
    }
  }
/*
  String get _statusText {
    switch (indicatorStatus) {
      case IndicatorStatus.green:
        return 'Active and working';
      case IndicatorStatus.yellow:
        return 'Needs activation in Settings';
      case IndicatorStatus.red:
        return 'Disabled';
    }
  }

 */

  List<InstructionStep> _getSteps(BuildContext context) {
    switch (type) {
      case InstructionType.safariAdBlocker:
        return [
          InstructionStep(
            svgAsset: 'assets/icons/setting_tile.svg',
            textSpans: [
              TextSpan(text: 'Go to '),
              TextSpan(
                text: 'Settings',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 22 / 18,
                      letterSpacing: -0.43,
                    ),
              ),
            ],
          ),
          InstructionStep(
            svgAsset: 'assets/icons/safari_tile.svg',
            textSpans: [
              TextSpan(text: 'Tap '),
              TextSpan(
                text: 'Apps > ',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 22 / 18,
                      letterSpacing: -0.43,
                    ),
              ),
              TextSpan(text: 'Select '),
              TextSpan(
                text: 'Safari',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 22 / 18,
                      letterSpacing: -0.43,
                    ),
              ),
            ],
          ),
          InstructionStep(
            svgAsset: 'assets/icons/pointer_tile.svg',
            textSpans: [
              TextSpan(text: 'Go to '),
              TextSpan(
                text: 'Extensions',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 22 / 18,
                      letterSpacing: -0.43,
                    ),
              ),
            ],
          ),
          InstructionStep(
            svgAsset: 'assets/icons/switch_tile.svg',
            textSpans: [
              TextSpan(text: 'Enable '),
              TextSpan(
                text: 'all',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 22 / 18,
                      letterSpacing: -0.43,
                    ),
              ),
              TextSpan(text: ' our extensions'),
            ],
          ),
        ];

      case InstructionType.dnsProtection:
        return [
          InstructionStep(
            svgAsset: 'assets/icons/setting_tile.svg',
            textSpans: [
              TextSpan(text: 'Go to '),
              TextSpan(
                text: 'Settings',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 22 / 18,
                      letterSpacing: -0.43,
                    ),
              ),
            ],
          ),
          InstructionStep(
            svgAsset: 'assets/icons/safari_tile.svg',
            textSpans: [
              TextSpan(text: 'Tap '),
              TextSpan(
                text: 'General > ',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 22 / 18,
                      letterSpacing: -0.43,
                    ),
              ),
              TextSpan(text: 'Open '),
              TextSpan(
                text: 'VPN and\nDevice Management',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 22 / 18,
                      letterSpacing: -0.43,
                    ),
              ),
            ],
          ),
          InstructionStep(
            svgAsset: 'assets/icons/pointer_tile.svg',
            textSpans: [
              TextSpan(text: 'Select '),
              TextSpan(
                text: 'DNS',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 22 / 18,
                      letterSpacing: -0.43,
                    ),
              ),
            ],
          ),
          InstructionStep(
            svgAsset: 'assets/icons/switch_tile.svg',
            textSpans: [
              TextSpan(text: 'Toggle '),
              TextSpan(
                text: 'Ad Blocker DNS',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 22 / 18,
                      letterSpacing: -0.43,
                    ),
              ),
              TextSpan(text: ' to ON'),
            ],
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final steps = _getSteps(context);

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(38),
        topRight: Radius.circular(38),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          height: height * (698 / 844),
          decoration: BoxDecoration(
            color: AppColors.safariContainerColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(38),
              topRight: Radius.circular(38),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x40000000),
                offset: Offset(0, 4),
                blurRadius: 4,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding:
                EdgeInsets.only(left: 6.w, right: 6.w, top: 3.h, bottom: 0.8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Drag handle
                Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.dragBarColor,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                SizedBox(height: 2.h),
                // Title
                Text(
                  _title,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontSize: 23.px,
                        height: 22 / 23,
                        letterSpacing: -0.43,
                      ),
                ),
                SizedBox(height: 3.h),
                // Indicator with status text
                /*
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      _indicatorAsset,
                      width: 12,
                      height: 12,
                    ),
                    SizedBox(width: 8),
                    /*
                    Text(
                      _statusText,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 14.px,
                            color: _getIndicatorColor(),
                            fontWeight: FontWeight.w500,
                          ),
                    ),

                     */
                  ],
                ),

                 */
                SizedBox(height: 1.h),
                // Subtitle
                Text(
                  _subtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 22 / 18,
                        letterSpacing: -0.43,
                        color: AppColors.subtitleColor,
                      ),
                ),
                SizedBox(height: 4.h),
                // Steps
                ...List.generate(steps.length, (index) {
                  return Column(
                    children: [
                      _buildStep(
                        svgAsset: steps[index].svgAsset,
                        textSpans: steps[index].textSpans,
                        context: context,
                      ),
                      if (index < steps.length - 1) SizedBox(height: 2.h),
                    ],
                  );
                }),
                SizedBox(height: 8.h),
                Text(
                  _footerText,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 22 / 18,
                        letterSpacing: -0.43,
                        color: AppColors.subtitleColor,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getIndicatorColor() {
    switch (indicatorStatus) {
      case IndicatorStatus.green:
        return Colors.green;
      case IndicatorStatus.yellow:
        return Colors.yellow.shade700;
      case IndicatorStatus.red:
        return Colors.red;
    }
  }

  Widget _buildStep({
    required String svgAsset,
    List<InlineSpan>? textSpans,
    required BuildContext context,
  }) {
    return Row(
      children: [
        Container(
          width: 41.05,
          height: 41.05,
          padding: EdgeInsets.all(5),
          decoration: BoxDecoration(
            gradient: AppColors.infoTileGradient,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Color(0xFFFFFFFF),
              width: 0.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x409D8282),
                offset: Offset(0.5, 1),
                blurRadius: 2,
                spreadRadius: 0,
                blurStyle: BlurStyle.inner,
              ),
            ],
          ),
          child: SvgPicture.asset(
            svgAsset,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 20.px,
                    height: 22 / 20,
                    letterSpacing: -0.41,
                  ),
              children: textSpans ?? [],
            ),
          ),
        ),
      ],
    );
  }
}
