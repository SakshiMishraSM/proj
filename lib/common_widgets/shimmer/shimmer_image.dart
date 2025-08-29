import 'package:flutter/material.dart';
import 'shimmer_wrapper.dart';

/// A shimmer placeholder for images that provides a better loading experience
/// than traditional circular progress indicators
class ShimmerImage extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;
  final Color? shimmerColor;

  const ShimmerImage({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 0.0,
    this.fit = BoxFit.cover,
    this.shimmerColor,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerWrapper(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: shimmerColor ?? Colors.grey[300],
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Base shimmer background
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
            // Subtle image icon overlay
            Icon(
              Icons.image_outlined,
              size: (width != null && height != null) 
                ? (width! < height! ? width! * 0.3 : height! * 0.3).clamp(16.0, 64.0)
                : 32.0,
              color: Colors.grey[400]?.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// A circular shimmer placeholder for profile images and avatars
class ShimmerCircularImage extends StatelessWidget {
  final double radius;
  final Color? shimmerColor;

  const ShimmerCircularImage({
    super.key,
    this.radius = 20.0,
    this.shimmerColor,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerWrapper(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: shimmerColor ?? Colors.grey[300],
        child: Icon(
          Icons.person_outline,
          size: radius * 0.8,
          color: Colors.grey[400]?.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

/// A shimmer placeholder specifically designed for card images
/// with rounded corners and proper aspect ratios
class ShimmerCardImage extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final double aspectRatio;
  final EdgeInsetsGeometry? margin;

  const ShimmerCardImage({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 12.0,
    this.aspectRatio = 1.0,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ShimmerWrapper(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            child: Center(
              child: Icon(
                Icons.image_outlined,
                size: 32.0,
                color: Colors.grey[400]?.withValues(alpha: 0.6),
              ),
            ),
          ),
        ),
      ),
    );
  }
}