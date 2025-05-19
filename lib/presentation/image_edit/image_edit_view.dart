import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/theme_helper.dart';
import 'image_edit_logic.dart';

class ImageEditView extends StatelessWidget {
  ImageEditView({super.key});

  final ImageEditLogic controller = Get.find<ImageEditLogic>();
  final themeHelper = ThemeHelper();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.black87, // Dark background for better image viewing
      appBar: AppBar(
        backgroundColor: themeHelper.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        // title: Obx(() => Text(
        //       controller.model.templateName.value,
        //       style: themeHelper.appBarTitleStyle,
        //       overflow: TextOverflow.ellipsis,
        //     )),
        actions: [
          // Download icon
          Obx(() => IconButton(
                icon: controller.model.isSaving.value
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ))
                    : const Icon(Icons.download, color: Colors.white),
                onPressed: controller.model.isLoading.value ||
                        controller.model.isSaving.value
                    ? null
                    : controller.downloadImage,
              )),
          // Share icon
          Obx(() => IconButton(
                icon: controller.model.isSharing.value
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ))
                    : const Icon(Icons.share, color: Colors.white),
                onPressed: controller.model.isLoading.value ||
                        controller.model.isSharing.value
                    ? null
                    : controller.shareImage,
              )),
        ],
      ),
      body: Obx(() {
        if (controller.model.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: themeHelper.primaryColor),
                const SizedBox(height: 16),
                Text(
                  'Loading image...',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Quicksand',
                    fontSize: themeHelper.bodyTextSize,
                  ),
                ),
              ],
            ),
          );
        }

        // Determine which image to display
        final displayFile = controller.model.isEdited.value &&
                controller.model.editedImageFile.value != null
            ? controller.model.editedImageFile.value!
            : controller.model.imageFile.value;

        if (displayFile != null) {
          return Column(
            children: [
              // Image display area
              Expanded(
                child: Container(
                  color: Colors.black87,
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: Center(
                      child: Image.file(
                        displayFile,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
              // Bottom action bar
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Edit button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: controller.editImage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: themeHelper.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 16),
                        ),
                        child: Text(
                          controller.model.isEdited.value
                              ? 'Edit Again'
                              : 'Edit Image',
                          style: TextStyle(
                            fontSize: themeHelper.buttonTextSize,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Quicksand',
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Quick share options
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildShareButton(
                            'WhatsApp',
                            Icons.call,
                            Colors.green[700]!,
                            () =>
                                controller.shareToSpecificPlatform('whatsapp')),
                        _buildShareButton(
                            'Instagram',
                            Icons.camera_alt_outlined,
                            const Color(0xFFC13584),
                            () => controller
                                .shareToSpecificPlatform('instagram')),
                        _buildShareButton(
                            'Facebook',
                            Icons.facebook,
                            const Color(0xFF1877F2),
                            () =>
                                controller.shareToSpecificPlatform('facebook')),
                        _buildShareButton('More', Icons.more_horiz,
                            Colors.grey[700]!, controller.shareImage),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        return Center(
          child: Text(
            'No image available',
            style: TextStyle(
              fontSize: themeHelper.bodyTextSize,
              fontFamily: 'Quicksand',
              color: Colors.white,
            ),
          ),
        );
      }),
    );
  }

  /// Builds a share button for a specific platform
  Widget _buildShareButton(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return Obx(() => InkWell(
          onTap: controller.model.isSharing.value ? null : onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 12,
                  fontFamily: 'Quicksand',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ));
  }
}
