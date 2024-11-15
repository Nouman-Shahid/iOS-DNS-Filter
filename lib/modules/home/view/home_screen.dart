import 'dart:ui';

import 'package:adblocker/Theme/app_colors.dart';
import 'package:adblocker/modules/home/providers/home_state_providers.dart';
import 'package:adblocker/modules/home/widgets/dns_settings.dart';
import 'package:adblocker/modules/home/widgets/notification_dialog.dart';
import 'package:adblocker/modules/home/widgets/safari_instructions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sizer/sizer.dart';

import '../../../Utils/UI/bottom_nav_bar.dart';
import '../../../Utils/UI/custom_appbar.dart';
import '../../../Utils/UI/switch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dns_provider.dart';
import '../providers/safari_content_blocker_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final bool showNotificationDialog;

  const HomeScreen({
    super.key,
    this.showNotificationDialog = false,
  });

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.showNotificationDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showNotificationDialog();
      });
    }

    // Check DNS status on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dnsManagerProvider.notifier).checkCurrentStatus();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(dnsManagerProvider.notifier).refreshStatus();
    }
  }

  void _showNotificationDialog() {
    showDialog(
      context: context,
      barrierColor: AppColors.notificationContainerColor,
      barrierDismissible: true,
      builder: (context) => const NotificationDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSafariToggled = ref.watch(toggleSafariStateProvider);
    final isDNSToggled = ref.watch(toggleDNSStateProvider);
    final currentIndex = ref.watch(navigationIndexProvider);
    final hasSeenSafariInstructions =
        ref.watch(hasSeenSafariInstructionsProvider);
    final hasSeenDnsSettings = ref.watch(hasSeenDnsSettingsProvider);

    final safariContentBlocker = ref.watch(safariContentBlockerProvider);
    final dnsManager = ref.watch(dnsManagerProvider);

    print('Safari Content Blocker Enabled: ${safariContentBlocker.isEnabled}');
    print('Safari Content Blocker Loading: ${safariContentBlocker.isLoading}');
    print('DNS Status: ${dnsManager.currentStatus}');
    print('DNS Type: ${dnsManager.currentType}');

    final isSafariMode = currentIndex == 0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: CustomAppBar(),
      body: Container(
        decoration: BoxDecoration(
            gradient: isSafariMode
                ? AppColors.safariGradient
                : AppColors.dnsGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Safari error messages

              if (safariContentBlocker.errorMessage != null)
                Padding(
                  padding: EdgeInsets.all(2.h),
                  child: Container(
                    padding: EdgeInsets.all(2.h),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            safariContentBlocker.errorMessage!,
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                  height: 1,
                                  letterSpacing: 0,
                                  color: Colors.red,
                                ),
                            maxLines: 3,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: Colors.red),
                          onPressed: () {
                            ref
                                .read(safariContentBlockerProvider.notifier)
                                .clearError();
                          },
                        ),
                      ],
                    ),
                  ),
                ),

              // DNS error messages
              if (dnsManager.errorMessage != null && !isSafariMode)
                Padding(
                  padding: EdgeInsets.all(2.h),
                  child: Container(
                    padding: EdgeInsets.all(2.h),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            dnsManager.errorMessage!,
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                  height: 1,
                                  letterSpacing: 0,
                                  color: Colors.red,
                                ),
                            maxLines: 3,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: Colors.red),
                          onPressed: () {
                            ref.read(dnsManagerProvider.notifier).clearError();
                          },
                        ),
                      ],
                    ),
                  ),
                ),

              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: Center(
                    key: ValueKey(isSafariMode
                        ? safariContentBlocker.isEnabled
                        : isDNSToggled),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Loading indicators
                        /*
                        if ((safariContentBlocker.isLoading && isSafariMode) ||
                            (dnsManager.isLoading && !isSafariMode))
                          Padding(
                            padding: EdgeInsets.only(bottom: 2.h),
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryTextColor),
                            ),
                          ),

                         */
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.35,
                          child: Center(
                            child: Image.asset(
                              isSafariMode
                                  ? (isSafariToggled
                                      ? 'assets/images/compass.png'
                                      : 'assets/images/compass_dark.png')
                                  : (isDNSToggled
                                      ? 'assets/images/light_dns.png'
                                      : 'assets/images/dim_dns.png'),
                              height: isSafariMode
                                  ? MediaQuery.of(context).size.height *
                                      (296 / 844)
                                  : isDNSToggled
                                      ? MediaQuery.of(context).size.height *
                                          (222 / 844)
                                      : MediaQuery.of(context).size.height *
                                          (332 / 844),
                              width: isSafariMode
                                  ? MediaQuery.of(context).size.width *
                                      (296 / 390)
                                  : isDNSToggled
                                      ? Device.width * (206 / 390)
                                      : Device.width * (316 / 390),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        SizedBox(height: 2.5.h),
                        Text(
                          isSafariMode
                              ? 'Safari ad blocker'
                              : 'Phone-wide DNS ad blocking ',
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(
                                height: 1,
                                letterSpacing: 0,
                                color: AppColors.secondaryTextColor,
                              ),
                        ),
                        SizedBox(height: 1.2.h),
                        Text(
                          isSafariMode
                              ? (safariContentBlocker.isEnabled
                                  ? 'Enabled!'
                                  : 'Disabled!')
                              : (isDNSToggled ? 'Enabled!' : 'Disabled!'),
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                fontSize: 38.84.px,
                                height: 1,
                                letterSpacing: 0,
                                color: AppColors.primaryTextColor,
                              ),
                        ),
                        SizedBox(height: 8.h),
                        CustomToggleSwitch(
                          onChanged: (value) {
                            print('Toggle state changed: $value');
                            if (isSafariMode) {
                              ref
                                  .read(safariContentBlockerProvider.notifier)
                                  .toggleContentBlocker();
                            } else {
                              ref
                                  .read(dnsManagerProvider.notifier)
                                  .toggleDNS(value);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: isSafariMode
                    ? (hasSeenSafariInstructions
                        ? EdgeInsets.zero
                        : EdgeInsets.only(bottom: 1.h))
                    : (hasSeenDnsSettings
                        ? EdgeInsets.zero
                        : EdgeInsets.only(bottom: 1.h)),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * (68 / 844),
                  child: isSafariMode
                      ? (isSafariToggled
                          ? (hasSeenSafariInstructions
                              ? CollapsedHeader(onTap: showSafariInstructions)
                              : infoContainer(
                                  context,
                                  isSafariMode,
                                  onArrowTap: isSafariMode
                                      ? showSafariInstructions
                                      : showDnsSettings,
                                ))
                          : SizedBox.shrink())
                      : (isDNSToggled
                          ? (hasSeenDnsSettings
                              ? CollapsedHeader(onTap: showDnsSettings)
                              : infoContainer(
                                  context,
                                  isSafariMode,
                                  onArrowTap: isSafariMode
                                      ? showSafariInstructions
                                      : showDnsSettings,
                                ))
                          : SizedBox.shrink()),
                ),
              )
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(),
    );
  }

  Widget infoContainer(
    BuildContext context,
    bool isSafariMode, {
    VoidCallback? onArrowTap,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return InkWell(
      excludeFromSemantics: true,
      borderRadius: BorderRadius.circular(19.px),
      onTap: onArrowTap,
      child: Container(
        height: screenHeight * (68 / 844),
        width: screenWidth * (349.96 / 390),
        decoration: BoxDecoration(
          color: AppColors.infoContainerColor,
          borderRadius: BorderRadius.circular(19.px),
        ),
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        child: Row(
          children: [
            SvgPicture.asset('assets/icons/info.svg'),
            SizedBox(width: 4.w),
            Expanded(
              child: Text(
                isSafariMode
                    ? 'How to Enable Ad Blocker in Safari?'
                    : 'DNS Settings',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      height: 22 / 15,
                      letterSpacing: -0.41,
                    ),
              ),
            ),
            SvgPicture.asset('assets/icons/arrow_right.svg'),
          ],
        ),
      ),
    );
  }

  void showSafariInstructions() {
    final safariState = ref.read(safariContentBlockerProvider);
    final indicatorStatus = safariState.indicatorStatus;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      elevation: 0,
      barrierColor: Colors.transparent,
      builder: (context) => GeneralizedInstructionsSheet(
        type: InstructionType.safariAdBlocker,
        indicatorStatus: indicatorStatus,
      ),
    ).then((_) {
      ref.read(hasSeenSafariInstructionsProvider.notifier).setSeen(true);
    });
  }

  void showDnsSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      elevation: 0,
      barrierColor: Colors.transparent,
      builder: (context) => const DnsSettingsBottomSheet(),
    ).then((_) {
      ref.read(hasSeenDnsSettingsProvider.notifier).setSeen(true);
    });
  }
}

class CollapsedHeader extends StatelessWidget {
  final VoidCallback onTap;

  const CollapsedHeader({
    Key? key,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity != null && details.primaryVelocity! < 0) {
          onTap();
        }
      },
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(38),
          topRight: Radius.circular(38),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            width: double.infinity,
            height: 68.px,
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(height: 5),
                Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.dragBarColor,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
