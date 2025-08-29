import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
        title: Obx(() => Text(
              "",
              // controller.templateName.value,
              style: themeHelper.appBarTitleStyle,
              overflow: TextOverflow.ellipsis,
            )),
        // actions: [
        //   // Download icon
        //   Obx(() => IconButton(
        //     icon: controller.isSaving.value
        //         ? SizedBox(
        //         width: 20,
        //         height: 20,
        //         child: CircularProgressIndicator(
        //           color: Colors.white,
        //           strokeWidth: 2,
        //         )
        //     )
        //         : const Icon(Icons.download, color: Colors.white),
        //     onPressed: controller.isLoading.value || controller.isSaving.value
        //         ? null
        //         : controller.downloadImage,
        //   )),
        //   // Share icon
        //   Obx(() => IconButton(
        //     icon: controller.isSharing.value
        //         ? SizedBox(
        //         width: 20,
        //         height: 20,
        //         child: CircularProgressIndicator(
        //           color: Colors.white,
        //           strokeWidth: 2,
        //         )
        //     )
        //         : const Icon(Icons.share, color: Colors.white),
        //     onPressed: controller.isLoading.value || controller.isSharing.value
        //         ? null
        //         : controller.shareImage,
        //   )),
        // ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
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
        final displayFile = controller.isEdited.value &&
                controller.editedImageFile.value != null
            ? controller.editedImageFile.value!
            : controller.imageFile.value;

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
                    // SizedBox(
                    //   width: double.infinity,
                    //   child: ElevatedButton(
                    //     onPressed: controller.editImage,
                    //     style: ElevatedButton.styleFrom(
                    //       backgroundColor: themeHelper.primaryColor,
                    //       shape: RoundedRectangleBorder(
                    //         borderRadius: BorderRadius.circular(12),
                    //       ),
                    //       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    //     ),
                    //     child: Text(
                    //       controller.isEdited.value ? 'Edit Again' : 'Edit Image',
                    //       style: TextStyle(
                    //         fontSize: themeHelper.buttonTextSize,
                    //         fontWeight: FontWeight.w600,
                    //         fontFamily: 'Quicksand',
                    //         color: Colors.white,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    // const SizedBox(height: 12),
                    // Quick share options
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildShareButtonWithAsset(
                            'WhatsApp',
                            'assets/icons/whatsapp.svg',
                            Colors.green[700]!,
                            () => controller.handleShareAction(PendingAction.shareWhatsApp)),
                        _buildShareButtonWithAsset(
                            'Instagram',
                            'assets/icons/instagram-icon.png',
                            const Color(0xFFC13584),
                            () => controller
                                .shareToSpecificPlatform('instagram')),
                        _buildShareButtonWithAsset(
                            'Facebook',
                            'assets/icons/facebook-icon.jpg',
                            const Color(0xFF1877F2),
                            () => controller.handleShareAction(PendingAction.shareFacebook)),
                        _buildShareButton('More', Icons.more_horiz,
                            Colors.grey[700]!, () => controller.handleShareAction(PendingAction.shareGeneral)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Watermark buttons
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => controller.goToSetWatermark(),
                                icon: const Icon(Icons.water_damage_outlined, size: 18),
                                label: const Text('Set Watermark', style: TextStyle(fontSize: 15)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: themeHelper.primaryColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                ),
                              ),
                            ),
                          ],
                        ),
                        // const SizedBox(height: 8),
                        // SizedBox(
                        //   width: double.infinity,
                        //   child: ElevatedButton.icon(
                        //     onPressed: controller.applySavedWatermark,
                        //     icon: const Icon(Icons.auto_fix_high, size: 18),
                        //     label: const Text('Apply Saved Watermark'),
                        //     style: ElevatedButton.styleFrom(
                        //       backgroundColor: Colors.green[600],
                        //       foregroundColor: Colors.white,
                        //       shape: RoundedRectangleBorder(
                        //         borderRadius: BorderRadius.circular(12),
                        //       ),
                        //       padding: const EdgeInsets.symmetric(
                        //           horizontal: 16, vertical: 12),
                        //     ),
                        //   ),
                        // ),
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
            'Image Loading! ',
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
          onTap: controller.isSharing.value ? null : onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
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

  Widget _buildShareButtonWithAsset(
      String label, String assetPath, Color color, VoidCallback onTap) {
    return Obx(() => InkWell(
          onTap: controller.isSharing.value ? null : onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: assetPath.endsWith('.svg')
                    ? SvgPicture.asset(
                        assetPath,
                        width: 24,
                        height: 24,
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        assetPath,
                        width: 24,
                        height: 24,
                        fit: BoxFit.cover,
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
