import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../Theme/app_colors.dart';

Widget footerLinkRow(BuildContext context) {
  return Padding(
    padding: EdgeInsets.zero,
    child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _openSubscriptionPolicy(context),
              child: Text(
                  "Subscription Policy",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontSize: 10.px,
                      height: 1,
                      letterSpacing: 0,
                      color: AppColors.grayTextColor
                  )
              ),
            ),
          ),

          Expanded(
            child: GestureDetector(
              onTap: () => _openPrivacyPolicy(context),
              child: Text(
                  "Privacy Policy",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontSize: 10.px,
                      height: 1,
                      letterSpacing: 0,
                      color: AppColors.grayTextColor
                  )
              ),
            ),
          ),

          Expanded(
            child: GestureDetector(
              onTap: () => _openTermsOfUse(context),
              child: Text(
                "Terms of Use",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontSize: 10.px,
                    height: 1,
                    letterSpacing: 0,
                    color: AppColors.grayTextColor
                ),
              ),
            ),
          ),
        ],
    ),
  );
}


void _openSubscriptionPolicy(BuildContext context) {
  //_launchURL('https://yourapp.com/subscription-policy');
  //Navigator.push(context, MaterialPageRoute(builder: (ctx) => SubscriptionPolicy()));

}

void _openPrivacyPolicy(BuildContext context) {
  //Navigator.push(context, MaterialPageRoute(builder: (ctx) => PrivacyPolicy()));
}

void _openTermsOfUse(BuildContext context) {
  //Navigator.push(context, MaterialPageRoute(builder: (ctx) => TermsScreen()));

}



