import 'package:adblocker/Theme/app_colors.dart';
import 'package:adblocker/modules/home/widgets/safari_instructions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'dart:ui';

import 'package:sizer/sizer.dart';

import '../providers/dns_provider.dart';
import '../providers/home_state_providers.dart';

class DnsSettingsBottomSheet extends ConsumerStatefulWidget {
  const DnsSettingsBottomSheet({Key? key}) : super(key: key);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _DnsSettingsBottomSheetState();
}

class _DnsSettingsBottomSheetState
    extends ConsumerState<DnsSettingsBottomSheet> {
  void showDnsInstructions(DNSType type) {
    final dnsState = ref.read(dnsManagerProvider);

    // Determine indicator status based on DNS state
    IndicatorStatus status;

    if (type == DNSType.native) {
      // Native DNS indicator logic:
      switch (dnsState.currentStatus) {
        case DNSStatus.disabled:
          status = IndicatorStatus.red; // Red - Disabled from app
          break;
        case DNSStatus.enabledInAppOnly:
          status = IndicatorStatus
              .yellow; // Yellow - Enabled in app but not settings
          break;
        case DNSStatus.fullyEnabled:
          status = IndicatorStatus.green; // Green - Enabled in both
          break;
        case DNSStatus.error:
          status = IndicatorStatus.red;
          break;
      }
    } else {
      // VPN DNS indicator logic:
      // VPN is either fully enabled (green) or disabled (red)
      // No yellow state for VPN since it auto-enables
      switch (dnsState.currentStatus) {
        case DNSStatus.disabled:
          status = IndicatorStatus.red;
          break;
        case DNSStatus.enabledInAppOnly:
          status = IndicatorStatus.yellow; // Transitioning state
          break;
        case DNSStatus.fullyEnabled:
          status = IndicatorStatus.green;
          break;
        case DNSStatus.error:
          status = IndicatorStatus.red;
          break;
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      elevation: 0,
      barrierColor: Colors.transparent,
      builder: (context) => GeneralizedInstructionsSheet(
        type: InstructionType.dnsProtection,
        indicatorStatus: status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = ref.watch(dnsSelectionIndexProvider);
    final dnsState = ref.watch(dnsManagerProvider);

    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(38),
        topRight: Radius.circular(38),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          width: double.infinity,
          height: height * (370 / 844),
          decoration: BoxDecoration(
            color: AppColors.safariContainerColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(38),
              topRight: Radius.circular(38),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40000000),
                offset: Offset(0, 4),
                blurRadius: 4,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFF5E5E5E),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),

              SizedBox(height: 2.h),

              // Title
              Text(
                'DNS Settings',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 34.px,
                      height: 22 / 34,
                      letterSpacing: -0.43,
                    ),
              ),

              SizedBox(height: 6.h),

              // Options Container
              Container(
                width: width * 0.92,
                decoration: BoxDecoration(
                  color: const Color(0x4D272727),
                  border: Border.all(color: const Color(0x4D272727), width: 0),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    _buildOption(
                      label: 'Native',
                      isSelected: selectedIndex == 0,
                      onTap: () async {
                        // Update selection
                        ref.read(dnsSelectionIndexProvider.notifier).state = 0;

                        // Switch to Native DNS
                        await ref
                            .read(dnsManagerProvider.notifier)
                            .switchDNSType(DNSType.native);

                        // Show instructions based on current status
                        showDnsInstructions(DNSType.native);
                      },
                    ),

                    // Divider
                    Container(
                      height: 2,
                      margin: const EdgeInsets.only(left: 55, right: 10),
                      decoration: const BoxDecoration(
                        color: Color(0xFF504D50),
                        borderRadius: BorderRadius.all(Radius.circular(2)),
                      ),
                    ),

                    // VPN Option
                    _buildOption(
                      label: 'VPN',
                      isSelected: selectedIndex == 1,
                      onTap: () async {
                        // Update selection
                        ref.read(dnsSelectionIndexProvider.notifier).state = 1;

                        // Switch to VPN DNS
                        await ref
                            .read(dnsManagerProvider.notifier)
                            .switchDNSType(DNSType.vpn);

                        // Close bottom sheet (VPN mode is automatic)
                        Navigator.pop(context);

                        // Check final status and show appropriate message
                        /*
                        final finalState = ref.read(dnsManagerProvider);

                        if (finalState.currentStatus == DNSStatus.fullyEnabled) {
                          // Success - Green indicator
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.check_circle, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text('VPN DNS enabled successfully!'),
                                ],
                              ),
                              backgroundColor: Colors.green,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        } else if (finalState.errorMessage != null) {
                          // Error - Red indicator
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.error, color: Colors.white),
                                  SizedBox(width: 8),
                                  Expanded(child: Text(finalState.errorMessage!)),
                                ],
                              ),
                              backgroundColor: Colors.red,
                              duration: Duration(seconds: 3),
                            ),
                          );
                        }
                        */
                      },
                    ),
                  ],
                ),
              ),

              // Show loading indicator if switching
              if (dnsState.isLoading)
                Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: Column(
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Configuring DNS...',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w400,
              ),
            ),
            if (isSelected) SvgPicture.asset('assets/icons/check_dns.svg'),
          ],
        ),
      ),
    );
  }
}
