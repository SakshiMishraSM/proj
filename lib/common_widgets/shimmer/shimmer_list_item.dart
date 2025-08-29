import 'package:flutter/material.dart';
import '../../core/utils/size_utils.dart';
import 'shimmer_wrapper.dart';

/// A shimmer component designed for list items and cards
/// Perfect for notifications, QR code lists, and other linear content
class ShimmerListItem extends StatelessWidget {
  final double? height;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final bool showLeadingIcon;
  final bool showTrailingIcon;
  final int textLineCount;
  final double borderRadius;

  const ShimmerListItem({
    super.key,
    this.height = 75.0,
    this.margin,
    this.padding,
    this.showLeadingIcon = true,
    this.showTrailingIcon = false,
    this.textLineCount = 2,
    this.borderRadius = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        minHeight: height ?? 75.0,
        maxHeight: (height ?? 75.0) + 10, // Allow 10px buffer for overflow
      ),
      margin: margin ?? EdgeInsets.symmetric(horizontal: 16.h, vertical: 8.v),
      padding: padding ?? EdgeInsets.all(14.h), // Reduced padding slightly
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ShimmerWrapper(
        child: Row(
          children: [
            // Leading icon/image
            if (showLeadingIcon)
              ShimmerContainer(
                width: 48.h,
                height: 48.v,
                borderRadius: 8,
                margin: EdgeInsets.only(right: 12.h),
              ),

            // Text content
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 2.v),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Main text line
                    Flexible(
                      child: ShimmerContainer(
                        height: 12.v,
                        width: double.infinity,
                        borderRadius: 4,
                        margin: EdgeInsets.only(bottom: 2.v),
                      ),
                    ),
                    // Additional text lines
                    for (int i = 1; i < textLineCount; i++)
                      Flexible(
                        child: ShimmerContainer(
                          height: 10.v,
                          width: (i == textLineCount - 1) ? 120.h : double.infinity,
                          borderRadius: 4,
                          margin: EdgeInsets.only(bottom: i < textLineCount - 1 ? 1.v : 0),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Trailing icon/action
            if (showTrailingIcon)
              ShimmerContainer(
                width: 24.h,
                height: 24.v,
                borderRadius: 12,
                margin: EdgeInsets.only(left: 12.h),
              ),
          ],
        ),
      ),
    );
  }
}

/// A specialized shimmer for notification items
class ShimmerNotificationItem extends StatelessWidget {
  final double? height;
  final EdgeInsetsGeometry? margin;

  const ShimmerNotificationItem({
    super.key,
    this.height = 90.0,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerListItem(
      height: height,
      margin: margin,
      showLeadingIcon: true,
      showTrailingIcon: true,
      textLineCount: 3,
      borderRadius: 12,
    );
  }
}

/// A specialized shimmer for service items
class ShimmerServiceItem extends StatelessWidget {
  final double? height;
  final EdgeInsetsGeometry? margin;

  const ShimmerServiceItem({
    super.key,
    this.height = 100.0,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      margin: margin ?? EdgeInsets.symmetric(horizontal: 8.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.h),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ShimmerWrapper(
        child: Column(
          children: [
            // Service icon area
            Expanded(
              flex: 6,
              child: ShimmerContainer(
                width: double.infinity,
                borderRadius: 16,
              ),
            ),
            // Service title area
            Expanded(
              flex: 2,
              child: Container(
                padding: EdgeInsets.all(8.h),
                child: ShimmerContainer(
                  height: 12.v,
                  width: double.infinity,
                  borderRadius: 4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}