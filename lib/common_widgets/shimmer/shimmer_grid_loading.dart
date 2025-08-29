import 'package:flutter/material.dart';
import 'shimmer_grid_card.dart';

/// A complete shimmer loading state for grid layouts
/// Provides a full-screen shimmer effect that matches the actual grid structure
class ShimmerGridLoading extends StatelessWidget {
  final int crossAxisCount;
  final double childAspectRatio;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final EdgeInsetsGeometry padding;
  final int shimmerItemCount;
  final bool showBottomSection;
  final double borderRadius;

  const ShimmerGridLoading({
    super.key,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.8,
    this.crossAxisSpacing = 16.0,
    this.mainAxisSpacing = 16.0,
    this.padding = const EdgeInsets.all(16.0),
    this.shimmerItemCount = 6,
    this.showBottomSection = true,
    this.borderRadius = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(), // Disable scrolling
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: crossAxisSpacing,
          mainAxisSpacing: mainAxisSpacing,
        ),
        itemCount: shimmerItemCount,
        itemBuilder: (context, index) {
          return ShimmerGridCard(
            aspectRatio: childAspectRatio,
            showBottomSection: showBottomSection,
            borderRadius: borderRadius,
          );
        },
      ),
    );
  }
}

/// A responsive shimmer grid that adapts to screen size
/// Perfect for favorites screen that changes column count based on screen width
class ResponsiveShimmerGrid extends StatelessWidget {
  final double childAspectRatio;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final EdgeInsetsGeometry padding;
  final int shimmerItemCount;
  final bool showBottomSection;
  final double borderRadius;

  const ResponsiveShimmerGrid({
    super.key,
    this.childAspectRatio = 0.75,
    this.crossAxisSpacing = 16.0,
    this.mainAxisSpacing = 16.0,
    this.padding = const EdgeInsets.all(16.0),
    this.shimmerItemCount = 6,
    this.showBottomSection = true,
    this.borderRadius = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    // Determine column count based on screen width (same logic as favorites screen)
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 600 ? 3 : 2;

    return Padding(
      padding: padding,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: crossAxisSpacing,
          mainAxisSpacing: mainAxisSpacing,
        ),
        itemCount: shimmerItemCount,
        itemBuilder: (context, index) {
          return ShimmerGridCard(
            aspectRatio: childAspectRatio,
            showBottomSection: showBottomSection,
            borderRadius: borderRadius,
          );
        },
      ),
    );
  }
}

/// A horizontal shimmer loading for lists and carousels
class ShimmerHorizontalList extends StatelessWidget {
  final double itemWidth;
  final double itemHeight;
  final int itemCount;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final bool showBottomSection;

  const ShimmerHorizontalList({
    super.key,
    this.itemWidth = 160.0,
    this.itemHeight = 180.0,
    this.itemCount = 3,
    this.padding = const EdgeInsets.symmetric(horizontal: 16.0),
    this.spacing = 12.0,
    this.showBottomSection = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: itemHeight,
      padding: padding,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (context, index) => SizedBox(width: spacing),
        itemBuilder: (context, index) {
          return ShimmerGridCard(
            width: itemWidth,
            height: itemHeight,
            showBottomSection: showBottomSection,
          );
        },
      ),
    );
  }
}