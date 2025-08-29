// lib/presentation/common/carousel_view_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'package:nyota_user/core/services/analytics_service.dart';
import 'package:nyota_user/core/analytics_constants.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import '../core/utils/background_file_utils.dart';

class CarouselViewDialog {
  static void show({
    required List<dynamic> items,
    String? categoryTitle,
    required Function(dynamic item) onEditTap,
    String Function(dynamic item)? getImageUrl,
    String Function(dynamic item)? getItemId,
    String Function(dynamic item)? getTemplateName,
    int Function(dynamic item)? getTemplateId,
    String Function(dynamic item)? getCategoryName,
    String Function(dynamic item)? getSubcategoryName,
    int Function(dynamic item)? getCategoryId,
    int Function(dynamic item)? getSubcategoryId,
    String? analyticsSource,
    int initialIndex = 0, // NEW: allow specifying initial index
  }) {
    int currentIndex = initialIndex;
    final themeHelper = ThemeHelper();

    // Default functions if not provided
    final imageUrlGetter = getImageUrl ?? (item) => item.previewImage;
    final itemIdGetter = getItemId ?? (item) => item.id.toString();
    
    // Capture template metadata functions to use in nested widget
    final templateNameGetter = getTemplateName;
    final templateIdGetter = getTemplateId;
    final categoryNameGetter = getCategoryName;
    final subcategoryNameGetter = getSubcategoryName;
    final categoryIdGetter = getCategoryId;
    final subcategoryIdGetter = getSubcategoryId;
    final source = analyticsSource;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: StatefulBuilder(
          builder: (context, setState) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.95),
                    Colors.black.withValues(alpha: 0.85),
                    Colors.black.withValues(alpha: 0.95),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  // Main Carousel
                  CarouselSlider(
                    options: CarouselOptions(
                      height: double.infinity,
                      viewportFraction: 1.0,
                      enableInfiniteScroll: items.length > 1,
                      enlargeCenterPage: false,
                      autoPlay: false,
                      initialPage: initialIndex, // NEW: start at initialIndex
                      onPageChanged: (index, reason) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                    ),
                    items: items.map((item) {
                      return SizedBox(
                        width: double.infinity,
                        child: Center(
                          child: Hero(
                            tag: 'carousel_image_${itemIdGetter(item)}',
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 20.h),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12.h),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12.h),
                                child: CachedNetworkImage(
                                  imageUrl: imageUrlGetter(item),
                                  fit: BoxFit.contain,
                                  memCacheHeight: 800, // Optimize memory usage
                                  memCacheWidth: 600,  // Optimize memory usage
                                  maxHeightDiskCache: 1200, // Optimize disk cache
                                  maxWidthDiskCache: 900,   // Optimize disk cache
                                  placeholder: (context, url) => const _ImagePlaceholder(),
                                  errorWidget: (context, url, error) => const _ImageErrorWidget(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // Top Controls Bar
                  _buildTopControlsBar(
                    context: context,
                    categoryTitle: categoryTitle,
                  ),

                  // Bottom Controls Bar
                  _buildBottomControlsBar(
                    context: context,
                    items: items,
                    currentIndex: currentIndex,
                    themeHelper: themeHelper,
                    imageUrlGetter: imageUrlGetter,
                    onEditTap: () {
                      HapticFeedback.lightImpact();
                      Get.back();
                      onEditTap(items[currentIndex]);
                    },
                    getTemplateName: templateNameGetter,
                    getTemplateId: templateIdGetter,
                    getCategoryName: categoryNameGetter,
                    getSubcategoryName: subcategoryNameGetter,
                    getCategoryId: categoryIdGetter,
                    getSubcategoryId: subcategoryIdGetter,
                    analyticsSource: source,
                  ),
                ],
              ),
            );
          },
        ),
      ),
      barrierDismissible: true,
    );
  }

  static Widget _buildTopControlsBar({
    required BuildContext context,
    String? categoryTitle,
  }) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 10,
          left: 20.h,
          right: 20.h,
          bottom: 20.v,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.7),
              Colors.transparent,
            ],
          ),
        ),
        child: Row(
          mainAxisAlignment: categoryTitle != null
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.end,
          children: [
            // Category title (only show if provided)
            if (categoryTitle != null)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12.h,
                  vertical: 6.v,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(20.h),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Text(
                  categoryTitle,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.fSize,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Quicksand',
                  ),
                ),
              ),

            // Close button
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 24,
                ),
                onPressed: () => Get.back(),
                splashRadius: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildBottomControlsBar({
    required BuildContext context,
    required List<dynamic> items,
    required int currentIndex,
    required ThemeHelper themeHelper,
    required String Function(dynamic) imageUrlGetter,
    required VoidCallback onEditTap,
    String Function(dynamic item)? getTemplateName,
    int Function(dynamic item)? getTemplateId,
    String Function(dynamic item)? getCategoryName,
    String Function(dynamic item)? getSubcategoryName,
    int Function(dynamic item)? getCategoryId,
    int Function(dynamic item)? getSubcategoryId,
    String? analyticsSource,
  }) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          left: 20.h,
          right: 20.h,
          top: 20.v,
          bottom: MediaQuery.of(context).padding.bottom + 20,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withValues(alpha: 0.8),
              Colors.transparent,
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Social sharing buttons
            _buildSocialShareButtons(
              items: items,
              currentIndex: currentIndex,
              imageUrlGetter: imageUrlGetter,
              getTemplateName: getTemplateName,
              getTemplateId: getTemplateId,
              getCategoryName: getCategoryName,
              getSubcategoryName: getSubcategoryName,
              getCategoryId: getCategoryId,
              getSubcategoryId: getSubcategoryId,
              analyticsSource: analyticsSource,
            ),
            SizedBox(height: 16.v),
            // Edit button and dots indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Dots indicator (only show if more than 1 item)
                _buildDotsIndicator(items: items, currentIndex: currentIndex),

                // Edit button
                _buildEditButton(
                  themeHelper: themeHelper,
                  onTap: onEditTap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildDotsIndicator({
    required List<dynamic> items,
    required int currentIndex,
  }) {
    if (items.length <= 1) return const SizedBox();

    return Row(
      children: List.generate(
        items.length > 5 ? 5 : items.length,
        (index) {
          // Show dots logic for large lists
          int displayIndex = index;
          if (items.length > 5) {
            if (currentIndex < 3) {
              displayIndex = index;
            } else if (currentIndex >= items.length - 2) {
              displayIndex = items.length - 5 + index;
            } else {
              displayIndex = currentIndex - 2 + index;
            }
          }

          bool isActive = displayIndex == currentIndex;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: EdgeInsets.only(right: 6.h),
            width: isActive ? 24.h : 8.h,
            height: 8.v,
            decoration: BoxDecoration(
              color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(4.h),
            ),
          );
        },
      ),
    );
  }

  static Widget _buildSocialShareButtons({
    required List<dynamic> items,
    required int currentIndex,
    required String Function(dynamic) imageUrlGetter,
    String Function(dynamic item)? getTemplateName,
    int Function(dynamic item)? getTemplateId,
    String Function(dynamic item)? getCategoryName,
    String Function(dynamic item)? getSubcategoryName,
    int Function(dynamic item)? getCategoryId,
    int Function(dynamic item)? getSubcategoryId,
    String? analyticsSource,
  }) {
    final currentItem = items[currentIndex];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildShareButtonWithAsset(
          'WhatsApp',
          'assets/icons/whatsapp.svg',
          Colors.green[700]!,
          () => _shareToWhatsApp(
            imageUrlGetter(currentItem),
            currentItem,
            getTemplateName: getTemplateName,
            getTemplateId: getTemplateId,
            getCategoryName: getCategoryName,
            getSubcategoryName: getSubcategoryName,
            getCategoryId: getCategoryId,
            getSubcategoryId: getSubcategoryId,
            analyticsSource: analyticsSource,
          ),
        ),
        _buildShareButtonWithAsset(
          'Instagram',
          'assets/icons/instagram-icon.png',
          const Color(0xFFC13584),
          () => _shareToInstagram(
            imageUrlGetter(currentItem),
            currentItem,
            getTemplateName: getTemplateName,
            getTemplateId: getTemplateId,
            getCategoryName: getCategoryName,
            getSubcategoryName: getSubcategoryName,
            getCategoryId: getCategoryId,
            getSubcategoryId: getSubcategoryId,
            analyticsSource: analyticsSource,
          ),
        ),
        _buildShareButtonWithAsset(
          'Facebook',
          'assets/icons/facebook-icon.jpg',
          const Color(0xFF1877F2),
          () => _shareToFacebook(
            imageUrlGetter(currentItem),
            currentItem,
            getTemplateName: getTemplateName,
            getTemplateId: getTemplateId,
            getCategoryName: getCategoryName,
            getSubcategoryName: getSubcategoryName,
            getCategoryId: getCategoryId,
            getSubcategoryId: getSubcategoryId,
            analyticsSource: analyticsSource,
          ),
        ),
        _buildShareButton(
          'More',
          Icons.more_horiz,
          Colors.grey[700]!,
          () => _shareGeneral(
            imageUrlGetter(currentItem),
            currentItem,
            getTemplateName: getTemplateName,
            getTemplateId: getTemplateId,
            getCategoryName: getCategoryName,
            getSubcategoryName: getSubcategoryName,
            getCategoryId: getCategoryId,
            getSubcategoryId: getSubcategoryId,
            analyticsSource: analyticsSource,
          ),
        ),
      ],
    );
  }

  static Widget _buildShareButton(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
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
              color: Colors.white70,
              fontSize: 12,
              fontFamily: 'Quicksand',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildShareButtonWithAsset(
      String label, String assetPath, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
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
              color: Colors.white70,
              fontSize: 12,
              fontFamily: 'Quicksand',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildEditButton({
    required ThemeHelper themeHelper,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            themeHelper.primaryColor,
            themeHelper.primaryColor.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(25.h),
        boxShadow: [
          BoxShadow(
            color: themeHelper.primaryColor.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(25.h),
        child: InkWell(
          borderRadius: BorderRadius.circular(25.h),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 20.h,
              vertical: 12.v,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.edit_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: 8.h),
                Text(
                  'Edit Template',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.fSize,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Quicksand',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper methods for sharing functionality - optimized to prevent main thread blocking
  static Future<File?> _downloadImageFromUrl(String imageUrl) async {
    // Use background file utility to prevent main thread blocking and frame drops
    return await BackgroundFileUtils.downloadImageToFile(imageUrl);
  }

  static Future<void> _shareToWhatsApp(
    String imageUrl,
    dynamic templateItem, {
    String Function(dynamic item)? getTemplateName,
    int Function(dynamic item)? getTemplateId,
    String Function(dynamic item)? getCategoryName,
    String Function(dynamic item)? getSubcategoryName,
    int Function(dynamic item)? getCategoryId,
    int Function(dynamic item)? getSubcategoryId,
    String? analyticsSource,
  }) async {
    try {
      // Track analytics before sharing
      final templateId = getTemplateId?.call(templateItem) ?? 0;
      final templateName = getTemplateName?.call(templateItem) ?? '';
      final categoryName = getCategoryName?.call(templateItem);
      final subcategoryName = getSubcategoryName?.call(templateItem);
      final categoryId = getCategoryId?.call(templateItem);
      final subcategoryId = getSubcategoryId?.call(templateItem);

      if (templateId > 0) {
        AnalyticsService.to.trackTemplateShare(
          templateId,
          templateName,
          categoryName: categoryName,
          subcategoryName: subcategoryName,
          categoryId: categoryId,
          subcategoryId: subcategoryId,
          platform: AnalyticsConstants.platformWhatsApp,
        );
      }

      final file = await _downloadImageFromUrl(imageUrl);
      if (file != null) {
        await Share.shareXFiles(
          [XFile(file.path)],
          subject: 'Check out this amazing template!',
        );
      } else {
        Get.snackbar('Error', 'Failed to load image for sharing');
        
        // Track error analytics
        if (templateId > 0) {
          AnalyticsService.to.trackError(
            'template_share_error',
            'Failed to download image for WhatsApp sharing',
            context: 'carousel_whatsapp_share',
          );
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to share to WhatsApp: ${e.toString()}');
      
      // Track error analytics
      final templateId = getTemplateId?.call(templateItem) ?? 0;
      if (templateId > 0) {
        AnalyticsService.to.trackError(
          'template_share_error',
          'WhatsApp share failed: ${e.toString()}',
          context: 'carousel_whatsapp_share',
        );
      }
    }
  }

  static Future<void> _shareToInstagram(
    String imageUrl,
    dynamic templateItem, {
    String Function(dynamic item)? getTemplateName,
    int Function(dynamic item)? getTemplateId,
    String Function(dynamic item)? getCategoryName,
    String Function(dynamic item)? getSubcategoryName,
    int Function(dynamic item)? getCategoryId,
    int Function(dynamic item)? getSubcategoryId,
    String? analyticsSource,
  }) async {
    try {
      // Track analytics before sharing
      final templateId = getTemplateId?.call(templateItem) ?? 0;
      final templateName = getTemplateName?.call(templateItem) ?? '';
      final categoryName = getCategoryName?.call(templateItem);
      final subcategoryName = getSubcategoryName?.call(templateItem);
      final categoryId = getCategoryId?.call(templateItem);
      final subcategoryId = getSubcategoryId?.call(templateItem);

      if (templateId > 0) {
        AnalyticsService.to.trackTemplateShare(
          templateId,
          templateName,
          categoryName: categoryName,
          subcategoryName: subcategoryName,
          categoryId: categoryId,
          subcategoryId: subcategoryId,
          platform: AnalyticsConstants.platformInstagram,
        );
      }

      final file = await _downloadImageFromUrl(imageUrl);
      if (file != null) {
        await Share.shareXFiles(
          [XFile(file.path)],
          subject: 'Check out this amazing template!',
        );
      } else {
        Get.snackbar('Error', 'Failed to load image for sharing');
        
        // Track error analytics
        if (templateId > 0) {
          AnalyticsService.to.trackError(
            'template_share_error',
            'Failed to download image for Instagram sharing',
            context: 'carousel_instagram_share',
          );
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to share to Instagram: ${e.toString()}');
      
      // Track error analytics
      final templateId = getTemplateId?.call(templateItem) ?? 0;
      if (templateId > 0) {
        AnalyticsService.to.trackError(
          'template_share_error',
          'Instagram share failed: ${e.toString()}',
          context: 'carousel_instagram_share',
        );
      }
    }
  }

  static Future<void> _shareToFacebook(
    String imageUrl,
    dynamic templateItem, {
    String Function(dynamic item)? getTemplateName,
    int Function(dynamic item)? getTemplateId,
    String Function(dynamic item)? getCategoryName,
    String Function(dynamic item)? getSubcategoryName,
    int Function(dynamic item)? getCategoryId,
    int Function(dynamic item)? getSubcategoryId,
    String? analyticsSource,
  }) async {
    try {
      // Track analytics before sharing
      final templateId = getTemplateId?.call(templateItem) ?? 0;
      final templateName = getTemplateName?.call(templateItem) ?? '';
      final categoryName = getCategoryName?.call(templateItem);
      final subcategoryName = getSubcategoryName?.call(templateItem);
      final categoryId = getCategoryId?.call(templateItem);
      final subcategoryId = getSubcategoryId?.call(templateItem);

      if (templateId > 0) {
        AnalyticsService.to.trackTemplateShare(
          templateId,
          templateName,
          categoryName: categoryName,
          subcategoryName: subcategoryName,
          categoryId: categoryId,
          subcategoryId: subcategoryId,
          platform: AnalyticsConstants.platformFacebook,
        );
      }

      final file = await _downloadImageFromUrl(imageUrl);
      if (file != null) {
        await Share.shareXFiles(
          [XFile(file.path)],
          subject: 'Check out this amazing template!',
        );
      } else {
        Get.snackbar('Error', 'Failed to load image for sharing');
        
        // Track error analytics
        if (templateId > 0) {
          AnalyticsService.to.trackError(
            'template_share_error',
            'Failed to download image for Facebook sharing',
            context: 'carousel_facebook_share',
          );
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to share to Facebook: ${e.toString()}');
      
      // Track error analytics
      final templateId = getTemplateId?.call(templateItem) ?? 0;
      if (templateId > 0) {
        AnalyticsService.to.trackError(
          'template_share_error',
          'Facebook share failed: ${e.toString()}',
          context: 'carousel_facebook_share',
        );
      }
    }
  }

  static Future<void> _shareGeneral(
    String imageUrl,
    dynamic templateItem, {
    String Function(dynamic item)? getTemplateName,
    int Function(dynamic item)? getTemplateId,
    String Function(dynamic item)? getCategoryName,
    String Function(dynamic item)? getSubcategoryName,
    int Function(dynamic item)? getCategoryId,
    int Function(dynamic item)? getSubcategoryId,
    String? analyticsSource,
  }) async {
    try {
      // Track analytics before sharing
      final templateId = getTemplateId?.call(templateItem) ?? 0;
      final templateName = getTemplateName?.call(templateItem) ?? '';
      final categoryName = getCategoryName?.call(templateItem);
      final subcategoryName = getSubcategoryName?.call(templateItem);
      final categoryId = getCategoryId?.call(templateItem);
      final subcategoryId = getSubcategoryId?.call(templateItem);

      if (templateId > 0) {
        AnalyticsService.to.trackTemplateShare(
          templateId,
          templateName,
          categoryName: categoryName,
          subcategoryName: subcategoryName,
          categoryId: categoryId,
          subcategoryId: subcategoryId,
          platform: AnalyticsConstants.platformGeneral,
        );
      }

      final file = await _downloadImageFromUrl(imageUrl);
      if (file != null) {
        await Share.shareXFiles(
          [XFile(file.path)],
          subject: 'Check out this amazing template!',
          text: 'Look at this beautiful template I found!',
        );
      } else {
        Get.snackbar('Error', 'Failed to load image for sharing');
        
        // Track error analytics
        if (templateId > 0) {
          AnalyticsService.to.trackError(
            'template_share_error',
            'Failed to download image for general sharing',
            context: 'carousel_general_share',
          );
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to share image: ${e.toString()}');
      
      // Track error analytics
      final templateId = getTemplateId?.call(templateItem) ?? 0;
      if (templateId > 0) {
        AnalyticsService.to.trackError(
          'template_share_error',
          'General share failed: ${e.toString()}',
          context: 'carousel_general_share',
        );
      }
    }
  }
}

/// Optimized const placeholder widget for better performance
class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[800],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
            SizedBox(height: 12),
            Text(
              'Loading...',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontFamily: 'Quicksand',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Optimized const error widget for better performance
class _ImageErrorWidget extends StatelessWidget {
  const _ImageErrorWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[800],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.broken_image_outlined,
              color: Colors.white70,
              size: 48,
            ),
            SizedBox(height: 12),
            Text(
              'Failed to load image',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontFamily: 'Quicksand',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
