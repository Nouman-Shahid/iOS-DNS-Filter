import 'package:adblocker/Theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../view/paywall_1.dart';

class UnlockProCard extends StatelessWidget {
  const UnlockProCard({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final cardHeight = (252 / 844) * screenHeight;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment(-0.38, -0.93),
          end: Alignment(0.38, 0.93),
          colors: [
            Color.fromRGBO(21, 133, 147, 0.4),
            Color.fromRGBO(37, 159, 180, 0.4),
            Color.fromRGBO(45, 160, 163, 0.4),
            Color.fromRGBO(26, 178, 185, 0.4),
          ],
          stops: [0.0178, 0.4129, 0.7182, 0.9227],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                SizedBox(height: 1.2.h),
                 Text(
                  'Unlock Pro',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 27.px,
                    height: 36 / 27,
                    letterSpacing: 0,
                  )
                ),
                SizedBox(height: 0.4.h),
                _buildFeatureItem('Block ads everywhere', context),
                _buildFeatureItem('Advanced Ads filtering', context),
                _buildFeatureItem('Faster and safer browsing', context),
              ],
            ),
          ),
          SizedBox(height: 1.h),
          GestureDetector(
            onTap: (){Navigator.push(context, MaterialPageRoute(builder: (context) => const FirstPaywall()));},
            child: Container(
              width: (300 / 390) * MediaQuery.of(context).size.width,
              height:  (60 / 844) * screenHeight,
                decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(
                child: Text(
                  'Go Premium',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 20.px,
                    height: 22 / 20,
                    letterSpacing: -0.41,
                    color: AppColors.premiumButtonColor
                  )
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String text, BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 18.w),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.check,
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontSize: 14.px,
              height: 36 / 14,
              letterSpacing: 0,

            )
          ),
        ],
      ),
    );
  }
}