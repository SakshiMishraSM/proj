import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/utils/size_utils.dart';

import '../../../common_widgets/common_container.dart';
import '../../../common_widgets/shimmer/shimmer_grid_loading.dart';
import '../../../common_widgets/shimmer/shimmer_image.dart';
import 'ListingModel.dart';

class HorizontalListing extends StatelessWidget {
  final String title;
  final List<ListingItem> items;
  final VoidCallback onViewAll;
  final Function(ListingItem) onItemTap;
  final Function(ListingItem) onItemLike;
  final RxSet<int> likedItemIds; // Add this parameter
  final bool isLoading;
  final double itemWidth;
  final double itemHeight;
  final Color? gradientStartColor;
  final Color? gradientEndColor;

  const HorizontalListing({
    super.key,
    required this.title,
    required this.items,
    required this.onViewAll,
    required this.onItemTap,
    required this.onItemLike,
    required this.likedItemIds, // Add this parameter
    this.isLoading = false,
    this.itemWidth = 160,
    this.itemHeight = 180,
    this.gradientStartColor,
    this.gradientEndColor,
  });

  @override
  Widget build(BuildContext context) {
    final RxInt currentIndex = 0.obs;

    // ✅ PERFORMANCE: RepaintBoundary for horizontal listing sections
    return RepaintBoundary(
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomTitleContainer(
              text: title,
              isLeftSided: true,
              startColor: gradientStartColor ?? const Color(0xFFAFF5FA),
              endColor:
              gradientEndColor ?? const Color.fromRGBO(252, 241, 250, 1),
            ),

            TextButton(
              onPressed: onViewAll,
              child: Text(
                'View All',
                style: TextStyle(
                  fontSize: 12.fSize,
                  color: const Color(0xFF391B82),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.v),
        if (isLoading)
          const ShimmerHorizontalList(
            itemWidth: 130,
            itemHeight: 190,
            itemCount: 4,
          )
        else if (items.isEmpty)
          const Center(child: Text('No items available'))
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final viewportFraction = _calculateViewportFraction(screenWidth);

              return CarouselSlider.builder(
                itemCount: items.length,
                options: CarouselOptions(
                  height: itemHeight.v,
                  viewportFraction: viewportFraction,
                  enableInfiniteScroll: true,
                  autoPlay: false,
                  autoPlayInterval: const Duration(seconds: 3),
                  autoPlayAnimationDuration: const Duration(milliseconds: 800),
                  autoPlayCurve: Curves.fastOutSlowIn,
                  enlargeCenterPage: false,
                  enlargeFactor: 0.2,
                  padEnds: true,
                  scrollDirection: Axis.horizontal,
                  onPageChanged: (index, reason) {
                    currentIndex.value = index;
                  },
                ),
                itemBuilder: (context, index, realIndex) {
                  return Obx(() => _ListingCard(
                    item: items[index],
                    onTap: () => onItemTap(items[index]),
                    onLike: () => onItemLike(items[index]),
                    width: itemWidth.h,
                    height: itemHeight.v,
                    isLiked: likedItemIds.contains(items[index].id), // Use reactive liked state
                  ));
                },
              );
            },
          ),
      ],
      ),
    );
  }

  double _calculateViewportFraction(double screenWidth) {
    // Card dimensions in logical pixels
    const double baseCardWidth = 160; // Base design width
    const double baseMargin = 8; // Base design margin

    // Calculate responsive dimensions
    final double cardWidth = baseCardWidth * (screenWidth / 360); // 360 = base screen width
    final double margin = baseMargin * (screenWidth / 360);

    // Return ratio of (card + margin) to screen width with limits
    return ((cardWidth + margin) / screenWidth).clamp(0.25, 0.35);
  }
}

class _ListingCard extends StatelessWidget {
  final ListingItem item;
  final VoidCallback onTap;
  final VoidCallback onLike;
  final double width;
  final double height;
  final bool isLiked;

  const _ListingCard({
    required this.item,
    required this.onTap,
    required this.onLike,
    required this.width,
    required this.height,
    this.isLiked = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double cardWidth = 160 * (screenWidth / 360); // Responsive width

    // ✅ PERFORMANCE: RepaintBoundary for individual listing cards
    return RepaintBoundary(
      child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardWidth,
        margin: EdgeInsets.symmetric(horizontal: 4.h), // Reduced margin
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.h),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.h),
          child: Stack(
            children: [
              // Main Image
              CachedNetworkImage(
                imageUrl: item.thumbnail,
                fit: BoxFit.cover,
                width: cardWidth,
                height: height,
                placeholder: (context, url) => ShimmerImage(
                  width: cardWidth,
                  height: height,
                  borderRadius: 20,
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.error),
                ),
              ),

              // Like Button Overlay
              Positioned(
                top: 8.h,
                right: 8.h,
                child: GestureDetector(
                  onTap: onLike,
                  child: isLiked
                      ? Icon(
                    Icons.favorite,
                    color: Colors.red,
                    size: 20.h,
                  )
                      : CustomHeartIcon(size: 20.h),
                ),
              ),

            ],
          ),
        ),
      ),
      ),
    );
  }
}

class CustomHeartIcon extends StatelessWidget {
  final double size;

  const CustomHeartIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _HeartPainter(),
    );
  }
}

class _HeartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final stroke = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();

    final width = size.width;
    final height = size.height;

    // Heart shape path (basic approximation)
    path.moveTo(width / 2, height * 1.0);
    path.cubicTo(-width * 0.2, height * 0.6, width * 0.1, height * 0.1, width / 2, height * 0.35);
    path.cubicTo(width * 0.9, height * 0.1, width * 1.2, height * 0.6, width / 2, height * 1.0);

    canvas.drawPath(path, paint);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
