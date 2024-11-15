import 'dart:ui';

import 'package:adblocker/Utils/UI/close_button.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:adblocker/Theme/app_colors.dart';
import 'package:adblocker/Utils/UI/gradient_button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import '../../modules/home/view/home_screen.dart';
import '../../Utils/UI/footer_links.dart';
import '../../utils/ui/custom_dialog.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Track the actual page position for smooth transitions
  double _pagePosition = 0.0;

  // Keys to trigger animation restarts
  final GlobalKey<_AnimatedScreen1State> _screen1Key = GlobalKey();
  final GlobalKey<_AnimatedScreen2State> _screen2Key = GlobalKey();
  final GlobalKey<_AnimatedScreen3State> _screen3Key = GlobalKey();

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: 'Welcome!',
      description: 'Start your ad-free and secure\nbrowsing experience.',
      imagePath: 'assets/images/onboarding1.png',
    ),
    OnboardingData(
      title: 'Safari Ad Block',
      description: 'Block ads and pop-ups for a\nsmooth safari experience.',
      imagePath: 'assets/images/onboarding2.png',
    ),
    OnboardingData(
      title: 'DNS Ad Block',
      description: 'Stop unwanted ads and trackers\nacross all your apps.',
      imagePath: 'assets/images/phone_frame.svg',
    ),
    OnboardingData(
      title: 'All Ready!',
      description: 'Start 3-days free trial.Cancel anytime.',
      imagePath: 'assets/animations/thumbup.json',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onPageScroll);
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageScroll);
    _pageController.dispose();
    super.dispose();
  }

  void _onPageScroll() {
    if (_pageController.hasClients && _pageController.page != null) {
      setState(() {
        _pagePosition = _pageController.page!;
      });
    }
  }

  void _onPageChanged(int page) {
    // Reset animations FIRST, before setState
    // This ensures the controllers are at value 0.0 when widgets rebuild
    if (page == 0 && _screen1Key.currentState != null) {
      _screen1Key.currentState!._controller.reset();
    } else if (page == 1 && _screen2Key.currentState != null) {
      _screen2Key.currentState!._safariController.reset();
    } else if (page == 2 && _screen3Key.currentState != null) {
      _screen3Key.currentState!._controller.reset();
    }

    setState(() {
      _currentPage = page;
    });

    // Start animations after rebuild completes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (page == 0 && _screen1Key.currentState != null) {
        _screen1Key.currentState!._restartAnimation();
      } else if (page == 1 && _screen2Key.currentState != null) {
        _screen2Key.currentState!._restartAnimation();
      } else if (page == 2 && _screen3Key.currentState != null) {
        _screen3Key.currentState!._restartAnimation();
      }
    });
  }

  void _onContinue() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(showNotificationDialog: true),
        ),
      );
    }
  }

  void _onSkip() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(showNotificationDialog: true),
      ),
    );
  }

  // Calculate dynamic positioning based on page position
  double _getTopPosition() {
    // ✅ Lock screen 2 and 3 positions so they never shift during transition
    if (_pagePosition >= 1.0 && _pagePosition <= 3.0) {
      return 0;
    }
    return 0;
  }

  double _getBottomPosition() {
    // ✅ Lock screen 2 and 3 bottom positions during transition
    if (_pagePosition >= 1.0 && _pagePosition <= 3.0) {
      return 250.px;
    }

    if (_pagePosition < 1.0) {
      double progress = _pagePosition;
      return 280.px + (250.px - 280.px) * progress;
    } else if (_pagePosition > 3.0) {
      double progress = _pagePosition - 3.0;
      return 250.px + (260.px - 250.px) * progress;
    }
    return 280.px;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: _currentPage == 3 ? null : AppColors.backgroundGradient,
          color: _currentPage == 3 ? Colors.black : null,
        ),
        child: Stack(
          children: [
            // Page View with Images - Using dynamic positioning
            Positioned(
              top: _getTopPosition(),
              left: 0,
              right: 0,
              bottom: _getBottomPosition(),
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  // Force widgets to rebuild when returning to a page
                  // by using UniqueKey when controller is at reset position
                  Widget child;

                  // SPECIAL CASE: lock screen 2 and 3 into fixed areas
                  if (index == 1 || index == 2) {
                    child = Column(
                      key: index == _currentPage ? ValueKey('page_$index') : null,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        SizedBox(height: 2.h),
                        SizedBox(
                          height: 55.h,
                          width: double.infinity,
                          child: index == 1 ? _buildSecondScreen() : _buildThirdScreen(),
                        ),
                        const Spacer(),
                      ],
                    );
                  } else {
                    // For other pages keep your original builders
                    if (index == 0) {
                      child = _buildFirstScreen();
                    } else if (index == 3) {
                      child = _buildFourthScreen();
                    } else {
                      // fallback
                      child = Center(child: Image.asset(_pages[index].imagePath));
                    }
                  }

                  return child;
                },
              )
            ),

            // Bottom Container
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: _currentPage == 3
                    ? Device.height > 810
                    ? 41.h
                    : 42.h
                    : 43.7.h,
                decoration: BoxDecoration(
                  color: _currentPage == 3
                      ? Colors.black
                      : AppColors.bottomContainerColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20.px),
                    topRight: Radius.circular(20.px),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    left: 2.w,
                    right: 2.w,
                    top:  3.5.h,
                    bottom: _currentPage == 3 ? 0.3.h : 0.h,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // TOP CONTENT SECTION
                      Column(
                        children: [
                          Padding(
                            padding: _currentPage == 3 ? const EdgeInsets.only(top: 40) : EdgeInsets.zero,
                            child: Text(
                              _pages[_currentPage].title,
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge
                                  ?.copyWith(
                                height: 1,
                                letterSpacing: -32.px * 0.02,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          if (_currentPage != 3) ...[
                            Text(
                              _pages[_currentPage].description,
                              style: Theme.of(context)
                                  .textTheme
                                  .displayMedium
                                  ?.copyWith(
                                color: AppColors.secondaryTextColor,
                                height: 1,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 3.h),
                          ] else ...[
                            SizedBox(height: Device.height > 810 ? 0.4.h : 1.6.h),
                          ],
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              _pages.length,
                                  (index) => AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: EdgeInsets.symmetric(horizontal: 4.px),
                                width: 26.28.px,
                                height: 4.px,
                                decoration: BoxDecoration(
                                  color: _currentPage == index
                                      ? AppColors.activeIndicatorColor
                                      : AppColors.inactiveIndicatorColor,
                                  borderRadius: BorderRadius.circular(56.px),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: _currentPage == 3 ? 1.2.h : 5.5.h),
                          if (_currentPage == 3) ...[
                            SizedBox(height: Device.height > 870 ? 2.5.h : Device.height > 840 ? 2.4.h : Device.height > 810 ? 2.3.h : 2.h),

                            Text(
                              'Start 3-days free trial. Cancel anytime.',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                fontWeight: FontWeight.w400,
                                fontSize: 12.px,
                                height: 16 / 12,
                                letterSpacing: -0.02.px,
                                color: AppColors.primaryTextColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 0.2.h),
                          ],
                          GradientButton(
                            text: 'Continue',
                            onPressed: _onContinue,
                            showShimmer: _currentPage == 3 ? true : false,
                          ),
                          if (_currentPage == 3) ...[
                            SizedBox(height: 0.6.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset('assets/icons/apple_logo.svg'),
                                SizedBox(width: 1.w),
                                Text(
                                  'Secured with Apple',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                    fontSize: 12.px,
                                    height: 16 / 12,
                                    letterSpacing: -0.02,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),

                      // BOTTOM SECTION
                      Padding(
                        padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).padding.bottom),
                        child: Column(
                          children: [
                            if (_currentPage == 3) ...[
                              Container(
                                margin: EdgeInsets.only(left: 3.w),
                                child: footerLinkRow(context),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_currentPage != 3)
              Positioned(
                top: (76 / 844) * MediaQuery.of(context).size.height,
                right: 2.w,
                child: IgnorePointer(
                  ignoring: false,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        print("SKIP TAPPED");
                        _onSkip();
                      },
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          'Skip',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(height: 1, letterSpacing: 0),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              Positioned(
                top: (74 / 844) * MediaQuery.of(context).size.height,
                right: 2.w,
                child: CloseIcon(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            HomeScreen(showNotificationDialog: true),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFirstScreen() {
    return _AnimatedScreen1(
      key: _screen1Key,
      imagePath: _pages[0].imagePath,
    );
  }

  Widget _buildSecondScreen() {
    return _AnimatedScreen2(
      key: _screen2Key,
      imagePath: _pages[1].imagePath,
    );
  }

  Widget _buildThirdScreen() {
    return _AnimatedScreen3(
      key: _screen3Key,
      imagePath: _pages[2].imagePath,
    );
  }

  Widget _buildFourthScreen() {
    return _AnimatedScreen4(
      key: const ValueKey('screen4'),
      imagePath: _pages[3].imagePath,
    );
  }
}

// First Screen Animation (unchanged)
class _AnimatedScreen1 extends StatefulWidget {
  final String imagePath;

  const _AnimatedScreen1({Key? key, required this.imagePath}) : super(key: key);

  @override
  State<_AnimatedScreen1> createState() => _AnimatedScreen1State();
}

class _AnimatedScreen1State extends State<_AnimatedScreen1>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
      value: 0.0, // Ensure it starts at 0
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Cubic(0.45, 1.45, 0.8, 1.0),
    );

    _startAnimation();
  }

  void _startAnimation() {
    if (_hasStarted) return;
    _hasStarted = true;

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  void _restartAnimation() {
    _hasStarted = false;
    // Controller is already reset in _onPageChanged, just start the animation
    _startAnimation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Clamp the value to prevent the overshoot curve from going outside 0.0-1.0
        final opacity = _animation.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          child: child,
        );
      },
      child: Image.asset(widget.imagePath),
    );
  }
}

// Second Screen Animation
class _AnimatedScreen2 extends StatefulWidget {
  final String imagePath;

  const _AnimatedScreen2({Key? key, required this.imagePath}) : super(key: key);

  @override
  State<_AnimatedScreen2> createState() => _AnimatedScreen2State();
}

class _AnimatedScreen2State extends State<_AnimatedScreen2>
    with TickerProviderStateMixin {
  late AnimationController _safariController;
  late Animation<Offset> _safariSlideAnimation;
  late Animation<double> _safariRotationAnimation;
  late Animation<double> _safariFadeAnimation;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();

    _safariController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
      value: 0.0, // Ensure it starts at 0
    );

    _safariSlideAnimation =
        Tween<Offset>(begin: const Offset(-1.5, 0), end: Offset.zero).animate(
          CurvedAnimation(parent: _safariController, curve: Curves.easeOut),
        );

    _safariRotationAnimation = Tween<double>(begin: -2.0 * 3.14159, end: 0.0)
        .animate(
      CurvedAnimation(parent: _safariController, curve: Curves.easeOut),
    );

    _safariFadeAnimation = CurvedAnimation(
      parent: _safariController,
      curve: Curves.easeIn,
    );

    _startAnimation();
  }

  void _startAnimation() {
    if (_hasStarted) return;
    _hasStarted = true;

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _safariController.forward();
      }
    });
  }

  void _restartAnimation() {
    _hasStarted = false;
    _startAnimation();
  }

  @override
  void dispose() {
    _safariController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 11.h,
          child: Image.asset(
            widget.imagePath,
            width: 90.2.w,
            height: 42.2.h,
            fit: BoxFit.contain,
          ),
        ),

        // Safari icon animation
        Positioned(
          top: 21.h,
          child: AnimatedBuilder(
            animation: _safariController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(
                  _safariSlideAnimation.value.dx * MediaQuery.of(context).size.width,
                  _safariSlideAnimation.value.dy * MediaQuery.of(context).size.height,
                ),
                child: Transform.rotate(
                  angle: _safariRotationAnimation.value,
                  child: Opacity(
                    opacity: _safariFadeAnimation.value.clamp(0.0, 1.0),
                    child: child,
                  ),
                ),
              );
            },
            child: Image.asset(
              'assets/images/safari.png',
              width: 48.7.w,
              height: 22.5.h,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    );
  }
}

// Third Screen Animation
class _AnimatedScreen3 extends StatefulWidget {
  final String imagePath;

  const _AnimatedScreen3({Key? key, required this.imagePath}) : super(key: key);

  @override
  State<_AnimatedScreen3> createState() => _AnimatedScreen3State();
}

class _AnimatedScreen3State extends State<_AnimatedScreen3>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _elementsFadeOut;
  late Animation<double> _logoFadeIn;
  late Animation<double> _shadowFadeIn;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
      value: 0.0, // Ensure it starts at 0
    );

    _elementsFadeOut = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _logoFadeIn = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _shadowFadeIn = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _startAnimation();
  }

  void _startAnimation() {
    if (_hasStarted) return;
    _hasStarted = true;

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  void _restartAnimation() {
    _hasStarted = false;
    // Controller is already reset in _onPageChanged, just start the animation
    _startAnimation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phoneWidth = 237.px;
    final phoneHeight = 485.px;

    return Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: [
        // Phone frame with fixed positioning
        Positioned(
          top: 11.h,
          child: SvgPicture.asset(
            'assets/images/phone_frame.svg',
            width: phoneWidth,
            height: phoneHeight,
            fit: BoxFit.none,
            alignment: Alignment.center,
          ),
        ),
        // Elements animation - Use AnimatedBuilder instead of FadeTransition
        Positioned(
          top: Device.height > 850 ? 5.h + phoneHeight * 0.3 : Device.height > 820 ? 5.h + phoneHeight * 0.3 : Device.height > 800 ? 3.h + phoneHeight * 0.3 : 2.h + phoneHeight * 0.3,
          child: AnimatedBuilder(
            animation: _elementsFadeOut,
            builder: (context, child) {
              return Opacity(
                opacity: _elementsFadeOut.value.clamp(0.0, 1.0),
                child: child,
              );
            },
            child: SvgPicture.asset(
              'assets/images/onbarding3_1.svg',
              width: phoneWidth * 0.88,
              //height: phoneHeight * 0.45,
            ),
          ),
        ),
        // Logo animation
        Positioned(
          top: Device.height > 850 ? 7.h + phoneHeight * 0.2 : Device.height > 820 ? 5.h + phoneHeight * 0.2 :
          3.5.h + phoneHeight * 0.2,
          child: AnimatedBuilder(
            animation: _logoFadeIn,
            builder: (context, child) {
              return Opacity(
                opacity: _logoFadeIn.value.clamp(0.0, 1.0),
                child: child,
              );
            },
            child: Image.asset(
              'assets/images/mockup_logo.png',
            ),
          ),
        ),
        // Shadow animation
        Positioned(
          top: Device.height > 850 ? 7.h + phoneHeight * 0.7 : Device.height > 820 ? 5.h + phoneHeight * 0.7 : 3.h + phoneHeight * 0.7,
          child: AnimatedBuilder(
            animation: _shadowFadeIn,
            builder: (context, child) {
              return Opacity(
                opacity: _shadowFadeIn.value.clamp(0.0, 1.0),
                child: child,
              );
            },
            child: Image.asset(
              'assets/images/shadow.png',
            ),
          ),
        ),
      ],
    );
  }
}

// Fourth Screen Animation (unchanged)
class _AnimatedScreen4 extends StatefulWidget {
  final String imagePath;

  const _AnimatedScreen4({Key? key, required this.imagePath}) : super(key: key);

  @override
  State<_AnimatedScreen4> createState() => _AnimatedScreen4State();
}

class _AnimatedScreen4State extends State<_AnimatedScreen4>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Gradient Eclipse + Thumb GIF
          SizedBox(
            width: 100.w,
            height: Device.height > 890 ? 29.h : Device.height > 840 ? 31.h : 31.h,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.hardEdge,
              children: [
                SizedBox(
                  width: 100.w,
                  height: 30.h,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: 0,
                        left: 12.w,
                        child: Transform.rotate(
                          angle: -22 * 3.14159 / 180,
                          child: Stack(
                            children: [
                              // Main gradient ellipse with blur
                              ImageFiltered(
                                imageFilter: ImageFilter.blur(
                                  sigmaX: 40,
                                  sigmaY: 40,
                                  tileMode: TileMode.decal,
                                ),
                                child: Container(
                                  width:
                                  MediaQuery.of(context).size.width * 0.75,
                                  height: MediaQuery.of(context).size.height *
                                      0.23,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                      Radius.elliptical(
                                        MediaQuery.of(context).size.width * 0.4,
                                        MediaQuery.of(context).size.height * 0.12,
                                      ),
                                    ),
                                    gradient: RadialGradient(
                                      center: Alignment(0.8, 0.9),
                                      focal: Alignment(0.3, 0),
                                      focalRadius: 0.1,
                                      radius: 2,
                                      colors: [
                                        Color(0xFF670097),
                                        Color(0xFF1CC2F0),
                                      ],
                                      stops: [0.0, 1],
                                      transform: GradientRotation(-22 * 3.14159 / 180),

                                    ),
                                  ),
                                ),
                              ),
                              // Inner shadow layer
                              Container(
                                width: MediaQuery.of(context).size.width * 0.75,
                                height:
                                MediaQuery.of(context).size.height * 0.21,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.all(
                                    Radius.elliptical(
                                      MediaQuery.of(context).size.width * 0.8,
                                      MediaQuery.of(context).size.height * 0.4,
                                    ),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0x4D855088),
                                      blurRadius: 250,
                                      spreadRadius: 60,
                                      offset: Offset(60, 60),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Thumb GIF on top, centered
                      Positioned(
                        top: 20.px,
                        child: Lottie.asset(
                          widget.imagePath,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
              _buildFeatureItem('assets/icons/remove.svg', 'Remove ads'),
            ],
          ),
        ],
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
}

class OnboardingData {
  final String title;
  final String description;
  final String imagePath;

  OnboardingData({
    required this.title,
    required this.description,
    required this.imagePath,
  });
}