import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Theme/app_colors.dart';
import '../../modules/home/providers/home_state_providers.dart';

class BottomNavBar extends ConsumerWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navigationIndexProvider);
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      height: 73.px + bottomInset,
      decoration: BoxDecoration(
        color: AppColors.navBarColor,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 73.px,
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      ref.read(navigationIndexProvider.notifier).state = 0;
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(bottom: 0.6.h, top: 0.5.h),
                          child: SvgPicture.asset(
                            'assets/icons/safari.svg',
                            color: currentIndex == 0
                                ? AppColors.primaryTextColor
                                : AppColors.unselectedTabColor,
                          ),
                        ),
                        Text(
                          'Safari',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontSize: 13.px,
                            height: 1,
                            letterSpacing: 0,
                            color: currentIndex == 0
                                ? AppColors.primaryTextColor
                                : AppColors.unselectedTabColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      ref.read(navigationIndexProvider.notifier).state = 1;
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(bottom: 0.6.h, top: 0.5.h),
                          child: SvgPicture.asset(
                            'assets/icons/dns.svg',
                            color: currentIndex == 1
                                ? AppColors.primaryTextColor
                                : AppColors.unselectedTabColor,
                          ),
                        ),
                        Text(
                          'DNS',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontSize: 13.px,
                            height: 1,
                            letterSpacing: 0,
                            color: currentIndex == 1
                                ? AppColors.primaryTextColor
                                : AppColors.unselectedTabColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: bottomInset),
        ],
      ),
    );
  }
}