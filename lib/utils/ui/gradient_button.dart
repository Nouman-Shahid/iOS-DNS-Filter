import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:adblocker/Theme/app_colors.dart';

class GradientButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final double? width;
  final double? height;
  final bool showShimmer; // Add this to control shimmer on last slide

  const GradientButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.width,
    this.height,
    this.showShimmer = false, // Default false for other slides
  }) : super(key: key);

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 3000), // Changed from 10000 to 3000
    );

    _shimmerAnimation = Tween<double>(
      begin: -1.5,
      end: 1.5,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));

    if (widget.showShimmer) {
      // Start animation after a brief delay and repeat
      Future.delayed(Duration(milliseconds: 1500), () {
        if (mounted) {
          _shimmerController.repeat(period: Duration(seconds: 3)); // Changed from 5 to 3
        }
      });
    }
  }

  @override
  void didUpdateWidget(GradientButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showShimmer && !oldWidget.showShimmer) {
      _shimmerController.repeat(period: Duration(seconds: 3)); // Changed from 2 to 3
    } else if (!widget.showShimmer && oldWidget.showShimmer) {
      _shimmerController.stop();
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 366.px,
      height: 72.px,
      decoration: BoxDecoration(
        gradient: AppColors.buttonGradient,
        borderRadius: BorderRadius.circular(14.px),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.px),
        child: Stack(
          children: [
            // Button content
            InkWell(
              onTap: widget.onPressed,
              borderRadius: BorderRadius.circular(14.px),
              child: Container(
                margin: EdgeInsets.zero,
                padding: EdgeInsets.symmetric(
                  horizontal: 20.px,
                  vertical: 14.px,
                ),
                alignment: Alignment.center,
                child: Text(
                  widget.text,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    height: 22.px / 22.px,
                    letterSpacing: -0.41.px,
                  ),
                ),
              ),
            ),
            // Shimmer effect overlay (only visible on last slide)
            if (widget.showShimmer)
              AnimatedBuilder(
                animation: _shimmerAnimation,
                builder: (context, child) {
                  return Positioned.fill(
                    child: Transform.translate(
                      offset: Offset(_shimmerAnimation.value * 400.px, 0),
                      child: Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001) // perspective
                          ..rotateZ(-70 * 3.14159 / 180), // Right leaning skew
                        alignment: Alignment.center,
                        child: Container(
                          width: 120.px,
                          height: 200.px, // Taller to cover button vertically
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.white.withOpacity(0.3), // Very subtle
                                Colors.white.withOpacity(0.45), // Thick line peak
                                Colors.white.withOpacity(0.5), // Brightest point
                                Colors.white.withOpacity(0.45),
                                Colors.white.withOpacity(0.3),
                                Colors.transparent,
                                Colors.white.withOpacity(0.3), // Thin line
                                Colors.white.withOpacity(0.45),
                                Colors.white.withOpacity(0.3),
                                Colors.transparent,
                              ],
                              stops: [
                                0.05,
                                0.1,
                                0.15,
                                0.35,
                                0.5,
                                0.55,
                                0.65,
                                0.75,
                                0.85,
                                0.95,
                                1.0
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}