import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'favorites_logic.dart';
import 'package:nyota_user/common_widgets/shimmer/shimmer_grid_loading.dart';
import 'package:nyota_user/common_widgets/shimmer/shimmer_image.dart';

class FavoritesView extends StatelessWidget {
  final FavoritesLogic controller = Get.find<FavoritesLogic>();
  final ThemeHelper themeHelper = ThemeHelper();

  FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Favorites'),
        backgroundColor: themeHelper.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Obx(() {
        // Show loading state
        if (controller.state.isLoading.value) {
          return const ResponsiveShimmerGrid(
            childAspectRatio: 0.75,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shimmerItemCount: 6,
            showBottomSection: true,
          );
        }

        // Show authentication required state
        if (!controller.state.isAuthenticated.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.favorite_border,
                  size: 64,
                  color: Colors.grey[400],
                ),
                SizedBox(height: 16),
                Text(
                  'Sign in to view your favorites',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontFamily: 'Quicksand',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Your favorite templates will appear here',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontFamily: 'Quicksand',
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: controller.navigateToSignUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeHelper.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.h,
                      vertical: 12.v,
                    ),
                  ),
                  child: Text(
                    'Sign in to use this feature',
                    style: TextStyle(
                      fontFamily: 'Quicksand',
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Show error state (for errors other than authentication)
        if (controller.state.hasError.value && controller.state.isAuthenticated.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Error: ${controller.state.errorMessage.value}',
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.refreshFavorites,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeHelper.primaryColor,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.h,
                      vertical: 12.v,
                    ),
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        }

        // Show empty state
        if (controller.state.favorites.isEmpty && controller.state.isAuthenticated.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.favorite_border,
                  size: 80.adaptSize,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No favorites yet',
                  style: TextStyle(
                    fontSize: 18.fSize,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Templates you like will appear here',
                  style: TextStyle(
                    fontSize: 14.fSize,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }

        // Show favorites grid
        return RefreshIndicator(
          onRefresh: controller.refreshFavorites,
          child: GridView.builder(
            padding: EdgeInsets.all(16.h),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 16.h,
              mainAxisSpacing: 16.v,
            ),
            itemCount: controller.state.favorites.length,
            itemBuilder: (context, index) {
              final favorite = controller.state.favorites[index];
              return _buildFavoriteCard(favorite);
            },
          ),
        );
      }),
    );
  }

  Widget _buildFavoriteCard(favorite) {
    final template = favorite.template;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.h),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.h),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Template image
            GestureDetector(
              onTap: () => controller.navigateToEditor(favorite),
              child: CachedNetworkImage(
                imageUrl: template['preview_image'],
                fit: BoxFit.cover,
                placeholder: (context, url) => ShimmerImage(
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 12,
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.error),
                ),
              ),
            ),

            // Template name and favorite button overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12.h,
                  vertical: 8.v,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Template name
                    // Expanded(
                    //   child: Text(
                    //     template['name'] ?? 'Template',
                    //     style: const TextStyle(
                    //       color: Colors.white,
                    //       fontWeight: FontWeight.w500,
                    //     ),
                    //     maxLines: 1,
                    //     overflow: TextOverflow.ellipsis,
                    //   ),
                    // ),
                    // Remove from favorites button
                    GestureDetector(
                      onTap: () => controller.removeFavorite(template['id']),
                      child: const Icon(
                        Icons.favorite,
                        color: Colors.red,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}