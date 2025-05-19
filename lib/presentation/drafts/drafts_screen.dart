import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'package:nyota_user/data/models/DraftModel.dart';
import 'package:nyota_user/presentation/drafts/drafts_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/routes/app_routes.dart';

class DraftsScreen extends GetView<DraftsController> {
  const DraftsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();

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
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (controller.hasError.value) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Text(
                  //   controller.errorMessage.value,
                  //   textAlign: TextAlign.center,
                  //   style: TextStyle(
                  //     color: Colors.red[700],
                  //     fontFamily: 'Quicksand',
                  //     fontSize: 14,
                  //   ),
                  // ),
                  // SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Get.toNamed(AppRoutes.SignupScreen);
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

          if (controller.drafts.isEmpty) {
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
                Expanded(
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: controller.drafts.length,
                    itemBuilder: (context, index) {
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
              color: Colors.black.withOpacity(0.08),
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
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: Center(
                    child: CircularProgressIndicator(
                      color: themeHelper.primaryColor,
                      strokeWidth: 2,
                    ),
                  ),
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
                      Colors.black.withOpacity(0.4),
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
                        color: Colors.white,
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
}