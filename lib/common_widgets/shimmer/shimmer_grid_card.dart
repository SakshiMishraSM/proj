import 'package:flutter/material.dart';
import '../../core/utils/size_utils.dart';
import 'shimmer_wrapper.dart';

/// A shimmer card component designed for grid layouts
/// Matches the design of actual content cards in drafts and favorites screens
class ShimmerGridCard extends StatelessWidget {
  final double? width;
  final double? height;
  final double aspectRatio;
  final EdgeInsetsGeometry? margin;
  final bool showBottomSection;
  final double borderRadius;

  const ShimmerGridCard({
    super.key,
    this.width,
    this.height,
    this.aspectRatio = 0.8,
    this.margin,
    this.showBottomSection = true,
    this.borderRadius = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ShimmerWrapper(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main image area
              Expanded(
                flex: showBottomSection ? 7 : 10,
                child: ShimmerContainer(
                  width: double.infinity,
                  borderRadius: 0,
                  color: Colors.grey[300],
                ),
              ),
              
              // Bottom section with action buttons (if enabled)
              if (showBottomSection)
                Expanded(
                  flex: 3,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(8.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.4),
                        ],
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Title placeholder (smaller)
                        ShimmerContainer(
                          width: 60.h,
                          height: 12.v,
                          borderRadius: 6,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                        // Action button placeholder
                        ShimmerContainer(
                          width: 20.h,
                          height: 20.v,
                          borderRadius: 10,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ],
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

/// A simplified shimmer card for cleaner grid layouts
class ShimmerImageCard extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const ShimmerImageCard({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 12.0,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ShimmerWrapper(
        child: ShimmerContainer(
          width: double.infinity,
          height: double.infinity,
          borderRadius: borderRadius,
          color: Colors.grey[300],
        ),
      ),
    );
  }
}