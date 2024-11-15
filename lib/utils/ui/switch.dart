import 'package:adblocker/data/repository/preference_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Theme/app_colors.dart';
import '../../main.dart';
import '../../modules/home/providers/home_state_providers.dart';
import '../../modules/home/providers/safari_content_blocker_provider.dart';

class CustomToggleSwitch extends ConsumerStatefulWidget {
  final ValueChanged<bool>? onChanged;

  const CustomToggleSwitch({
    Key? key,
    this.onChanged,
  }) : super(key: key);

  @override
  ConsumerState<CustomToggleSwitch> createState() => _CustomToggleSwitchState();
}

class _CustomToggleSwitchState extends ConsumerState<CustomToggleSwitch>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _positionAnimation;
  late Animation<Color?> _colorAnimation;
  bool _isProcessing = false;
  int? previousIndex;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _positionAnimation = Tween<double>(
      begin: -30,
      end: 55,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _colorAnimation = ColorTween(
      begin: AppColors.inactiveSwitchColor,
      end: AppColors.activeSwitchColor,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggle() async {
    if (_isProcessing) return; // Prevent multiple simultaneous toggles
    _isProcessing = true;

    try {
      final currentIndex = ref.read(navigationIndexProvider);
      final isSafariMode = currentIndex == 0;

      if (isSafariMode) {
        final currentState = ref.read(safariContentBlockerProvider);
        final newValue = !currentState.isEnabled;

        print(
            'Toggle Safari Content Blocker: ${currentState.isEnabled} -> $newValue');

        widget.onChanged?.call(newValue);
      } else {
        final currentValue = ref.read(toggleDNSStateProvider);
        final newValue = !currentValue;

        print('Toggle DNS: $currentValue -> $newValue');

        await ref.read(toggleDNSStateProvider.notifier).toggle(newValue);
        widget.onChanged?.call(newValue);
      }
    } catch (e) {
      print('Error toggling: $e');
    } finally {
      _isProcessing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(navigationIndexProvider);
    final isSafariMode = currentIndex == 0;

    final bool isEnabled = isSafariMode
        ? ref.watch(safariContentBlockerProvider).isEnabled
        : ref.watch(toggleDNSStateProvider);

    final isLoading = isSafariMode
        ? ref.watch(safariContentBlockerProvider).isLoading
        : false;

    ref.listen<int>(navigationIndexProvider, (previous, next) {
      if (previous != null && previous != next) {
        print('Navigation changed: $previous -> $next');
        Future.microtask(() {
          ref.read(toggleSafariStateProvider.notifier).forceRefresh();
          ref.read(toggleDNSStateProvider.notifier).forceRefresh();
        });
      }
    });

    if (previousIndex != currentIndex) {
      previousIndex = currentIndex;
      _animationController.value = isEnabled ? 1.0 : 0.0;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_isProcessing) {
          if (isEnabled && _animationController.value != 1.0) {
            _animationController.forward();
          } else if (!isEnabled && _animationController.value != 0.0) {
            _animationController.reverse();
          }
        }
      });
    }
    return GestureDetector(
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return SizedBox(
            width: 106.37,
            height: 60.28,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 106.37,
                  height: 60.28,
                  decoration: BoxDecoration(
                    color: _colorAnimation.value,
                    borderRadius: BorderRadius.circular(300.89),
                  ),
                ),
                Positioned(
                  left: _positionAnimation.value,
                  top: -5.32,
                  child: Container(
                    width: 73.28,
                    height: 73.28,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(300.89),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0x80040404),
                          offset: const Offset(3.55, 6.02),
                          blurRadius: 12.04,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Center(
                      child: isEnabled
                          ? SvgPicture.string(
                              '''<svg width="33" height="33" viewBox="0 0 33 33" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M13.0054 32.2976C11.7089 32.2976 10.648 31.7477 9.7052 30.5296L0.903932 19.4494C0.314498 18.6635 0 17.8776 0 17.0525C0 15.206 1.41457 13.7915 3.18287 13.7915C4.36141 13.7915 5.34379 14.3413 6.09014 15.363L12.8485 24.2038L26.2861 1.7681C26.9148 0.667924 27.9756 0 29.0757 0C30.9225 0 32.4155 1.29659 32.4155 3.02542C32.4155 3.92902 31.9049 4.83295 31.5119 5.46161L16.1487 30.4904C15.4024 31.6689 14.3023 32.2976 13.0054 32.2976Z" fill="#24BC16"/>
</svg>''',
                            )
                          : SvgPicture.asset('assets/icons/cross.svg'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
