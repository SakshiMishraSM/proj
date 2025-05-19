import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/utils/size_utils.dart';

import '../../../common_widgets/common_container.dart';
import 'ListingModel.dart';

class HorizontalListing extends StatelessWidget {
  final String title;
  final List<ListingItem> items;
  final VoidCallback onViewAll;
  final Function(ListingItem) onItemTap;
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
    this.isLoading = false,
    this.itemWidth = 160,
    this.itemHeight = 180,
    this.gradientStartColor,
    this.gradientEndColor,
  });

  @override
  Widget build(BuildContext context) {
    final RxInt currentIndex = 0.obs;

    return Column(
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
          const Center(child: CircularProgressIndicator())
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
                  return _ListingCard(
                    item: items[index],
                    onTap: () => onItemTap(items[index]),
                    width: itemWidth.h,
                    height: itemHeight.v,
                  );
                },
              );
            },
          ),
      ],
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
  final double width;
  final double height;

  const _ListingCard({
    required this.item,
    required this.onTap,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double cardWidth = 160 * (screenWidth / 360); // Responsive width

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardWidth,
        margin: EdgeInsets.symmetric(horizontal: 4.h), // Reduced margin
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.h),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.h),
          child: CachedNetworkImage(
            imageUrl: item.thumbnail,
            fit: BoxFit.cover,
            width: cardWidth,
            height: height,
            placeholder: (context, url) => Container(
              color: Colors.grey[200],
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[200],
              child: const Icon(Icons.error),
            ),
          ),
        ),
      ),
    );
  }
}