import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/data/models/DraftModel.dart';
import 'package:nyota_user/presentation/drafts/drafts_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/routes/app_routes.dart';
import 'package:nyota_user/common_widgets/shimmer/shimmer_grid_loading.dart';
import 'package:nyota_user/common_widgets/shimmer/shimmer_image.dart';

class DraftsScreen extends GetView<DraftsController> {
  const DraftsScreen({super.key});

  // ScrollController for infinite scroll
  ScrollController get _scrollController => _scrollControllerInstance;
  static final ScrollController _scrollControllerInstance = ScrollController();

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();
    
    // Initialize scroll listener for infinite scroll
    _initializeScrollListener();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: themeHelper.primaryColor,
        title: Text(
          'My Drafts',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Quicksand',
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
        actions: [
          // Refresh button
          IconButton(
            icon: Obx(() => controller.isRefreshing.value
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(Icons.refresh, color: Colors.white)),
            onPressed: controller.isRefreshing.value
                ? null
                : () => controller.refreshDrafts(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.refreshDrafts,
        child: Obx(() {
          if (controller.isLoading.value && !controller.isRefreshing.value) {
            return const ShimmerGridLoading(
              crossAxisCount: 2,
              childAspectRatio: 0.8,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shimmerItemCount: 6,
              showBottomSection: true,
            );
          }

          // Show authentication required state
          if (!controller.isAuthenticated.value) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.drafts_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Sign in to view your drafts',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontFamily: 'Quicksand',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your saved drafts will appear here',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontFamily: 'Quicksand',
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Get.toNamed(AppRoutes.signupScreen);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeHelper.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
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
          if (controller.hasError.value && controller.isAuthenticated.value) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  SizedBox(height: 16),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.red[700],
                      fontFamily: 'Quicksand',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: controller.refreshDrafts,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeHelper.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Retry',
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

          if (controller.drafts.isEmpty && controller.isAuthenticated.value) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.drafts_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No drafts found',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontFamily: 'Quicksand',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your saved drafts will appear here',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontFamily: 'Quicksand',
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }

          // Grid view for drafts
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Draft count info
                // Padding(
                //   padding: const EdgeInsets.only(bottom: 16.0),
                //   child: Text(
                //     'Showing ${controller.drafts.length} drafts',
                //     style: TextStyle(
                //       color: Colors.grey[600],
                //       fontSize: 14,
                //       fontFamily: 'Quicksand',
                //       fontWeight: FontWeight.w500,
                //     ),
                //   ),
                // ),
                Expanded(
                  child: GridView.builder(
                    controller: _scrollController,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.8,
                    ),
                    // Add +1 to itemCount when hasMore is true for loading indicator
                    itemCount: controller.drafts.length + (controller.hasMore.value ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Show loading indicator for the last item when loading more
                      if (index == controller.drafts.length) {
                        return _buildLoadingMoreCard(themeHelper);
                      }
                      
                      final draft = controller.drafts[index];
                      return _buildDraftCard(draft, themeHelper);
                    },
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDraftCard(DraftModel draft, ThemeHelper themeHelper) {
    return InkWell(
      onTap: () => controller.onDraftTap(draft),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: draft.previewImage,
                height: double.infinity,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => ShimmerImage(
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 12,
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: Center(
                    child: Icon(
                      Icons.error_outline,
                      color: Colors.red[300],
                      size: 30,
                    ),
                  ),
                ),
              ),
            ),

            // Overlay and title at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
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
                    InkWell(
                      onTap: () => _showDeleteConfirmation(draft),
                      child: Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 25,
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

  // Show delete confirmation dialog
  void _showDeleteConfirmation(DraftModel draft) {
    final themeHelper = ThemeHelper();

    Get.dialog(
      AlertDialog(
        title: Text(
          'Delete Draft',
          style: TextStyle(
            fontFamily: 'Quicksand',
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this draft? This action cannot be undone.',
          style: TextStyle(
            fontFamily: 'Quicksand',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.grey[700],
                fontFamily: 'Quicksand',
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteDraft(draft);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: themeHelper.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Delete',
              style: TextStyle(
                fontFamily: 'Quicksand',
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Initialize scroll listener for infinite scroll
  void _initializeScrollListener() {
    // Remove existing listener if any, then add new one
    _scrollController.removeListener(_onScroll);
    _scrollController.addListener(_onScroll);
  }

  /// Handle scroll events to trigger load more
  void _onScroll() {
    if (_scrollController.hasClients) {
      final threshold = _scrollController.position.maxScrollExtent * 0.8; // Load more at 80%
      
      if (_scrollController.position.pixels >= threshold) {
        // Trigger load more if we have more data and not already loading
        if (controller.hasMore.value && !controller.isLoadingMore.value) {
          controller.loadMoreDrafts();
        }
      }
    }
  }

  /// Build loading indicator card for pagination
  Widget _buildLoadingMoreCard(ThemeHelper themeHelper) {
    return Obx(() {
      if (controller.isLoadingMore.value) {
        // Show loading spinner
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey[100],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: themeHelper.primaryColor,
                  strokeWidth: 2,
                ),
                SizedBox(height: 8),
                Text(
                  'Loading more...',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                    fontFamily: 'Quicksand',
                  ),
                ),
              ],
            ),
          ),
        );
      }
      
      // Show error state if load more failed
      if (controller.hasError.value) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.red[50],
          ),
          child: InkWell(
            onTap: () => controller.loadMoreDrafts(),
            borderRadius: BorderRadius.circular(12),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.refresh,
                    color: Colors.red[400],
                    size: 24,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tap to retry',
                    style: TextStyle(
                      color: Colors.red[600],
                      fontSize: 12,
                      fontFamily: 'Quicksand',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      
      // Default loading state
      return SizedBox.shrink();
    });
  }
}