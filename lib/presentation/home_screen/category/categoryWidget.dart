import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/size_utils.dart';
import '../../../common_widgets/shimmer/shimmer_carousel.dart';
import '../../../common_widgets/shimmer/shimmer_image.dart';
import '../home_screen_controller.dart';
import 'categoryModel.dart';

class CategoryCarousel extends GetView<HomeScreenController> {

  const CategoryCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final double carouselHeight = 190.v;
    Get.put(HomeScreenController());

    // ✅ PERFORMANCE: RepaintBoundary prevents this carousel from being repainted
    // when other parts of the home screen update
    return RepaintBoundary(
      child: Obx(() {
      if (controller.isCategoryLoading.value && controller.categories.isEmpty) {
        return SizedBox(
          height: carouselHeight,
          child: const ShimmerCategoryCarousel(),
        );
      }

      if (controller.hasCategoryError.value && controller.categories.isEmpty) {
        return SizedBox(
          height: carouselHeight,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.categoryErrorMessage.value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: controller.loadCategories,
                  child: const Text('Retry', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.refreshCategories,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final viewportFraction = _calculateViewportFraction(screenWidth);

            return CarouselSlider.builder(
              itemCount: controller.categories.length,
              options: CarouselOptions(
                height: carouselHeight,
                viewportFraction: viewportFraction,
                enableInfiniteScroll: true,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 3),
                autoPlayAnimationDuration: const Duration(milliseconds: 800),
                autoPlayCurve: Curves.fastOutSlowIn,
                enlargeCenterPage: false,
                enlargeFactor: 0.2,
                padEnds: true,
                scrollDirection: Axis.horizontal,
                onPageChanged: (index, reason) {
                  controller.currentCategoryIndex.value = index;
                },
              ),
              itemBuilder: (context, index, realIndex) {
                // Check if the index is valid before accessing
                if (index < controller.categories.length) {
                  final category = controller.categories[index];
                  return _CategoryCard(
                    category: category,
                    onTap: () => controller.onCategoryTap(category),
                  );
                } else {
                  // Return a placeholder if the index is invalid
                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Center(child: Text('Loading...')),
                  );
                }
              },
            );
          },
        ),
      );
      }),
    );
  }

  double _calculateViewportFraction(double screenWidth) {
    // Reduced base margin for tighter spacing
    const double baseCardWidth = 160; // Base design width
    const double baseMargin = 8; // Reduced from 16 to create tighter spacing

    // Calculate responsive dimensions
    final double cardWidth = baseCardWidth * (screenWidth / 360); // 360 = base screen width
    final double margin = baseMargin * (screenWidth / 360);

    // Return ratio of (card + margin) to screen width with slightly adjusted limits
    return ((cardWidth + margin) / screenWidth).clamp(0.25, 0.35);
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double cardWidth = 160 * (screenWidth / 360); // Responsive width

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardWidth,
        margin: EdgeInsets.symmetric(horizontal: 4.h), // Reduced from 2.h to bring cards closer
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              bottom: 0,
              child: Container(
                width: cardWidth * 0.7,
                height: 141.v,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: category.gradientColors,
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(17),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(height: 10.v),
                    Text(
                      category.name.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Quicksand',
                        fontSize: 14.fSize,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF605D5D),
                      ),
                    ),
                    SizedBox(height: 5.v),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: cardWidth * 0.05,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      spreadRadius: 1,
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: CachedNetworkImage(
                    imageUrl: category.thumbnail,
                    width: cardWidth * 0.6,
                    height: 150.v,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => ShimmerImage(
                      width: double.infinity,
                      height: 150.v,
                      borderRadius: 17,
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.error),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}