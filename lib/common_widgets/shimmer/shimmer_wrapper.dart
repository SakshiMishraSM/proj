import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/theme_helper.dart';

/// A wrapper widget that provides themed shimmer effects for loading states
/// Uses the app's primary color scheme for consistent visual experience
class ShimmerWrapper extends StatelessWidget {
  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final bool enabled;

  const ShimmerWrapper({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return child;
    }

    final themeHelper = ThemeHelper();
    
    // Create shimmer colors based on the app's purple theme
    final effectiveBaseColor = baseColor ?? 
        themeHelper.primaryColor.withValues(alpha: 0.1);
    final effectiveHighlightColor = highlightColor ?? 
        themeHelper.primaryColor.withValues(alpha: 0.2);

    return Shimmer.fromColors(
      baseColor: effectiveBaseColor,
      highlightColor: effectiveHighlightColor,
      period: const Duration(milliseconds: 1500),
      child: child,
    );
  }
}

/// A simple shimmer container for basic shapes and placeholders
class ShimmerContainer extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;
  final Color? color;

  const ShimmerContainer({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8.0,
    this.margin,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? Colors.grey[300],
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}