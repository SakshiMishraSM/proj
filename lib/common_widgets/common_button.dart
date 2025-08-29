import 'package:flutter/material.dart';
import '../../core/theme/theme_helper.dart';

class CommonButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;
  final double? width;
  final Color? backgroundColor;
  final Color? disabledColor;
  final Color? loadingIndicatorColor;
  final double borderRadius;

  const CommonButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.height = 48,
    this.width,
    this.backgroundColor,
    this.disabledColor,
    this.loadingIndicatorColor = Colors.white,
    this.borderRadius = 25,
  });

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();
    final effectiveBgColor = backgroundColor ?? themeHelper.primaryColor;
    final effectiveDisabledColor = disabledColor ?? effectiveBgColor.withValues(alpha: 0.7);

    return SizedBox(
      width: width ?? double.infinity, // Allow custom width or full width
      height: height,
      child: Semantics(
        button: true,
        enabled: !isLoading && onPressed != null,
        label: isLoading ? 'Loading $text' : text,
        hint: isLoading ? 'Please wait' : 'Tap to $text',
        child: ElevatedButton(
          onPressed: (isLoading || onPressed == null) ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: effectiveBgColor,
          disabledBackgroundColor: effectiveDisabledColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          elevation: 0,
          // Add splash effect for better feedback
          foregroundColor: Colors.white,
          splashFactory: InkRipple.splashFactory,
          // Add visual feedback when pressed
          enableFeedback: true,
          // iOS-specific padding
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Builder(
          builder: (context) {
            if (isLoading) {
              return SizedBox(
                height: height * 0.4,
                width: height * 0.4,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                      loadingIndicatorColor ?? Colors.white),
                ),
              );
            }
            return Text(
              text,
              style: themeHelper.buttonTextStyle.copyWith(
                fontSize: 16, // Ensure consistent font size
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          },
        ),
        ),
      ),
    );
  }
}