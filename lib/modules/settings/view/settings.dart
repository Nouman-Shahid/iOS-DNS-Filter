import 'package:adblocker/modules/settings/widgets/unlock_pro_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';

import '../widgets/settings_appbar.dart';
import '../widgets/settings_tile.dart';


class Settings extends ConsumerStatefulWidget {
  const Settings({super.key});

  @override
  ConsumerState<Settings> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<Settings> {
  @override
  void initState() {
    super.initState();

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.black,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                child: SafeArea(
                  child: Column(
                    children: [
                      SettingsAppBar(),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              UnlockProCard(),
                              SizedBox(height: 2.h),
                              firstSettingsList(context),
                              SizedBox(height: 2.h),
                              secondSettingsList(context),
                              SizedBox(height: 2.h),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget firstSettingsList(
      BuildContext context,
      ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 0),
      decoration: BoxDecoration(
        color: const Color(0xFF1f1f1f),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SettingItemWidget(
            assetPath: "assets/icons/settings_review.svg",
            title: 'Write a Review',
            hasArrow: true,
          ),
          SettingItemWidget(
            assetPath: "assets/icons/settings_rate.svg",
            hasArrow: true,
            title: 'Rate Us',
          ),
          SettingItemWidget(
            assetPath: "assets/icons/settings_subscription.svg",
            title: 'Subscription Info',
            hasArrow: true,
          ),
          SettingItemWidget(
            assetPath: "assets/icons/settings_contact.svg",
            title: 'Contact Us',
            hasArrow: true,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget secondSettingsList(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 0),
      decoration: BoxDecoration(
        color: const Color(0xFF1f1f1f),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SettingItemWidget(
            assetPath: "assets/icons/settings_privacy.svg",
            title: 'Privacy Policy',
            hasArrow: true,
          ),
          SettingItemWidget(
            assetPath: "assets/icons/settings_terms.svg",
            title: 'Terms and Conditions',
            hasArrow: true,
            showDivider: false,
          ),
        ],
      ),
    );
  }



}
