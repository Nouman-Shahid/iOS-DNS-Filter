import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import 'package:adblocker/Theme/app_colors.dart';
import 'package:adblocker/Utils/UI/gradient_button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../Utils/UI/close_button.dart';
import '../../../Utils/UI/footer_links.dart';
import '../providers/settings_state_providers.dart';

class FirstPaywall extends ConsumerStatefulWidget {
  const FirstPaywall({super.key});

  @override
  ConsumerState<FirstPaywall> createState() => _FirstPaywallState();
}

class _FirstPaywallState extends ConsumerState<FirstPaywall> {
  bool _showScrollingImages = false;
  bool _showDiscountOffer = false;

  @override
  Widget build(BuildContext context) {
    final selectedSubscription = ref.watch(subscriptionProvider);

    return Scaffold(
      body: Container(
        color: Colors.black,
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      SizedBox(height: _showDiscountOffer ? 4.h : 7.h),
                      SizedBox(
                        width: 75.w,
                        height: 29.h,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.hardEdge,
                          children: [
                            SizedBox(
                              width: 75.w,
                              height: 27.5.h,
                              child: Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned(
                                    left: 14.w,
                                    top: 0,
                                    child: Transform.rotate(
                                      angle: -22 * 3.14159 / 180,
                                      child: Stack(
                                        children: [
                                          // Main gradient ellipse with blur
                                          ImageFiltered(
                                            imageFilter: ImageFilter.blur(
                                              sigmaX: _showDiscountOffer
                                                  ? 50
                                                  : 60,
                                              sigmaY: _showDiscountOffer
                                                  ? 55
                                                  : 65,
                                              tileMode: TileMode.decal,
                                            ),
                                            child: Container(
                                              width: _showDiscountOffer
                                                  ? MediaQuery.of(
                                                context,
                                              ).size.width *
                                                  0.55
                                                  : MediaQuery.of(
                                                context,
                                              ).size.width *
                                                  0.78,
                                              height: _showDiscountOffer
                                                  ? MediaQuery.of(
                                                context,
                                              ).size.height *
                                                  0.17
                                                  : MediaQuery.of(
                                                context,
                                              ).size.height *
                                                  0.23,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.all(
                                                  Radius.elliptical(
                                                    MediaQuery.of(context).size.width * 0.55,
                                                    MediaQuery.of(context).size.height * 0.16,
                                                  ),
                                                ),
                                                gradient: RadialGradient(
                                                  center: Alignment(0.1, 0.9), // Positioned to the right
                                                  radius: 2, // Larger radius for better spread
                                                  focal: Alignment(0.4, 0.0), // Focal point at center
                                                  focalRadius: 0.1,
                                                  colors: [
                                                    Color(0xFF670097), // Purple FIRST (center)
                                                    Color(0xFF1CC2F0), // Cyan (outer edge/left)
                                                  ],
                                                  stops: [0.0, 0.55], // Purple dominates, cyan on edges
                                                  transform: GradientRotation(-22 * 3.14159 / 180),
                                                ),
                                              ),

                                            ),
                                          ),
                                          // Inner shadow layer
                                          Container(
                                            width: _showDiscountOffer
                                                ? MediaQuery.of(
                                              context,
                                            ).size.width *
                                                0.7
                                                : MediaQuery.of(
                                              context,
                                            ).size.width *
                                                0.45,
                                            height: _showDiscountOffer
                                                ? MediaQuery.of(
                                              context,
                                            ).size.height *
                                                0.16
                                                : MediaQuery.of(
                                              context,
                                            ).size.height *
                                                0.55,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                Radius.elliptical(
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.width *
                                                      0.7,
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.height *
                                                      0.55,
                                                ),
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Color(0x4D855088),
                                                  blurRadius: 400,
                                                  spreadRadius:
                                                  _showDiscountOffer
                                                      ? 60
                                                      : 80,
                                                  offset: Offset(60, 60),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  Positioned(
                                    top: 0.px,
                                    child: Column(
                                      children: [
                                        if (!_showDiscountOffer) ...[
                                          Text(
                                            'AdBlocker',
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 25.px,
                                                  height: 36 / 25,
                                                  letterSpacing: 0,
                                                  color: AppColors
                                                      .pinkAdblockerColor,
                                                ),
                                          ),
                                          SizedBox(height: 6.h),
                                        ],
                                        if (_showDiscountOffer) ...[
                                          SizedBox(height: 6.h),
                                        ],

                                        Text(
                                          'Ad Blocker Pro',
                                          style: Theme.of(context)
                                              .textTheme
                                              .displayLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 35.px,
                                                height: 36 / 35,
                                                letterSpacing: 0,
                                              ),
                                        ),
                                        SizedBox(
                                          height: _showDiscountOffer
                                              ? 2.h
                                              : 3.h,
                                        ),
                                        Text(
                                          'Unlock full Ad blocking protection.',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontSize: 18.px,
                                                height: 20 / 18,
                                                letterSpacing: 0,
                                                color: AppColors
                                                    .paywallSubtitleColor,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Replace the section from "Conditionally show features or scrolling images"
                      // down to the text above the Continue button with this:

                      // Fixed height container for changing content
                      SizedBox(
                        height: 41.h,
                        // Adjust this value to fit your tallest content
                        child: Column(
                          children: [
                            if (!_showScrollingImages) ...[
                              // Feature items
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFeatureItem(
                                    'assets/icons/block.svg',
                                    'Block ads in whole phone (DNS)',
                                  ),
                                  SizedBox(height: 2.h),
                                  _buildFeatureItem(
                                    'assets/icons/filter.svg',
                                    'Unlock advance blocking filters',
                                  ),
                                  SizedBox(height: 2.h),
                                  _buildFeatureItem(
                                    'assets/icons/adblock.svg',
                                    'Improve ad blocking protection',
                                  ),
                                  SizedBox(height: 2.h),
                                  _buildFeatureItem(
                                    'assets/icons/remove.svg',
                                    'Remove ads',
                                  ),
                                ],
                              ),

                              SizedBox(height: 4.h),

                              // Scrollable payment options
                              SizedBox(
                                height: 15.h,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  clipBehavior: Clip.none,
                                  padding: EdgeInsets.only(
                                    left: 3.px,
                                    right: 3.px,
                                  ),
                                  children: [
                                    _buildPlanCard(
                                      type: SubscriptionType.month,
                                      subtitle: '3 Days Trial',
                                    ),
                                    SizedBox(width: 3.w),
                                    _buildPlanCard(
                                      type: SubscriptionType.year,
                                      subtitle: 'Best Offer',
                                      isPopular: true,
                                    ),
                                    SizedBox(width: 3.w),
                                    _buildPlanCard(
                                      type: SubscriptionType.lifetime,
                                      subtitle: 'Pro Forever',
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              // Show scrolling images with transform
                              Transform.translate(
                                offset: _showDiscountOffer
                                    ? Offset(0, -8.h)
                                    : Offset(0, -1.h),
                                child: _ScrollingImage(
                                  imagePath: 'assets/images/scroll1.svg',
                                  imageWidth: 930,
                                  imageHeight: 142,
                                ),
                              ),
                              if (!_showDiscountOffer) ...[
                                SizedBox(height: 4.h),
                                Transform.translate(
                                  offset: Offset(0, -3.h),
                                  child: _ScrollingImage(
                                    imagePath: 'assets/images/scroll2.svg',
                                    imageWidth: 930,
                                    imageHeight: 140,
                                  ),
                                ),
                              ] else ...[
                                Transform.translate(
                                  offset: Offset(15, -2.h),
                                  child: _buildDiscountOfferCard(),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),

                      //SizedBox(height: 2.h), // Fixed spacing before text
                      if (_showDiscountOffer) ...[SizedBox(height: 3.h)],
                      Text(
                        _showDiscountOffer
                            ? selectedSubscription.discountedDisplayText
                            : selectedSubscription.displayText,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              fontSize: 12.px,
                              height: 16 / 12,
                              letterSpacing: -0.02,
                              color: AppColors.primaryTextColor,
                            ),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 0.5.h),
                      // Fixed spacing before button
                      // Continue button
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: GradientButton(
                          text: 'Continue',
                          onPressed: () {
                            if (!_showScrollingImages) {
                              setState(() {
                                _showScrollingImages = true;
                              });
                            } else if (!_showDiscountOffer) {
                              setState(() {
                                _showDiscountOffer = true;
                              });
                            } else {}
                          },
                          showShimmer: true,
                        ),
                      ),

                      SizedBox(height: 1.h),

                      // Secured with Apple
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset('assets/icons/apple_logo.svg'),
                          SizedBox(width: 1.w),
                          Text(
                            'Secured with Apple',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  fontSize: 12.px,
                                  height: 16 / 12,
                                  letterSpacing: -0.02,
                                ),
                          ),
                        ],
                      ),

                      Spacer(),
                    ],
                  ),
                ),
                // Footer at bottom
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 0.2.h, left: 3.w),
                    child: footerLinkRow(context),
                  ),
                ),
              ],
            ),

            // Close button at top right
            Positioned(
              top: 8.3.h,
              right: 2.w,
              child: CloseIcon(
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String iconPath, String text) {
    return Container(
      margin: EdgeInsets.only(left: 15.w),
      child: Row(
        children: [
          SvgPicture.asset(iconPath),
          SizedBox(width: 3.w),
          Text(
            text,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: 14.px,
              height: 22 / 14,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard({
    required SubscriptionType type,
    required String subtitle,
    bool isPopular = false,
  }) {
    final selectedSubscription = ref.watch(subscriptionProvider);
    final isSelected = selectedSubscription == type;

    return GestureDetector(
      onTap: () {
        ref.read(subscriptionProvider.notifier).selectSubscription(type);
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: (140 / 390) * MediaQuery.of(context).size.width,
            height: (120 / 844) * MediaQuery.of(context).size.height,
            padding: EdgeInsets.symmetric(vertical: 14.px, horizontal: 20.px),
            decoration: BoxDecoration(
              color: AppColors.subscriptionContainerColor,
              borderRadius: BorderRadius.circular(14.px),
              border: Border.all(
                color: isSelected ? Colors.white : Colors.transparent,
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  type.title,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 14.px,
                    height: 1,
                    letterSpacing: 0,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 1.8.h),
                Text(
                  type.price,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 18.px,
                    height: 1,
                    letterSpacing: 0,
                    color: AppColors.priceColor,
                  ),
                ),
                SizedBox(height: 1.3.h),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 12.px,
                    height: 20 / 12,
                    letterSpacing: 0,
                    color: AppColors.priceSubtitleColor,
                  ),
                ),
              ],
            ),
          ),
          if (isPopular)
            Positioned(
              top: -6.px,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 2.2.w,
                    vertical: 0.4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.popularTagColor,
                    borderRadius: BorderRadius.circular(4.px),
                  ),
                  child: Text(
                    'Most Popular',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 10.px,
                      height: 1,
                      letterSpacing: 0,
                      fontStyle: FontStyle.italic,
                      color: AppColors.primaryTextColor,
                    ),
                  ),
                ),
              ),
            ),
          if (isPopular)
            Positioned(
              top: -16.px,
              right: Device.height > 840 ? 25.px : 22.px,
              child: SvgPicture.asset('assets/icons/fire.svg'),
            ),
        ],
      ),
    );
  }

  Widget _buildDiscountOfferCard() {
    final selectedSubscription = ref.watch(subscriptionProvider);
    final originalPrice = selectedSubscription.price;
    final discountedPrice = _calculateDiscountPrice(originalPrice);

    return Container(
      width: (244 / 390) * Device.width,
      height: (208 / 844) * Device.height,
      padding: EdgeInsets.only(
        left: 15.px,
        right: 15.px,
        top: 14.px,
        bottom: 8.px,
      ),

      decoration: BoxDecoration(
        color: AppColors.subscriptionContainerColor,
        borderRadius: BorderRadius.circular(14.px),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 50% discount badge on top left
          Positioned(
            top: -(50 / 844) * Device.height,
            left: -(85 / 390) * Device.width,
            child: SvgPicture.asset('assets/icons/discount_tag.svg'),
          ),
          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                //SizedBox(height: 1.h),
                Text(
                  'Before',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontSize: 40.px,
                    height: 1,
                    letterSpacing: 0,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  '${selectedSubscription.originalPriceValue}/${selectedSubscription.name}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 21.px,
                    height: 1,
                    letterSpacing: 0,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Colors.red,
                    color: Color(0xFFB9B9B9),
                  ),
                ),

                SizedBox(height: 1.h),
                Text(
                  'Now',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontSize: 40.px,
                    height: 1,
                    letterSpacing: 0,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  '${selectedSubscription.discountedPrice}/${selectedSubscription.name}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 21.px,
                    height: 1,
                    letterSpacing: 0,
                    color: Color(0xFFB9B9B9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _calculateDiscountPrice(String originalPrice) {
    final price = double.parse(originalPrice.replaceAll('\$', ''));
    final discounted = (price * 0.5).toStringAsFixed(2);
    return '\$$discounted';
  }
}

class _ScrollingImage extends StatefulWidget {
  final String imagePath;
  final double imageWidth;
  final double imageHeight;

  const _ScrollingImage({
    required this.imagePath,
    required this.imageWidth,
    required this.imageHeight,
  });

  @override
  State<_ScrollingImage> createState() => _ScrollingImageState();
}

class _ScrollingImageState extends State<_ScrollingImage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _scrollController;
  final double _gap = 0; // No gap for seamless scrolling

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _scrollController = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      if (!_scrollController.isAnimating) _scrollController.repeat();
    } else if (state == AppLifecycleState.paused) {
      _scrollController.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayWidth = widget.imageWidth;
    final displayHeight = widget.imageHeight;

    // Total width of one tile (image + gap)
    final double tileWidth = displayWidth + _gap;

    return SizedBox(
      height: displayHeight,
      child: ClipRect(
        child: OverflowBox(
          maxWidth: double.infinity,
          alignment: Alignment.centerLeft,
          child: AnimatedBuilder(
            animation: _scrollController,
            builder: (context, child) {
              // Seamless scrolling: offset based on tile width
              final offsetX = -tileWidth * _scrollController.value;

              return Transform.translate(
                offset: Offset(offsetX, 0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(10, (index) {
                    return SizedBox(
                      width: displayWidth,
                      height: displayHeight,
                      child: Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: SvgPicture.asset(
                          widget.imagePath,
                          width: displayWidth,
                          height: displayHeight,
                          fit: BoxFit.fill,
                        ),
                      ),
                    );
                  }),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
