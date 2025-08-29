import 'package:flutter/material.dart';
import '../../core/utils/size_utils.dart';
import 'shimmer_wrapper.dart';

/// A specialized shimmer component for carousel/slider loading states
/// Perfect for category carousels, service carousels, and horizontal content
class ShimmerCarousel extends StatelessWidget {
  final double height;
  final double itemWidth;
  final int itemCount;
  final EdgeInsetsGeometry? padding;
  final double spacing;
  final bool showBottomLabels;
  final double borderRadius;

  const ShimmerCarousel({
    super.key,
    this.height = 200.0,
    this.itemWidth = 160.0,
    this.itemCount = 3,
    this.padding,
    this.spacing = 12.0,
    this.showBottomLabels = true,
    this.borderRadius = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: padding ?? EdgeInsets.symmetric(horizontal: 16.h),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (context, index) => SizedBox(width: spacing),
        itemBuilder: (context, index) {
          return ShimmerCarouselItem(
            width: itemWidth,
            height: height,
            showBottomLabel: showBottomLabels,
            borderRadius: borderRadius,
          );
        },
      ),
    );
  }
}

/// Individual item for shimmer carousel
class ShimmerCarouselItem extends StatelessWidget {
  final double width;
  final double height;
  final bool showBottomLabel;
  final double borderRadius;

  const ShimmerCarouselItem({
    super.key,
    required this.width,
    required this.height,
    this.showBottomLabel = true,
    this.borderRadius = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ShimmerWrapper(
        child: Column(
          children: [
            // Main image/content area
            Expanded(
              flex: showBottomLabel ? 7 : 10,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            
            // Bottom label area
            if (showBottomLabel) ...[
              SizedBox(height: 8.v),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Container(
                      height: 12.v,
                      width: width * 0.8,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    SizedBox(height: 4.v),
                    Container(
                      height: 10.v,
                      width: width * 0.6,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Specialized shimmer for category carousel
class ShimmerCategoryCarousel extends StatelessWidget {
  final double height;

  const ShimmerCategoryCarousel({
    super.key,
    this.height = 190.0,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerCarousel(
      height: height,
      itemWidth: 160,
      itemCount: 3,
      showBottomLabels: true,
      borderRadius: 17,
    );
  }
}

/// Specialized shimmer for services carousel
class ShimmerServicesCarousel extends StatelessWidget {
  final double height;

  const ShimmerServicesCarousel({
    super.key,
    this.height = 200.0,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerCarousel(
      height: height,
      itemWidth: 105,
      itemCount: 4,
      showBottomLabels: true,
      borderRadius: 12,
    );
  }
}

/// A circular shimmer carousel for profile images or circular content
class ShimmerCircularCarousel extends StatelessWidget {
  final double height;
  final double itemSize;
  final int itemCount;
  final EdgeInsetsGeometry? padding;

  const ShimmerCircularCarousel({
    super.key,
    this.height = 100.0,
    this.itemSize = 80.0,
    this.itemCount = 4,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: padding ?? EdgeInsets.symmetric(horizontal: 16.h),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (context, index) => SizedBox(width: 16.h),
        itemBuilder: (context, index) {
          return ShimmerWrapper(
            child: Column(
              children: [
                Container(
                  width: itemSize,
                  height: itemSize,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(height: 8.v),
                Container(
                  height: 8.v,
                  width: itemSize * 0.7,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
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