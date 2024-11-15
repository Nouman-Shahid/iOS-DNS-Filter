import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../Theme/app_colors.dart';

/// A highly customizable dialog widget with iOS-style appearance
///
/// Features:
/// - Blur background effect
/// - Gradient container with optional border glow
/// - Single or dual button layout
/// - Static factory methods for common dialog types
class CustomDialog extends StatelessWidget {
  // Content properties
  final String? title;
  final String? message;
  final Widget? customContent;

  // Button properties
  final String? primaryButtonText;
  final String? secondaryButtonText;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;

  // Styling properties
  final Color? primaryButtonColor;
  final Color? secondaryButtonColor;
  final FontWeight? primaryButtonWeight;
  final FontWeight? secondaryButtonWeight;
  final List<Color>? backgroundGradient;
  final Color? dividerColor;

  // Behavior properties
  final bool barrierDismissible;
  final bool showDivider;
  final bool showBorder;
  final bool autoDismiss;

  // Screen dimensions
  final double screenWidth;
  final double screenHeight;

  const CustomDialog({
    Key? key,
    this.title,
    this.message,
    this.customContent,
    this.primaryButtonText,
    this.secondaryButtonText,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
    this.primaryButtonColor,
    this.secondaryButtonColor,
    this.primaryButtonWeight,
    this.secondaryButtonWeight,
    this.backgroundGradient,
    this.dividerColor,
    this.barrierDismissible = false,
    this.showDivider = true,
    this.showBorder = false,
    this.autoDismiss = true,
    required this.screenWidth,
    required this.screenHeight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
        child: Container(
          width: (270 / 390) * screenWidth,
          height: (140 / 844) * screenHeight,
          decoration: _buildDialogDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildContent(context),
              if (_shouldShowDivider) _buildDivider(),
              if (_hasButtons) _buildButtonSection(context),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI Building Methods ---

  BoxDecoration _buildDialogDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: backgroundGradient ?? [
          const Color(0x1A3F3636),
          const Color(0x701A1919),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      borderRadius: BorderRadius.circular(14),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (customContent != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 24),
        child: customContent,
      );
    }

    if (title == null && message == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 24),
      child: Column(
        children: [
          if (title != null) _buildTitle(context),
          if (title != null && message != null) SizedBox(height: 1.h),
          if (message != null) _buildMessage(context),
          if (title != null && message != null) SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      title!,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        height: 22 / 17,
        letterSpacing: -0.41,
        color: AppColors.primaryTextColor,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildMessage(BuildContext context) {
    return Text(
      message!,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontSize: 13.px,
        height: 18 / 13,
        letterSpacing: -0.08,
        color: AppColors.primaryTextColor,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 0.5,
      color: dividerColor ?? AppColors.dividerColor,
    );
  }

  Widget _buildButtonSection(BuildContext context) {
    if (primaryButtonText != null && secondaryButtonText == null) {
      return _buildButton(
        context,
        text: primaryButtonText!,
        onPressed: onPrimaryPressed,
        color: primaryButtonColor ?? AppColors.primaryTextColor,
        weight: primaryButtonWeight ?? FontWeight.w600,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(14),
          bottomRight: Radius.circular(14),
        ),
        isFullWidth: true,
      );
    }

    if (primaryButtonText != null && secondaryButtonText != null) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _buildButton(
                context,
                text: secondaryButtonText!,
                onPressed: onSecondaryPressed,
                color: secondaryButtonColor ?? AppColors.primaryTextColor,
                weight: secondaryButtonWeight ?? FontWeight.w400,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(14),
                ),
                isFullWidth: false,
              ),
            ),
            Container(
              width: 0.5,
              color: dividerColor ?? AppColors.dividerColor,
            ),
            Expanded(
              child: _buildButton(
                context,
                text: primaryButtonText!,
                onPressed: onPrimaryPressed,
                color: primaryButtonColor ?? Colors.white,
                weight: primaryButtonWeight ?? FontWeight.w600,
                borderRadius: const BorderRadius.only(
                  bottomRight: Radius.circular(14),
                ),
                isFullWidth: false,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildButton(
      BuildContext context, {
        required String text,
        required VoidCallback? onPressed,
        required Color color,
        required FontWeight weight,
        required BorderRadius borderRadius,
        bool isFullWidth = true,
      }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _handleButtonTap(context, onPressed),
        borderRadius: borderRadius,
        child: Container(
          width: isFullWidth ? double.infinity : null,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            text,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              height: 22 / 17,
              letterSpacing: -0.41,
              color: color,
              fontWeight: weight,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  // --- Helper Methods ---

  void _handleButtonTap(BuildContext context, VoidCallback? onPressed) {
    try {
      onPressed?.call();
    } catch (_) {
      // Swallow exceptions to keep dialog stable
    }

    if (autoDismiss && (ModalRoute.of(context)?.isCurrent ?? false)) {
      try {
        Navigator.of(context).pop();
      } catch (_) {
        // Ignore pop failures if route already gone
      }
    }
  }

  bool get _hasButtons =>
      primaryButtonText != null || secondaryButtonText != null;

  bool get _shouldShowDivider => showDivider && _hasButtons;

  // --- Static Factory Methods ---

  /// Shows a confirmation dialog with custom styling
  static Future<void> showConfirmation(
      BuildContext context, {
        String? title,
        required String message,
        String confirmText = 'Confirm',
        String cancelText = 'Cancel',
        VoidCallback? onConfirm,
        VoidCallback? onCancel,
        Color? primaryButtonColor,
        Color? secondaryButtonColor,
        FontWeight? primaryButtonWeight,
        FontWeight? secondaryButtonWeight,
        List<Color>? backgroundGradient,
        bool barrierDismissible = true,
        bool showBorder = false,
      }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black.withOpacity(0.95),
      builder: (BuildContext context) {
        return CustomDialog(
          title: title,
          message: message,
          primaryButtonText: confirmText,
          secondaryButtonText: cancelText,
          onPrimaryPressed: onConfirm,
          onSecondaryPressed: onCancel,
          primaryButtonColor: primaryButtonColor ?? Colors.white,
          secondaryButtonColor:
          secondaryButtonColor ?? AppColors.primaryTextColor,
          primaryButtonWeight: primaryButtonWeight,
          secondaryButtonWeight: secondaryButtonWeight,
          backgroundGradient: backgroundGradient,
          showBorder: showBorder,
          screenWidth: screenWidth,
          screenHeight: screenHeight,
        );
      },
    );
  }

  /// Shows a notification permission dialog with iOS-style appearance
  static Future<void> showNotificationPermission(
      BuildContext context, {
        required String appName,
        VoidCallback? onAllow,
        VoidCallback? onDontAllow,
      }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return showConfirmation(
      context,
      title: '"$appName" Would Like to Send You Notifications',
      message:
      'Notifications may include alerts, sounds, and icon badges. These can be configured in Settings.',
      confirmText: 'Allow',
      cancelText: "Don't Allow",
      onConfirm: onAllow,
      onCancel: onDontAllow,
      primaryButtonColor: const Color(0xFF0A84FF), // iOS blue
      secondaryButtonColor: Colors.white,
      primaryButtonWeight: FontWeight.w600,
      secondaryButtonWeight: FontWeight.w400,
      backgroundGradient: [
        const Color(0xFF1A1919).withOpacity(0.44),
        const Color(0xFF3F3636).withOpacity(0.1),
      ],
      barrierDismissible: false,
      showBorder: true,
    );
  }

  /// Shows an error dialog
  static Future<void> showError(
      BuildContext context, {
        String title = 'Oops!',
        String message = 'Something went wrong',
        String buttonText = 'Try Again',
        VoidCallback? onTryAgain,
      }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.95),
      builder: (BuildContext context) {
        return ErrorDialog(
          title: title,
          message: message,
          buttonText: buttonText,
          onTryAgain: onTryAgain,
        );
      },
    );
  }

  /// Shows a success dialog
  static Future<void> showSuccess(
      BuildContext context, {
        String title = 'Success',
        String message = 'Operation completed successfully',
        String buttonText = 'OK',
        Future<void> Function()? onConfirm,
      }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.95),
      builder: (BuildContext context) {
        return CustomDialog(
          title: title,
          message: message,
          primaryButtonText: buttonText,
          onPrimaryPressed: () async {
            await onConfirm?.call();
          },
          primaryButtonColor: Colors.white,
          screenWidth: screenWidth,
          screenHeight: screenHeight,
        );
      },
    );
  }
}

/// Error dialog with special styling and behavior
class ErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback? onTryAgain;

  const ErrorDialog({
    Key? key,
    this.title = 'Oops!',
    this.message = 'Something went wrong',
    this.buttonText = 'Try Again',
    this.onTryAgain,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 50),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          boxShadow: [
            BoxShadow(
              color: Colors.white.withOpacity(0.08),
              spreadRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title.isNotEmpty || message.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 24,
                  ),
                  child: Column(
                    children: [
                      if (title.isNotEmpty)
                        Text(
                          title,
                          style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                            height: 22 / 17,
                            letterSpacing: -0.41,
                            color: AppColors.primaryTextColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      if (title.isNotEmpty && message.isNotEmpty)
                        SizedBox(height: 2.h),
                      if (message.isNotEmpty)
                        Text(
                          message,
                          style:
                          Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontSize: 13.px,
                            height: 18 / 13,
                            letterSpacing: -0.08,
                            color: AppColors.primaryTextColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
              Container(height: 1, color: Colors.grey.withOpacity(0.3)),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Navigator.of(context, rootNavigator: true).pop();
                    final navigator = Navigator.of(context, rootNavigator: true);
                    if (navigator.canPop()) {
                      Future.delayed(const Duration(milliseconds: 100), () {
                        navigator.pop();
                      });
                    }
                    onTryAgain?.call();
                  },
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 11,
                      horizontal: 8,
                    ),
                    child: Text(
                      buttonText,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        height: 22 / 17,
                        letterSpacing: -0.41,
                        color: AppColors.primaryTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}