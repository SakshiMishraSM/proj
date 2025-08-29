import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter/foundation.dart'; // Add this for kIsWeb
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/theme_helper.dart';
import 'crop.dart';
import 'code/universal_color_picker.dart';

import 'model/aspect_ratio_model.dart';
import 'controller.dart';
import 'model/enhanced_model.dart';
import 'model/enhanced_sticker_model.dart';
import 'model/model.dart';
import 'painter.dart';
import 'code/mode_selection_widgets.dart';
import 'code/frame_widgets.dart';

extension FirstWhereExt<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (T element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

class NyotaGridCollage extends StatefulWidget {
  const NyotaGridCollage({super.key});

  @override
  State<NyotaGridCollage> createState() => _NyotaGridCollageState();
}

class _NyotaGridCollageState extends State<NyotaGridCollage>
    with TickerProviderStateMixin {
  @override
  late NyotaGridController controller;
  late AnimationController _fadeController;
  final themeHelper = ThemeHelper();
  double? _initialScale;
  double _totalScaleChange = 0.0;

  @override
  void initState() {
    super.initState();

    controller = Get.put(NyotaGridController());

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeController.forward();

    if (kIsWeb) {
      _setupWebResizeListener();
    }
  }

  bool _isShowingBackConfirmation = false;
  bool _showDoneAndCancel = false;

// Add these methods to your widget class
  void _showBackConfirmationPopup() {
    if (_isShowingBackConfirmation) return;

    setState(() {
      _isShowingBackConfirmation = true;
      _showDoneAndCancel = false;
    });
  }

  void _hideBackConfirmationPopup() {
    setState(() {
      _isShowingBackConfirmation = false;
      _showDoneAndCancel = false;
    });
  }

  void _handleBackPress() {
    _showBackConfirmationPopup();
  }

  void _onDiscardPressed() {
    setState(() {
      _showDoneAndCancel = true;
    });
  }

  void _setupWebResizeListener() {
    if (kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.updateResponsiveMode();
      });
    }
  }

  void _handleLayoutChange() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.updateResponsiveMode();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    Get.delete<NyotaGridController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _handleLayoutChange();

        return Scaffold(
          backgroundColor: Colors.black,
          body: Obx(() => _buildCurrentStep()),
        );
      },
    );
  }

  Widget _buildCurrentStep() {
    switch (controller.currentStep.value) {
      case CollageStep.selectMode:
        return _buildModeSelection();
      case CollageStep.selectImages:
        return _buildImageSelection();
      case CollageStep.gridEditor:
        return _buildGridEditor();
    }
  }

  Widget _buildModeSelection() {
    return ModeSelectionWidget(
      controller: controller,
      themeHelper: themeHelper,
    );
  }

  Widget _buildImageSelection() {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Select Photos',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: controller.isMobile.value
                ? themeHelper.sectionTitleSize
                : themeHelper.appBarTitleSize,
            fontFamily: 'Quicksand',
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: controller.goBackToModeSelection,
        ),
        actions: [
          Obx(
            () => controller.selectedPhotosPreview.isNotEmpty
                ? Container(
                    margin: const EdgeInsets.all(8),
                    child: ElevatedButton(
                      onPressed: controller.proceedToGridEditor,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeHelper.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Next',
                            style: TextStyle(
                              fontSize: controller.isMobile.value
                                  ? themeHelper.smallTextSize
                                  : themeHelper.bodyTextSize,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Quicksand',
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward,
                            size: controller.isMobile.value ? 14 : 16,
                          ),
                        ],
                      ),
                    ),
                  )
                : Container(
                    margin: const EdgeInsets.only(right: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '1-12 photos',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: controller.isMobile.value ? 10 : 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Quicksand',
                      ),
                    ),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: EdgeInsets.all(controller.isMobile.value ? 12 : 16),
            padding: EdgeInsets.all(controller.isMobile.value ? 12 : 16),
            decoration: BoxDecoration(
              color: themeHelper.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: themeHelper.primaryColor, width: 1),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: themeHelper.primaryColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(
                            () => Text(
                              controller.getPhotoCountMessage(),
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: controller.isMobile.value ? 12 : 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Drag to reorder • Tap ✖ to remove • Tap ➕ to add more',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: controller.isMobile.value ? 10 : 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        themeHelper.primaryColor,
                        themeHelper.getLighterShade(themeHelper.primaryColor),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.auto_fix_high,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '🎯 Smart AI Centering Active',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: controller.isMobile.value ? 12 : 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Your most attractive photo will be automatically centered in the collage!',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: controller.isMobile.value ? 9 : 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Obx(() {
            if (controller.selectedPhotosPreview.isNotEmpty) {
              return Container(
                height: controller.isMobile.value ? 100 : 120,
                margin: EdgeInsets.symmetric(
                  horizontal: controller.isMobile.value ? 12 : 16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ReorderableListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.selectedPhotosPreview.length,
                        onReorder: controller.reorderSelectedPhotos,
                        proxyDecorator: (child, index, animation) {
                          return Material(
                            elevation: 8,
                            borderRadius: BorderRadius.circular(8),
                            child: child,
                          );
                        },
                        itemBuilder: (context, index) {
                          final photo = controller.selectedPhotosPreview[index];
                          final size = controller.isMobile.value ? 80.0 : 90.0;

                          return Container(
                            key: ValueKey(
                              photo.id,
                            ), // or photo.path, or a hash of photo.originalImageBytes

                            width: size,
                            height: size,
                            margin: const EdgeInsets.only(right: 8),
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: themeHelper.primaryColor,
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image.memory(
                                      photo.originalImageBytes,
                                      fit: BoxFit.cover,
                                      width: size,
                                      height: size,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: -5,
                                  right: -5,
                                  child: GestureDetector(
                                    onTap: () => controller.removeFromSelection(
                                      index,
                                    ),
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.3,
                                            ),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 4,
                                  left: 4,
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: themeHelper.primaryColor,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${index + 1}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  left: 4,
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: ReorderableDragStartListener(
                                      index: index,
                                      child: Container(
                                        width: 20,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(
                                            alpha: 0.7,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.drag_handle,
                                          color: Colors.white,
                                          size: 10,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            } else {
              return const SizedBox.shrink();
            }
          }),
          Expanded(
            child: Obx(
              () => controller.isLoading.value
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            color: themeHelper.primaryColor,
                          ),
                          Text(
                            'Loading photos...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    if (!kIsWeb) {
                                      await controller
                                          .selectPhotosFromGallery();
                                    } else {
                                      try {
                                        controller.isLoading.value = true;

                                        final List<XFile> images =
                                            await ImagePicker().pickMultiImage(
                                          maxWidth: 2048,
                                          maxHeight: 2048,
                                          imageQuality: 85,
                                        );

                                        if (images.isNotEmpty) {
                                          final newPhotos = <GridPhotoItem>[];

                                          for (int i = 0;
                                              i < images.length;
                                              i++) {
                                            final imageFile = images[i];
                                            final imageBytes =
                                                await imageFile.readAsBytes();

                                            if (imageBytes.length >
                                                20 * 1024 * 1024) continue;

                                            final id = imageFile.name +
                                                imageBytes.length.toString();
                                            final exists = controller
                                                .selectedPhotosPreview
                                                .any((p) => p.id == id);

                                            if (!exists) {
                                              final photoItem = GridPhotoItem(
                                                id: id,
                                                originalImageBytes: imageBytes,
                                                scale: 1.0,
                                                imageOffset: Offset.zero,
                                                fitMode: ImageFitMode.fit,
                                              );
                                              await controller.loadImage(
                                                photoItem,
                                              );
                                              newPhotos.add(photoItem);
                                            }
                                          }

                                          final totalPhotos = controller
                                                  .selectedPhotosPreview
                                                  .length +
                                              newPhotos.length;

                                          if (totalPhotos > 18) {
                                            final remaining = 18 -
                                                controller.selectedPhotosPreview
                                                    .length;
                                            controller.showErrorMessage(
                                              'You can only select up to $remaining more photos!',
                                            );
                                          } else {
                                            controller.selectedPhotosPreview
                                                .addAll(newPhotos);
                                            if (newPhotos.isNotEmpty) {
                                              controller.showSuccessMessage(
                                                '${newPhotos.length} new photos added!',
                                              );
                                            }
                                          }
                                        }
                                      } catch (e) {
                                        controller.showErrorMessage(
                                          'Failed to load images: $e',
                                        );
                                      } finally {
                                        controller.isLoading.value = false;
                                      }
                                    }
                                  },
                                  child: Container(
                                    width:
                                        controller.isMobile.value ? 100 : 120,
                                    height:
                                        controller.isMobile.value ? 100 : 120,
                                    decoration: BoxDecoration(
                                      color: themeHelper.primaryColor
                                          .withAlpha(25),
                                      borderRadius: BorderRadius.circular(
                                        controller.isMobile.value ? 50 : 60,
                                      ),
                                      border: Border.all(
                                        color: themeHelper.primaryColor,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.add_photo_alternate,
                                      color: themeHelper.primaryColor,
                                      size: controller.isMobile.value ? 40 : 50,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  'Tap to select photos',
                                  style: TextStyle(
                                    color: themeHelper.primaryColor,
                                    fontSize:
                                        controller.isMobile.value ? 16 : 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Choose 1-12 photos for your collage',
                                  style: TextStyle(
                                    color: themeHelper.primaryColor,
                                    fontSize:
                                        controller.isMobile.value ? 12 : 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 30),
                                ElevatedButton(
                                  onPressed: () async {
                                    if (!kIsWeb) {
                                      await controller
                                          .selectPhotosFromGallery();
                                    } else {
                                      try {
                                        controller.isLoading.value = true;

                                        final List<XFile> images =
                                            await ImagePicker().pickMultiImage(
                                          maxWidth: 2048,
                                          maxHeight: 2048,
                                          imageQuality: 85,
                                        );

                                        if (images.isNotEmpty) {
                                          final newPhotos = <GridPhotoItem>[];

                                          for (int i = 0;
                                              i < images.length;
                                              i++) {
                                            final imageFile = images[i];
                                            final imageBytes =
                                                await imageFile.readAsBytes();

                                            if (imageBytes.length >
                                                20 * 1024 * 1024) continue;

                                            final id = imageFile.name +
                                                imageBytes.length.toString();
                                            final exists = controller
                                                .selectedPhotosPreview
                                                .any((p) => p.id == id);

                                            if (!exists) {
                                              final photoItem = GridPhotoItem(
                                                id: id,
                                                originalImageBytes: imageBytes,
                                                scale: 1.0,
                                                imageOffset: Offset.zero,
                                                fitMode: ImageFitMode.fit,
                                              );
                                              await controller.loadImage(
                                                photoItem,
                                              );
                                              newPhotos.add(photoItem);
                                            }
                                          }

                                          final totalPhotos = controller
                                                  .selectedPhotosPreview
                                                  .length +
                                              newPhotos.length;

                                          if (totalPhotos > 18) {
                                            final remaining = 18 -
                                                controller.selectedPhotosPreview
                                                    .length;
                                            controller.showErrorMessage(
                                              'You can only select up to $remaining more photos!',
                                            );
                                          } else {
                                            controller.selectedPhotosPreview
                                                .addAll(newPhotos);
                                            if (newPhotos.isNotEmpty) {
                                              controller.showSuccessMessage(
                                                '${newPhotos.length} new photos added!',
                                              );
                                            }
                                          }
                                        }
                                      } catch (e) {
                                        controller.showErrorMessage(
                                          'Failed to load images: $e',
                                        );
                                      } finally {
                                        controller.isLoading.value = false;
                                      }
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: themeHelper.primaryColor,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(
                                      horizontal:
                                          controller.isMobile.value ? 24 : 32,
                                      vertical:
                                          controller.isMobile.value ? 12 : 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.photo_library),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Choose Photos',
                                        style: TextStyle(
                                          fontSize: controller.isMobile.value
                                              ? 14
                                              : 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridEditor() {
    return WillPopScope(
      onWillPop: () async {
        if (_isShowingBackConfirmation) {
          _hideBackConfirmationPopup();
          return false;
        }
        _handleBackPress();
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Obx(
                () => controller.isMobile.value
                    ? _buildMobileGridEditor()
                    : _buildDesktopGridEditor(),
              ),
              // Add this line - the back confirmation popup
              _buildBackConfirmationPopup(),
            ],
          ),
        ),
      ),
    );
  }

// Replace ONLY the _buildMobileGridEditor() method with this:
  Widget _buildMobileGridEditor() {
    return Stack(
      children: [
        Obx(
          () => GestureDetector(
            onTap: () {
              if (_isShowingBackConfirmation) {
                _hideBackConfirmationPopup();
                return;
              }
              controller.handleCanvasTapWithCollapse();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.only(
                bottom: controller.dynamicBottomNavHeight.value,
              ),
              child: Column(
                children: [
                  _buildMobileTopToolbar(),
                  Expanded(
                    child: Container(
                      color: themeHelper.primaryColor.withValues(alpha: 0.1),
                      child: Stack(
                        children: [
                          Center(
                            child: Obx(() {
                              // Trigger rebuilds for reactive updates
                              controller.backgroundType.value;
                              controller.gradientColors.length;
                              controller.backgroundColor.value;
                              return _buildEnhancedGridCanvas();
                            }),
                          ),
                          _buildFloatingActions(),
                          Obx(
                            () => controller.isDrawingMode.value
                                ? _buildDrawingModeIndicator()
                                : const SizedBox.shrink(),
                          ),
                          Obx(
                            () => controller.isExportMode.value ||
                                    controller.isSaving.value
                                ? _buildExportProgressIndicator()
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Bottom Navigation with enhanced state management
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Obx(() {
            final bool isPhotoToolbarVisible =
                controller.showPhotoOptions.value &&
                    controller.selectedPhotoIndex.value >= 0;

            return AbsorbPointer(
              absorbing: isPhotoToolbarVisible,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: isPhotoToolbarVisible ? 0.1 : 1.0,
                child: _buildEnhancedDynamicBottomNav(),
              ),
            );
          }),
        ),

        // PhotoActionToolbar with improved positioning logic
        Positioned(
          left: 0,
          right: 0,
          bottom: _calculatePhotoToolbarBottom(),
          child: Obx(() {
            if (controller.showPhotoOptions.value &&
                controller.selectedPhotoIndex.value >= 0) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, -4),
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: PhotoActionToolbar(
                  selectedPhotoIndex: controller.selectedPhotoIndex.value,
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ),
        // Text Tool Overlay
        Positioned.fill(
          child: _buildCompleteTextToolOverlay(),
        ),

        // Eyedropper overlay (ColorZilla-like sampling)
        Positioned.fill(
          child: _buildEyedropperOverlay(),
        ),

        // Full Color Picker Overlay
        Positioned.fill(
          child: _buildFullColorPickerOverlay(),
        ),
      ],
    );
  }

  double _calculatePhotoToolbarBottom() {
    final double currentBottomNavHeight =
        controller.dynamicBottomNavHeight.value;

    // Constants for better maintainability
    const double minBottomNavHeight = 80.0;
    const double expandedThreshold = 120.0;
    const double toolbarOverlapOffset =
        70.0; // Much more overlap - toolbar goes much lower when expanded
    const double collapsedOffset =
        60.0; // Position when bottom nav is collapsed

    if (currentBottomNavHeight > expandedThreshold) {
      // When bottom nav is expanded, position toolbar much lower with significant overlap
      return currentBottomNavHeight - toolbarOverlapOffset;
    } else {
      // When bottom nav is collapsed, position toolbar higher up
      return collapsedOffset;
    }
  }

  Widget _buildDesktopGridEditor() {
    return Row(
      children: [
        if (controller.isDesktop.value)
          Container(
            width: 250,
            color: themeHelper.primaryColor.withValues(alpha: 0.1),
            child: _buildDesktopSidebar(),
          ),
        Expanded(
          child: Stack(
            children: [
              GestureDetector(
                onTap: () {
                  if (_isShowingBackConfirmation) {
                    _hideBackConfirmationPopup();
                    return;
                  }
                  controller.handleCanvasTapWithCollapse();
                },
                child: Obx(
                  () => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: EdgeInsets.only(
                      bottom: controller.dynamicBottomNavHeight.value,
                    ),
                    child: Column(
                      children: [
                        _buildDesktopTopToolbar(),
                        Expanded(
                          child: Container(
                            color: themeHelper.primaryColor.withValues(
                              alpha: 0.1,
                            ),
                            child: Stack(
                              children: [
                                Center(child: _buildEnhancedGridCanvas()),
                                _buildFloatingActions(),
                                Obx(
                                  () => controller.isDrawingMode.value
                                      ? _buildDrawingModeIndicator()
                                      : const SizedBox.shrink(),
                                ),
                                Obx(
                                  () => controller.isExportMode.value ||
                                          controller.isSaving.value
                                      ? _buildExportProgressIndicator()
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom Navigation with transparency and disabled state
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Obx(() {
                  final bool isPhotoToolbarVisible =
                      controller.showPhotoOptions.value &&
                          controller.selectedPhotoIndex.value >= 0;

                  return AbsorbPointer(
                    absorbing:
                        isPhotoToolbarVisible, // Disable interactions when photo toolbar is visible
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: isPhotoToolbarVisible
                          ? 0.3
                          : 1.0, // Make transparent when photo toolbar is visible
                      child: _buildEnhancedDesktopBottomNav(),
                    ),
                  );
                }),
              ),

              // PhotoActionToolbar positioned to overlap bottom nav when expanded
              Positioned(
                left: 0,
                right: 0,
                bottom: controller.dynamicBottomNavHeight.value > 120
                    ? 80.0
                    : 0.0, // Overlap when expanded, at bottom when collapsed
                child: Obx(() {
                  if (controller.showPhotoOptions.value &&
                      controller.selectedPhotoIndex.value >= 0) {
                    return Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: PhotoActionToolbar(
                        selectedPhotoIndex: controller.selectedPhotoIndex.value,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedDynamicBottomNav() {
    return Obx(() {
      final screenHeight = Get.height;
      final maxSafeHeight = screenHeight * 0.8;
      final actualHeight = math.min(
        controller.dynamicBottomNavHeight.value,
        maxSafeHeight,
      );
      final isCollapsed =
          actualHeight <= 100; // Consider collapsed if height <= 100

      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        height: actualHeight,
        decoration: BoxDecoration(
          color: themeHelper.primaryColor.withValues(alpha: 0.1),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          children: [
            _buildNavHeader(),
            _buildUndoRedoRow(), // Always show undo/redo
            _buildEnhancedToolTabs(),
            if (!isCollapsed) // FIX: Only show content when not collapsed
              Expanded(
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: actualHeight -
                        94, // Account for header(20) + undo/redo(24) + tabs(50)
                  ),
                  child: _buildDynamicToolContent(),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildUndoRedoRow() {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
      child: Row(
        children: [
          // Undo button on the left
          Obx(
            () => GestureDetector(
              onTap: controller.canUndo() ? controller.enhancedUndo : null,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: controller.canUndo()
                      ? Colors.white12
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  Icons.undo,
                  color: controller.canUndo() ? Colors.white : Colors.white38,
                  size: 24,
                ),
              ),
            ),
          ),

          const Spacer(),

          // // Counter in the center
          // Obx(
          //   () => Container(
          //     padding: const EdgeInsets.symmetric(
          //       horizontal: 4,
          //       vertical: 1,
          //     ),
          //     decoration: BoxDecoration(
          //       color: Colors.white12,
          //       borderRadius: BorderRadius.circular(3),
          //     ),
          //     child: Text(
          //       '${controller.currentUndoRedoIndex.value + 1}/${controller.undoRedoStack.length}',
          //       style: const TextStyle(
          //         color: Colors.white70,
          //         fontSize: 9,
          //         fontWeight: FontWeight.w500,
          //       ),
          //     ),
          //   ),
          // ),

          const Spacer(),

          // Redo button on the right
          Obx(
            () => GestureDetector(
              onTap: controller.canRedo() ? controller.enhancedRedo : null,
              child: Container(
                width: 44,
                height: 24,
                decoration: BoxDecoration(
                  color: controller.canRedo()
                      ? Colors.white12
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  Icons.redo,
                  color: controller.canRedo() ? Colors.white : Colors.white38,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedToolTabs() {
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          _buildEnhancedToolTab('Gallery', Icons.photo_library),
          _buildEnhancedToolTab('Layout', Icons.grid_view),
          _buildEnhancedToolTab('Border', Icons.border_outer),
          _buildEnhancedToolTab('Canvas', Icons.crop),
          _buildEnhancedToolTab('Background', Icons.wallpaper),
          _buildEnhancedToolTab('Filter', Icons.filter),
          _buildEnhancedToolTab('Adjust', Icons.tune),
          _buildEnhancedToolTab('Effect', Icons.auto_awesome),
          _buildEnhancedToolTab('Text', Icons.text_fields),
          _buildEnhancedToolTab('Stickers', Icons.emoji_emotions),
          _buildEnhancedToolTab('Doodle', Icons.brush),
          _buildEnhancedToolTab('Frame', Icons.crop_portrait),
          _buildEnhancedToolTab('Rotate', Icons.rotate_right),
        ],
      ),
    );
  }

  Widget _buildEnhancedToolTab(String title, IconData icon) {
    final isActive = controller.activeToolTab.value == title;

    return GestureDetector(
      onTap: () => controller.selectToolWithSmartExpansion(title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: controller.isBottomNavExpanded.value ? 70 : 60,
        decoration: BoxDecoration(
          color: isActive ? themeHelper.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: themeHelper.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : Colors.grey,
              size: controller.isBottomNavExpanded.value ? 18 : 16,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey,
                fontSize: controller.isBottomNavExpanded.value ? 9 : 8,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicToolContent() {
    return Obx(
      () => controller.isContentScrollable.value
          ? SingleChildScrollView(
              child: Container(
                constraints: BoxConstraints(
                  minHeight: controller.targetContentHeight.value - 10,
                ),
                child: _buildToolContent(),
              ),
            )
          : SizedBox(
              height: controller.targetContentHeight.value - 10,
              child: _buildToolContent(),
            ),
    );
  }

  Widget _buildNyotaImageContent(
    GridPhotoItem photo,
    EnhancedGridCell cell,
    double width,
    double height,
    int index, // <-- Added this
  ) {
    List<Widget> stackChildren = [];

    Widget content = Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..translate(photo.imageOffset.dx, photo.imageOffset.dy)
        ..rotateZ(photo.rotation * math.pi / 180)
        ..scale(photo.scale)
        ..scale(
          photo.isFlippedH ? -1.0 : 1.0,
          photo.isFlippedV ? -1.0 : 1.0,
        )
        ..rotateZ(cell.rotation * math.pi / 180),
      child: ColorFiltered(
        colorFilter: controller.getCombinedFilterMatrix(
          photo,
          index, // now we can pass index directly
        ),
        child: Opacity(
          opacity: photo.opacity * cell.opacity,
          child: _buildImageWithCrop(photo, width, height),
        ),
      ),
    );

    if (cell.shape != ShapeType.rectangle) {
      content = ClipPath(
        clipper: ShapeClipper(cell.shape, rotation: cell.rotation),
        child: content,
      );
    }

    stackChildren.add(Positioned.fill(child: content));

    if (controller.getActiveEffectForPhoto(index) != null) {
      stackChildren.add(
        Positioned.fill(child: _buildPhotoEffectOverlay(photo, index)),
      );
    }

    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(),
      clipBehavior: Clip.hardEdge,
      child: Stack(children: stackChildren),
    );
  }

  Widget _buildNyotaPhotoContainer(
    GridPhotoItem photo,
    EnhancedGridCell cell,
    int index,
    double width,
    double height,
  ) {
    final isDragTarget = photo.isDragTarget;
    final isSelected = photo.isSelected;
    final cornerRadius = controller.cornerRadius.value;

    return GestureDetector(
      onTap: () {
        controller.handlePhotoTap(index);
      },
      onDoubleTap: () => controller.handleNyotaDoubleTap(index),
      onLongPress: () => controller.handleNyotaLongPress(index),
      onScaleStart: (details) =>
          controller.handleEnhancedScaleStart(index, details),
      onScaleUpdate: (details) =>
          controller.handleEnhancedScaleUpdate(index, details),
      onScaleEnd: (details) =>
          controller.handleEnhancedScaleEnd(index, details),
      behavior: HitTestBehavior.opaque,
      onLongPressStart: (details) => _handleNyotaLongPressStart(details, index),
      onLongPressMoveUpdate: controller.isDraggingPhoto.value
          ? (details) => _handleNyotaLongPressDrag(details, index)
          : null,
      onLongPressEnd: controller.isDraggingPhoto.value
          ? (details) => _handleNyotaLongPressEnd(details, index)
          : null,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(cornerRadius),
          border: _getNyotaBorder(photo, isDragTarget),
          boxShadow: _getNyotaShadow(photo, isDragTarget, cell),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildNyotaImageContent(photo, cell, width, height, index),
            _buildIndividualPhotoEffectOverlay(photo, index),
            if (isSelected && !isDragTarget)
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: themeHelper.primaryColor,
                    width: 0.1,
                  ),
                  borderRadius: BorderRadius.circular(cornerRadius),
                ),
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.white.withOpacity(0.5),
                      width: 0.1,
                    ),
                    borderRadius: BorderRadius.circular(cornerRadius - 4),
                  ),
                ),
              ),
            if (isDragTarget)
              Container(
                decoration: BoxDecoration(
                  color: themeHelper.primaryColor.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(cornerRadius),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.swap_horiz, color: Colors.white, size: 32),
                      SizedBox(height: 4),
                      Text(
                        'SWAP',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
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

  Widget? _buildNyotaStyledPhoto(
    GridPhotoItem photo,
    EnhancedGridCell cell,
    int index,
  ) {
    final canvasW = controller.dynamicCanvasWidth.value;
    final canvasH = controller.dynamicCanvasHeight.value;

    final x = cell.bounds.left * canvasW;
    final y = cell.bounds.top * canvasH;
    final width = cell.bounds.width * canvasW;
    final height = cell.bounds.height * canvasH;

    if (width <= 0 || height <= 0) return null;

    return Positioned(
      left: x,
      top: y,
      width: width,
      height: height,
      child: _buildNyotaPhotoContainer(photo, cell, index, width, height),
    );
  }

  List<Widget> _buildEnhancedGridPhotos() {
    final layout = controller.currentEnhancedLayout.value;
    if (layout == null || controller.photos.isEmpty) {
      return [];
    }

    final List<Widget> photoWidgets = [];

    final sortedCells = List<EnhancedGridCell>.from(layout.cells);
    sortedCells.sort((a, b) => a.zIndex.compareTo(b.zIndex));

    for (final cell in sortedCells) {
      if (cell.photoIndex < controller.photos.length) {
        final photo = controller.photos[cell.photoIndex];

        final photoWidget = _buildNyotaStyledPhoto(
          photo,
          cell,
          cell.photoIndex,
        );

        if (photoWidget != null) {
          photoWidgets.add(photoWidget);
        }
      }
    }

    return photoWidgets;
  }

  Widget _buildImageWithCrop(GridPhotoItem photo, double width, double height) {
    if (photo.isCropped && photo.cropRect != null) {
      return ClipRect(
        child: Container(
          width: width,
          height: height,
          child: FutureBuilder<ui.Image>(
            future: _loadImageFromBytes(photo.originalImageBytes),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data != null) {
                return CustomPaint(
                  painter: CroppedImagePainterFixed(
                    image: snapshot.data!,
                    sourceRect: photo.cropRect!,
                  ),
                  size: Size(width, height),
                );
              } else {
                return Container(
                  color: Colors.grey[800],
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                );
              }
            },
          ),
        ),
      );
    } else {
      return FittedBox(
        fit: BoxFit.cover,
        child: Image.memory(
          photo.originalImageBytes,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[800],
              child: const Center(child: Icon(Icons.error, color: Colors.red)),
            );
          },
        ),
      );
    }
  }

  Future<ui.Image> _loadImageFromBytes(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  void _handleNyotaLongPressStart(LongPressStartDetails details, int index) {
    print('🔄 Starting photo swap mode');

    if (controller.isImageManipulationMode.value) {
      print('❌ Cannot swap while in manipulation mode');
      return;
    }

    startPhotoDragForSwap(index, details.localPosition);
    // HapticFeedback.mediumImpact();
  }

  void _handleNyotaLongPressDrag(
    LongPressMoveUpdateDetails details,
    int index,
  ) {
    if (!controller.isDraggingPhoto.value ||
        controller.draggedPhotoIndex.value != index) return;

    final RenderBox? box = Get.context?.findRenderObject() as RenderBox?;
    if (box != null) {
      final globalPosition = details.globalPosition;
      controller.updatePhotoDragPosition(index, globalPosition);
    }
  }

  void _handleNyotaLongPressEnd(LongPressEndDetails details, int index) {
    if (!controller.isDraggingPhoto.value) return;

    print('🔄 Completing photo swap');

    final RenderBox? box = Get.context?.findRenderObject() as RenderBox?;
    if (box != null) {
      final globalPosition = details.globalPosition;
      controller.completePhotoDrag(
        index,
        Offset.zero,
      ); // We handle positioning in updatePhotoDragPosition
    }
  }

  bool _canStartSwap(int index) {
    return !controller.isImageManipulationMode.value &&
        !controller.isContentManipulation.value &&
        index >= 0 &&
        index < controller.photos.length;
  }

  void startPhotoDragForSwap(int index, Offset localPosition) {
    if (!_canStartSwap(index)) {
      print('❌ Cannot start swap - conditions not met');
      return;
    }

    print('🔄 Starting Nyota-style photo swap for photo $index');

    controller.isDraggingPhoto.value = true;
    controller.draggedPhotoIndex.value = index;

    controller.isContentManipulation.value = false;
    controller.isImageManipulationMode.value = false;

    controller.photos[index] = controller.photos[index].copyWith(
      isDragging: true,
    );

    for (int i = 0; i < controller.photos.length; i++) {
      if (i != index) {
        controller.photos[i] = controller.photos[i].copyWith(
          isDragTarget: false,
        );
      }
    }

    controller.photos.refresh();

    // if (controller.isMobile.value) {
    //   HapticFeedback.mediumImpact();
    // }

    controller.showSuccessMessage('Drag to another photo to swap! 🔄');
  }

  Widget _buildEnhancedGridCanvas() {
    return RepaintBoundary(
      key: controller.canvasKey,
      child: GestureDetector(
        onTap: () {
          if (!controller.isDrawingMode.value) {
            if (kDebugMode) {
              print('🎯 Canvas tapped - deselecting all photos');
            }
            controller.deselectAllPhotos();
            controller.handleCanvasTapWithCollapse();
          }
        },
        onPanStart: controller.isDrawingMode.value
            ? (details) =>
                controller.startDrawingOnCanvas(details.localPosition)
            : null,
        onPanUpdate: controller.isDrawingMode.value
            ? (details) =>
                controller.updateDrawingOnCanvas(details.localPosition)
            : null,
        onPanEnd: controller.isDrawingMode.value
            ? (details) => controller.finishDrawingOnCanvas()
            : null,
        behavior: HitTestBehavior.translucent,
        child: Transform(
          transform: Matrix4.identity()
            ..translate(
              controller.canvasPan.value.dx,
              controller.canvasPan.value.dy,
            )
            ..scale(controller.canvasZoom.value)
            ..rotateZ(controller.canvasRotation.value * math.pi / 180),
          child: Obx(() {
            final bgType = controller.backgroundType.value;
            final bgColor = controller.backgroundColor.value;
            final gradColors = controller.gradientColors.toList();

            return Container(
              width: controller.dynamicCanvasWidth.value,
              height: controller.dynamicCanvasHeight.value,
              decoration: BoxDecoration(
                color: bgType == BackgroundType.color ? bgColor : null,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  if (bgType == BackgroundType.gradient)
                    _buildFixedGradientBackground(),
                  if (bgType == BackgroundType.pattern)
                    _buildPatternBackground(),
                  if (bgType == BackgroundType.blur)
                    _buildFixedBlurBackground(),
                  if (bgType == BackgroundType.image) _buildImageBackground(),
                  ..._buildEnhancedGridPhotos(),
                  ..._buildStickersLayer(),
                  if (controller.doodlePaths.isNotEmpty ||
                      controller.isDrawingMode.value)
                    _buildEnhancedDoodleLayer(),
                  ...controller.textItems.asMap().entries.map((entry) {
                    final index = entry.key;
                    final textItem = entry.value;
                    return _buildTextItemWithEnhancedControls(textItem, index);
                  }),
                  ...controller.stickers.asMap().entries.map((entry) {
                    final index = entry.key;
                    final sticker = entry.value;
                    return _buildStickerWithControls(sticker, index);
                  }),
                  if (controller.effects.any((e) => e.isActive))
                    _buildWorkingEffectsOverlay(),
                  if (controller.frameType.value != 'None')
                    _buildFrameOverlay(),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildFixedGradientBackground() {
    return Positioned.fill(
      child: Obx(() {
        final gradColors = controller.gradientColors.toList();
        final opacity = controller.backgroundOpacity.value;
        final scale = controller.backgroundScale.value;

        // Alternative: Mix with white/black based on scale
        final scaledColors = gradColors.isNotEmpty
            ? gradColors
                .map((color) => _mixGradientColor(color, scale))
                .toList()
            : [
                _mixGradientColor(Colors.blue, scale),
                _mixGradientColor(Colors.purple, scale),
              ];

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: scaledColors,
              begin: controller.gradientBegin.value ?? Alignment.topLeft,
              end: controller.gradientEnd.value ?? Alignment.bottomRight,
              stops: _getGradientStops(scale),
            ),
          ),
        );
      }),
    );
  }

  Color _mixGradientColor(Color baseColor, double scale) {
    if (scale < 1.0) {
      // Mix with white for lighter colors
      final mixRatio = (1.0 - scale).clamp(0.0, 0.7);
      return Color.lerp(baseColor, Colors.white, mixRatio) ?? baseColor;
    } else {
      // For higher scales, make colors more vibrant and darker
      final mixRatio = ((scale - 1.0) / 2.0).clamp(0.0, 0.8);

      // Create a more vibrant/darker version by adjusting RGB directly
      final red =
          (baseColor.red * (1.0 + mixRatio * 0.5)).clamp(0, 255).toInt();
      final green =
          (baseColor.green * (1.0 + mixRatio * 0.5)).clamp(0, 255).toInt();
      final blue =
          (baseColor.blue * (1.0 + mixRatio * 0.5)).clamp(0, 255).toInt();

      final enhancedColor = Color.fromARGB(baseColor.alpha, red, green, blue);

      // If scale is very high, mix with a contrasting darker shade
      if (scale > 2.0) {
        final darkMixRatio = ((scale - 2.0) / 1.0).clamp(0.0, 0.6);
        final darkerColor = Color.fromARGB(
          baseColor.alpha,
          (baseColor.red * 0.3).toInt(),
          (baseColor.green * 0.3).toInt(),
          (baseColor.blue * 0.3).toInt(),
        );
        return Color.lerp(enhancedColor, darkerColor, darkMixRatio) ??
            enhancedColor;
      }

      return enhancedColor;
    }
  }

  List<double>? _getGradientStops(double scale) {
    if (scale <= 0.5) {
      return [0.0, 1.0]; // Sharp transition
    } else if (scale >= 2.0) {
      return [0.0, 0.3, 0.7, 1.0]; // More color bands
    }
    return null; // Default smooth gradient
  }

  Widget _buildFixedBlurBackground() {
    return Positioned.fill(
      child: Obx(() {
        if (controller.blurPhotoIndex.value < controller.photos.length) {
          final photo = controller.photos[controller.blurPhotoIndex.value];
          final opacity = controller.backgroundOpacity.value;
          final scale = controller.backgroundScale.value;

          // Scale affects blur intensity (1-30 sigma range)
          final blurSigma = (scale * 15.0).clamp(1.0, 30.0);

          return Opacity(
            opacity: opacity,
            child: ImageFiltered(
              imageFilter:
                  ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: Image.memory(
                photo.originalImageBytes,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      }),
    );
  }

  Widget _buildEnhancedDoodleLayer() {
    return Positioned.fill(
      child: Obx(
        () => CustomPaint(
          size: Size(
            controller.dynamicCanvasWidth.value,
            controller.dynamicCanvasHeight.value,
          ),
          painter: EnhancedDoodlePainter(
            paths: controller.doodlePaths,
            currentPath: controller.currentDrawingPath.value,
            isDrawing: controller.isDrawingMode.value,
          ),
        ),
      ),
    );
  }

  Widget _buildImageBackground() {
    return Obx(() {
      if (controller.backgroundImageBytes.value != null) {
        return Positioned.fill(
          child: ClipRect(
            child: Opacity(
              opacity: controller.backgroundOpacity.value,
              child: Transform.scale(
                scale: controller.backgroundScale.value,
                child: Image.memory(
                  controller.backgroundImageBytes.value!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[800],
                      child: const Center(
                        child: Icon(Icons.error, color: Colors.red),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    });
  }

  Border? _getNyotaBorder(GridPhotoItem photo, bool isDragTarget) {
    if (isDragTarget) {
      return Border.all(color: themeHelper.primaryColor, width: 3);
    }

    if (photo.isSelected) {
      return Border.all(color: themeHelper.primaryColor, width: 2);
    }

    if (controller.showBorder.value) {
      return Border.all(
        color: controller.borderColor.value,
        width: controller.borderWidth.value,
      );
    }

    return null;
  }

  List<BoxShadow>? _getNyotaShadow(
    GridPhotoItem photo,
    bool isDragTarget,
    EnhancedGridCell cell,
  ) {
    if (isDragTarget) {
      return [
        BoxShadow(
          color: themeHelper.primaryColor.withValues(alpha: 0.6),
          blurRadius: 20,
          offset: const Offset(0, 10),
          spreadRadius: 2,
        ),
      ];
    }

    if (photo.isSelected) {
      return [
        BoxShadow(
          color: themeHelper.primaryColor.withValues(alpha: 0.3),
          blurRadius: 12,
          offset: const Offset(0, 6),
          spreadRadius: 1,
        ),
      ];
    }

    if (photo.isDragging || cell.zIndex > 0) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.3),
          blurRadius: 15,
          offset: Offset(0, cell.zIndex * 3.0 + 5),
        ),
      ];
    }

    return null;
  }

  void _showEnhancedExportOptions() {
    final hasAnimatedEffects = controller.hasActiveAnimatedEffects();

    showDialog(
      context: Get.context!,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [themeHelper.primaryColor, Color(0xFFD946EF)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.download,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Export Collage',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Nyota style • Pro quality',
                  style: TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ),
          ],
        ),
        content: SizedBox(
          width: controller.isMobile.value ? 320 : 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildEnhancedExportSection('Static Image', [
                _buildNyotaExportOption(
                  'Download Image',
                  'Save as high-quality image',
                  Icons.hd,
                  const Color(0xFF9C27B0),
                  () => _exportWithOptions('4K', 'PNG'),
                ),
              ]),
              if (hasAnimatedEffects) ...[
                const SizedBox(height: 16),
                _buildEnhancedExportSection('Animated Effects', [
                  _buildNyotaExportOption(
                    'Download Animated GIF',
                    'Save with live effects (5 seconds)',
                    Icons.gif,
                    const Color(0xFFFF6B35),
                    () => _exportAnimatedGif(),
                  ),
                ]),
              ],
              const SizedBox(height: 16),
              _buildEnhancedExportSection('Quick Share', [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNyotaShareButton(
                      'Save',
                      _getPlatformIcon(),
                      themeHelper.primaryColor,
                      () => _exportWithOptions('4K', 'PNG'),
                    ),
                    _buildNyotaShareButton(
                      'Instagram',
                      Icons.camera_alt,
                      const Color(0xFFE4405F),
                      () => _shareToNyotaPlatform('instagram'),
                    ),
                    _buildNyotaShareButton(
                      'WhatsApp',
                      Icons.chat,
                      const Color(0xFF25D366),
                      () => _shareToNyotaPlatform('whatsapp'),
                    ),
                    _buildNyotaShareButton(
                      'More',
                      Icons.share,
                      const Color(0xFF1DA1F2),
                      () => _shareToNyotaPlatform('general'),
                    ),
                  ],
                ),
              ]),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

// FIXED: Removed Get.back() from here
  void _exportAnimatedGif() {
    // Get.back(); // <-- REMOVE THIS LINE
    final settings = controller.getGifSettingsForDevice();

    controller.exportAnimatedGif(
      resolution: settings['resolution'],
      durationSeconds: settings['duration'],
      fps: settings['fps'],
    );
  }

  Widget _buildNyotaExportOption(
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: themeHelper.primaryColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            Get.back(); // This will close the dialog
            onTap(); // This will call _exportAnimatedGif() (without Get.back())
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        description,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.download, color: color, size: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getPlatformIcon() {
    if (kIsWeb) return Icons.download;
    if (Platform.isAndroid) return Icons.android;
    if (Platform.isIOS) return Icons.phone_iphone;
    return Icons.computer;
  }

  Widget _buildNyotaShareButton(
    String platform,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            Get.back();
            onTap();
          },
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          platform,
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
      ],
    );
  }

  void _exportWithOptions(String resolution, String format) {
    controller.exportCollageCleanEnhanced(
      resolution: resolution,
      format: format,
    );
  }

  void _shareToNyotaPlatform(String platform) {
    controller.exportCollageCleanEnhanced(
      resolution: '1080p',
      format: 'PNG',
      directShare: true,
      platform: platform,
    );
  }

  Widget _buildEnhancedExportSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  Widget _buildNavHeader() {
    return Container(
      height: 20,
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 50,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Obx(
            () => Positioned(
              right: 16,
              top: 6,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${(controller.dynamicBottomNavHeight.value / Get.height * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (controller.isContentScrollable.value) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.unfold_more,
                      color: Colors.orange,
                      size: 12,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedDesktopBottomNav() {
    return Obx(
      () => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: controller.dynamicBottomNavHeight.value,
        decoration: BoxDecoration(
          color: themeHelper.primaryColor.withValues(alpha: 0.1),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Obx(
                    () => Text(
                      '${controller.activeToolTab.value} Tool',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.grey,
                        ),
                        onPressed: () => controller.animateBottomNavTo(100.0),
                        tooltip: 'Collapse',
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.keyboard_arrow_up,
                          color: Colors.grey,
                        ),
                        onPressed: () => controller.animateBottomNavTo(
                          controller.calculatePreciseToolContentHeight(
                            controller.activeToolTab.value,
                          ),
                        ),
                        tooltip: 'Expand',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              height: 50,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildDesktopToolTab('Gallery', Icons.photo_library),
                    _buildDesktopToolTab('Layout', Icons.grid_view),
                    _buildDesktopToolTab('Border', Icons.border_outer),
                    _buildDesktopToolTab('Canvas', Icons.crop),
                    _buildDesktopToolTab('Background', Icons.wallpaper),
                    _buildDesktopToolTab('Filter', Icons.filter),
                    _buildDesktopToolTab('Adjust', Icons.tune),
                    _buildDesktopToolTab('Effect', Icons.auto_awesome),
                    _buildDesktopToolTab('Text', Icons.text_fields),
                    _buildDesktopToolTab('Stickers', Icons.emoji_emotions),
                    _buildDesktopToolTab('Doodle', Icons.brush),
                    _buildDesktopToolTab('Frame', Icons.crop_portrait),
                    _buildDesktopToolTab('Rotate', Icons.rotate_right),
                  ],
                ),
              ),
            ),
            Expanded(child: _buildDynamicToolContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopToolTab(String title, IconData icon) {
    final isActive = controller.activeToolTab.value == title;

    return SizedBox(
      width: 90,
      child: GestureDetector(
        onTap: () => controller.selectToolWithSmartExpansion(title),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isActive ? themeHelper.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: themeHelper.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isActive ? Colors.white : Colors.grey,
                size: 18,
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey,
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActions() {
    return Positioned(
      bottom: 20,
      right: 20,
      child: Column(
        children: [
          Obx(
            () => controller.actionHistory.isNotEmpty
                ? Column(children: [const SizedBox(height: 8)])
                : const SizedBox.shrink(),
          ),
          Obx(
            () => controller.showUndoRedo.value
                ? Column(
                    children: [
                      const SizedBox(height: 8),
                      FloatingActionButton(
                        mini: true,
                        backgroundColor: themeHelper.primaryColor.withValues(
                          alpha: 0.2,
                        ),
                        onPressed: controller.undoDrawing,
                        heroTag: "undo_drawing",
                        child: const Icon(
                          Icons.undo,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FloatingActionButton(
                        mini: true,
                        backgroundColor: themeHelper.primaryColor.withValues(
                          alpha: 0.2,
                        ),
                        onPressed: controller.redoDrawing,
                        heroTag: "redo_drawing",
                        child: const Icon(
                          Icons.redo,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawingModeIndicator() {
    return Positioned(
      top: 20,
      left: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: themeHelper.primaryColor,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.brush, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              'Drawing Mode Active',
              style: TextStyle(
                color: Colors.white,
                fontSize: controller.isMobile.value ? 12 : 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: controller.exitDrawingMode,
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportProgressIndicator() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.8),
        child: Center(
          child: Obx(() {
            final progress = controller.gifCaptureProgress.value;
            final isCapturing = progress <= 0.7;
            final isEncoding = progress > 0.7 && progress < 1.0;
            final isCompleting = progress >= 1.0;

            return Container(
              padding: const EdgeInsets.all(24),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: themeHelper.primaryColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: themeHelper.primaryColor.withValues(alpha: 0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 25,
                    offset: const Offset(0, 15),
                  ),
                  BoxShadow(
                    color: themeHelper.primaryColor.withValues(alpha: 0.2),
                    blurRadius: 40,
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Animated progress indicator with percentage
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 4,
                          backgroundColor: Colors.grey.withValues(alpha: 0.3),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isCapturing
                                ? const Color(0xFF4CAF50)
                                : isEncoding
                                    ? const Color(0xFFFF6B35)
                                    : themeHelper.primaryColor,
                          ),
                        ),
                      ),
                      // Percentage text
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(progress * 100).round()}%',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: controller.isMobile.value ? 16 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          // Status icon
                          Icon(
                            isCapturing
                                ? Icons.camera_alt
                                : isEncoding
                                    ? Icons.gif
                                    : Icons.check_circle,
                            color: isCapturing
                                ? const Color(0xFF4CAF50)
                                : isEncoding
                                    ? const Color(0xFFFF6B35)
                                    : themeHelper.primaryColor,
                            size: 16,
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Dynamic title based on state
                  Text(
                    isCapturing
                        ? 'Capturing HD Frames...'
                        : isEncoding
                            ? 'Encoding Animated GIF...'
                            : isCompleting
                                ? 'Finalizing Export...'
                                : 'Preparing Export...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: controller.isMobile.value ? 18 : 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  // Dynamic subtitle with progress details
                  Text(
                    isCapturing
                        ? 'Processing effects in HD quality\nFrame ${(progress * 100 / 0.7).round()} capturing...'
                        : isEncoding
                            ? 'Creating optimized GIF with smooth effects\nEncoding in progress...'
                            : isCompleting
                                ? 'Saving your animated masterpiece...'
                                : 'Preparing your collage for export...',
                    style: TextStyle(
                      color: Colors.grey.shade300,
                      fontSize: controller.isMobile.value ? 13 : 15,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  // Progress bar for visual feedback
                  Container(
                    width: double.infinity,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              isCapturing
                                  ? const Color(0xFF4CAF50)
                                  : isEncoding
                                      ? const Color(0xFFFF6B35)
                                      : themeHelper.primaryColor,
                              isCapturing
                                  ? const Color(0xFF81C784)
                                  : isEncoding
                                      ? const Color(0xFFFFAB91)
                                      : themeHelper.primaryColor
                                          .withValues(alpha: 0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Status indicator with animated dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        color: themeHelper.primaryColor,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isCapturing
                            ? 'HD Quality • Live Effects'
                            : isEncoding
                                ? 'Optimized • Smooth Playback'
                                : 'Nyota Pro Export',
                        style: TextStyle(
                          color: themeHelper.primaryColor,
                          fontSize: controller.isMobile.value ? 11 : 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildDesktopSidebar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [themeHelper.primaryColor, Color(0xFFD946EF)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.grid_view, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'GRID COLLAGE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Obx(
                        () => Text(
                          '${controller.photos.length} photos • ${controller.currentCanvasRatio.value}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildSmartPositioningSidebarCard(),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                _buildSidebarSection('Quick Actions', [
                  _buildSidebarButton(
                    'Add Photos',
                    Icons.add_photo_alternate,
                    controller.addMorePhotos,
                    themeHelper.primaryColor,
                  ),
                  _buildSidebarButton(
                    'Add Text',
                    Icons.text_fields,
                    controller.addTextItem,
                    const Color(0xFF2196F3),
                  ),
                  _buildSidebarButton(
                    'Auto Switch',
                    Icons.auto_fix_high,
                    controller.cycleEnhancedLayouts,
                    themeHelper.primaryColor,
                  ),
                  _buildSidebarButton(
                    'Export Collage',
                    Icons.download,
                    () => _showExportOptions(),
                    const Color(0xFF9C27B0),
                  ),
                ]),
                const SizedBox(height: 16),
                _buildSidebarSection('Canvas', [
                  Obx(
                    () => _buildSidebarInfo(
                      'Size',
                      '${controller.dynamicCanvasWidth.value.round()} × ${controller.dynamicCanvasHeight.value.round()}px',
                    ),
                  ),
                  Obx(
                    () => _buildSidebarInfo(
                      'Ratio',
                      controller.currentCanvasRatio.value,
                    ),
                  ),
                  Obx(
                    () => _buildSidebarInfo(
                      'Photos',
                      '${controller.photos.length}',
                    ),
                  ),
                  Obx(
                    () => _buildSidebarInfo(
                      'Layout',
                      controller.currentEnhancedLayout.value?.name ?? 'None',
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                _buildSidebarSection('Aspect Ratio', [
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: ['1:1', '4:5', '9:16', '16:9'].map((ratio) {
                      return Obx(() => _buildRatioChip(ratio));
                    }).toList(),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileTopToolbar() {
    return Container(
      height: 50,
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 2), // Minimal padding
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 16),
            onPressed: _handleBackPress,
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
          Expanded(
            child: Text(
              'Grid Editor',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.51,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(() {
                    final isOn = controller.autoPositionEnabled.value;
                    return GestureDetector(
                      onTap: () => controller.toggleAutoPositioning(!isOn),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 35,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isOn ? Colors.white : Colors.white30,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_fix_high,
                              size: 10,
                              color: isOn
                                  ? themeHelper.primaryColor
                                  : Colors.white,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'AI Centric',
                              style: TextStyle(
                                color: isOn
                                    ? themeHelper.primaryColor
                                    : Colors.white,
                                fontSize: 12, // Very small
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(width: 5),
                  const SizedBox(width: 15),
                  Obx(
                    () => controller.isExporting.value
                        ? SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              color: themeHelper.primaryColor,
                              strokeWidth: 1.5,
                            ),
                          )
                        : GestureDetector(
                            onTap: () => _showExportOptions(),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color:
                                    themeHelper.primaryColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Icon(
                                Icons.download,
                                color: themeHelper.primaryColor,
                                size: 26,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

// Update your desktop top toolbar
  Widget _buildDesktopTopToolbar() {
    return Container(
      height: 60,
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: _handleBackPress, // <-- This line changed
          ),
          const Expanded(
            child: Text(
              'Grid Editor',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Row(
            children: [
              Obx(
                () => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Tooltip(
                        message: controller.canUndo()
                            ? 'Undo: ${controller.getUndoDescription()}'
                            : 'Nothing to undo',
                        child: IconButton(
                          icon: Icon(
                            Icons.undo,
                            color: controller.canUndo()
                                ? Colors.white
                                : Colors.white38,
                            size: 18,
                          ),
                          onPressed: controller.canUndo()
                              ? controller.enhancedUndo
                              : null,
                          padding: const EdgeInsets.all(4),
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 20,
                        color: Colors.white24,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'History',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            '${controller.currentUndoRedoIndex.value + 1}/${controller.undoRedoStack.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 1,
                        height: 20,
                        color: Colors.white24,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      Tooltip(
                        message: controller.canRedo()
                            ? 'Redo: ${controller.getRedoDescription()}'
                            : 'Nothing to redo',
                        child: IconButton(
                          icon: Icon(
                            Icons.redo,
                            color: controller.canRedo()
                                ? Colors.white
                                : Colors.white38,
                            size: 18,
                          ),
                          onPressed: controller.canRedo()
                              ? controller.enhancedRedo
                              : null,
                          padding: const EdgeInsets.all(4),
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Obx(
                () => controller.undoRedoStack.isNotEmpty
                    ? PopupMenuButton<int>(
                        icon: const Icon(
                          Icons.history,
                          color: Colors.white70,
                        ),
                        tooltip: 'View History',
                        onSelected: (index) {
                          controller.currentUndoRedoIndex.value = index;
                          controller.restoreState(
                            controller.undoRedoStack[index],
                          );
                          controller.showSuccessMessage(
                            'Jumped to: ${controller.undoRedoStack[index].actionDescription}',
                          );
                        },
                        itemBuilder: (context) {
                          return List.generate(
                            controller.undoRedoStack.length,
                            (index) {
                              final state = controller.undoRedoStack[index];
                              final isCurrent = index ==
                                  controller.currentUndoRedoIndex.value;

                              return PopupMenuItem<int>(
                                value: index,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isCurrent
                                        ? themeHelper.primaryColor
                                            .withOpacity(0.2)
                                        : null,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isCurrent
                                            ? Icons.radio_button_checked
                                            : Icons.radio_button_unchecked,
                                        size: 16,
                                        color: isCurrent
                                            ? themeHelper.primaryColor
                                            : Colors.grey,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              state.actionDescription,
                                              style: TextStyle(
                                                fontWeight: isCurrent
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                color: isCurrent
                                                    ? themeHelper.primaryColor
                                                    : null,
                                              ),
                                            ),
                                            Text(
                                              _formatTimestamp(
                                                state.timestamp,
                                              ),
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ).reversed.toList(); // Show most recent first
                        },
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: 8),
              Obx(
                () => controller.isExporting.value
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: themeHelper.primaryColor,
                          strokeWidth: 2,
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: () => _showExportOptions(),
                        icon: const Icon(Icons.download, size: 18),
                        label: const Text('Export'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: themeHelper.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackConfirmationPopup() {
    if (!_isShowingBackConfirmation) return const SizedBox.shrink();

    return AnimatedOpacity(
      opacity: _isShowingBackConfirmation ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        color: Colors.black54,
        child: Stack(
          children: [
            // Background tap to dismiss
            Positioned.fill(
              child: GestureDetector(
                onTap: _hideBackConfirmationPopup,
                child: Container(color: Colors.transparent),
              ),
            ),
            // Positioned popup at top-left where back button is
            Positioned(
              top: 60, // Just below the toolbar with some spacing
              left: 10, // Align with back button position
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.elasticOut,
                child: Material(
                  color: Colors.transparent,
                  child: _buildConfirmationButtons(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmationButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Discard Button - always visible
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: themeHelper.primaryColor,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(25),
                onTap: _onDiscardPressed,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Discard',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Animated Done and Cancel buttons - only show after discard is pressed
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.elasticOut,
          width: _showDoneAndCancel ? null : 0,
          child: _showDoneAndCancel
              ? Row(
                  children: [
                    const SizedBox(width: 12),

                    // Done Button (Check icon)
                    Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        color: themeHelper.primaryColor,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(25),
                          onTap: () {
                            _hideBackConfirmationPopup();
                            controller.goBackToImageSelection();
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Cancel Button (Cross icon)
                    Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(25),
                          onTap: _hideBackConfirmationPopup,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${timestamp.day}/${timestamp.month} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }

  void _showExportOptions() {
    _showEnhancedExportOptions();
  }

  Widget _buildSidebarSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  Widget _buildSidebarButton(
    String title,
    IconData icon,
    VoidCallback onPressed,
    Color color,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(title, style: const TextStyle(fontSize: 12)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildSidebarInfo(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatioChip(String ratio) {
    final isSelected = controller.currentCanvasRatio.value == ratio;
    return GestureDetector(
      onTap: () => controller.updateAspectRatio(ratio),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? themeHelper.primaryColor
              : themeHelper.primaryColor.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? themeHelper.primaryColor : Colors.grey,
            width: 1,
          ),
        ),
        child: Text(
          ratio,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildNyotaStyleControls(
    int index,
    double stickerSize,
    double controlSize,
    double iconSize,
  ) {
    const offset = 20.0; // Distance from sticker edge

    return [
      Positioned(
        left: 40 - offset,
        top: 40 - offset,
        child: _buildNyotaControlButton(
          icon: Icons.flip,
          color: Color(0xFF2196F3),
          size: controlSize,
          iconSize: iconSize,
          onTap: () {
            print('🔄 Flip control tapped for sticker $index');
            controller.flipStickerHorizontalWorking(index);
            _provideFeedback();
          },
        ),
      ),
      Positioned(
        right: 40 - offset,
        top: 40 - offset,
        child: GestureDetector(
          onPanStart: (details) {
            // Store initial scale when gesture starts
            _initialScale = controller.stickers[index].scale;
            _totalScaleChange = 0.0; // Reset total scale change
          },
          onPanUpdate: (details) {
            if (_initialScale != null) {
              final delta = details.delta;

              // Accumulate scale changes
              final scaleIncrement =
                  (delta.dx + delta.dy) * 0.005; // Adjust sensitivity
              _totalScaleChange += scaleIncrement;

              // Calculate new scale from initial scale + total change
              final newScale = _initialScale! + _totalScaleChange;

              // Apply the new scale
              controller.resizeStickerWorking(index, newScale);
            }
          },
          onPanEnd: (details) {
            _initialScale = null; // Reset for next gesture
            _totalScaleChange = 0.0; // Reset total change
          },
          onTap: () {
            print('📏 Resize control tapped for sticker $index');
            _provideFeedback();
          },
          child: _buildNyotaControlButton(
            icon: Icons.open_in_full,
            color: themeHelper.primaryColor,
            size: controlSize,
            iconSize: iconSize,
            onTap: () {}, // Handled by onPanUpdate
          ),
        ),
      ),
      // Positioned(
      //   right: 40 - offset,
      //   top: 40 - offset,
      //   child: GestureDetector(
      //     onPanUpdate: (details) {
      //       final delta = details.delta;
      //       final distance = (delta.dx + delta.dy) / 2;
      //       final scaleFactor = 1.0 + (distance * 0.008); // Smooth scaling
      //       controller.resizeStickerWorking(index, scaleFactor);
      //     },
      //     onTap: () {
      //       print('📏 Resize control tapped for sticker $index');
      //       _provideFeedback();
      //     },
      //     child: _buildNyotaControlButton(
      //       icon: Icons.open_in_full,
      //       color: themeHelper.primaryColor,
      //       size: controlSize,
      //       iconSize: iconSize,
      //       onTap: () {}, // Handled by onPanUpdate
      //     ),
      //   ),
      // ),

      Positioned(
        left: 40 - offset,
        bottom: 40 - offset,
        child: _buildNyotaControlButton(
          icon: Icons.tune,
          color: Color(0xFFFF9800),
          size: controlSize,
          iconSize: iconSize,
          onTap: () {
            print('⚙️ Edit control tapped for sticker $index');
            controller.editStickerWorking(index);
            _provideFeedback();
          },
        ),
      ),

      Positioned(
        right: 40 - offset,
        bottom: 40 - offset,
        child: _buildNyotaControlButton(
          icon: Icons.close,
          color: Colors.red,
          size: controlSize,
          iconSize: iconSize,
          onTap: () {
            print('🗑️ Delete control tapped for sticker $index');
            _showDeleteConfirmation(index);
            _provideFeedback();
          },
        ),
      ),
    ];
  }

  Widget _buildNyotaControlButton({
    required IconData icon,
    required Color color,
    required double size,
    required double iconSize,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        print('🎯 Nyota-style control button tapped: $icon');
        onTap();
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 2.0, // Nyota-style white border
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: Offset(0, 0),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: iconSize),
      ),
    );
  }

  void _handleNyotaStickerTap(int index) {
    print('🎯 Nyota-style sticker tap: $index');

    final sticker = controller.stickers[index];

    if (!sticker.isSelected) {
      controller.selectStickerEnhanced(index);
      _provideFeedback();
    } else if (!sticker.showControls) {
      controller.showStickerControlsEnhanced(index);
      _provideFeedback();
    } else {
      controller.stickers[index] = controller.stickers[index].copyWith(
        showControls: false,
      );
      controller.stickers.refresh();
      _provideFeedback();
    }
  }

  void _handleNyotaStickerPanStart(int index, DragStartDetails details) {
    print('🎯 Nyota-style sticker pan start: $index');

    if (!controller.stickers[index].isSelected) {
      controller.selectStickerEnhanced(index);
    }

    final localPosition = details.localPosition;
    final isTouchingControl = controller.isTouchingStickerControl(
      localPosition,
      index,
    );

    if (!isTouchingControl) {
      print('🎯 Starting smooth sticker movement');
      _provideFeedback();
    }
  }

  void _handleNyotaStickerPanUpdate(int index, DragUpdateDetails details) {
    final sticker = controller.stickers[index];
    if (!sticker.showControls ||
        !controller.isTouchingStickerControl(details.localPosition, index)) {
      final adjustedDelta =
          details.delta * (controller.isMobile.value ? 1.0 : 0.8);
      controller.updateStickerPositionEnhanced(index, adjustedDelta);
    }
  }

  void _handleNyotaStickerPanEnd(int index, DragEndDetails details) {
    print('🎯 Nyota-style sticker pan end: $index');

    // if (controller.isMobile.value) {
    //   HapticFeedback.selectionClick();
    // }
  }

  void _showDeleteConfirmation(int index) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Color(0xFF1a1a1a),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_rounded, color: Colors.red, size: 24),
            SizedBox(width: 8),
            Text(
              'Delete Sticker?',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
        content: Text(
          'This action cannot be undone.',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteStickerWorking(index);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('Delete', style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  void _provideFeedback() {
    // if (controller.isMobile.value) {
    //   HapticFeedback.lightImpact();
    // }
  }

  List<Widget> _buildStickersLayer() {
    return controller.stickers.asMap().entries.map((entry) {
      final index = entry.key;
      final sticker = entry.value;

      return _buildStickerWithControls(sticker, index);
    }).toList();
  }

  Widget buildWebCompatibleStickerContent(StickerItem sticker) {
    // Apply the sticker's scale to the base size - mobile first approach
    final baseSize = controller.isMobile.value ? 32.0 : 40.0;
    final size = baseSize * sticker.scale; // This line fixes the issue

    // Ensure minimum readable size on mobile
    final minSize = controller.isMobile.value ? 16.0 : 20.0;
    final finalSize = size < minSize ? minSize : size;

    try {
      switch (sticker.type) {
        case 'unicode':
          return Container(
            width: finalSize,
            height: finalSize,
            alignment: Alignment.center,
            child: Text(
              sticker.content as String,
              style: TextStyle(
                fontSize: finalSize * 0.75, // Better mobile scaling
                fontFamily: kIsWeb
                    ? 'Apple Color Emoji, Segoe UI Emoji, NotoColorEmoji'
                    : 'NotoColorEmoji',
                height: 1.0, // Prevent text overflow
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          );

        case 'icon':
          return Container(
            width: finalSize,
            height: finalSize,
            alignment: Alignment.center,
            child: Icon(
              sticker.content as IconData,
              color: sticker.defaultColor ?? Colors.white,
              size: finalSize * 0.7, // Better mobile icon sizing
            ),
          );

        case 'text':
          return Container(
            constraints:
                BoxConstraints(maxWidth: finalSize, maxHeight: finalSize),
            padding: EdgeInsets.all(controller.isMobile.value ? 3 : 4),
            decoration: BoxDecoration(
              color: sticker.defaultColor?.withValues(alpha: 0.2) ??
                  Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              sticker.content as String,
              style: TextStyle(
                color: sticker.defaultColor ?? Colors.white,
                fontSize: finalSize * 0.22, // Better mobile text scaling
                fontWeight: FontWeight.bold,
                height: 1.0,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          );

        default:
          return Container(
            width: finalSize,
            height: finalSize,
            decoration: BoxDecoration(
              color: sticker.defaultColor ?? themeHelper.primaryColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: controller.isMobile.value ? 0.8 : 1.0,
              ),
            ),
            child: Center(
              child: Text(
                sticker.name.isNotEmpty ? sticker.name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: finalSize * 0.35, // Better mobile default sizing
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
      }
    } catch (e) {
      print('Error rendering sticker content: $e');

      return Container(
        width: finalSize,
        height: finalSize,
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(Icons.error, color: Colors.white, size: finalSize * 0.5),
      );
    }
  }

  Widget _buildStickerContent(StickerItem sticker) {
    // FIX: Use sticker's scale to calculate actual size
    final baseSize = controller.isMobile.value ? 24.0 : 28.0;
    final size = baseSize * sticker.scale; // Apply the scale here

    switch (sticker.type) {
      case 'unicode':
        return Text(
          sticker.content as String,
          style: TextStyle(
              fontSize: size * 0.8, // This will now scale properly
              fontFamily: 'NotoColorEmoji'),
        );

      case 'icon':
        return Icon(
          sticker.content as IconData,
          color: sticker.defaultColor ?? Colors.white,
          size: size * 0.8, // This will now scale properly
        );

      case 'text':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: sticker.defaultColor?.withValues(alpha: 0.2) ??
                Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            sticker.content as String,
            style: TextStyle(
              color: sticker.defaultColor ?? Colors.white,
              fontSize: size * 0.25, // This will now scale properly
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        );

      default:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: sticker.defaultColor ?? Colors.grey,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(
              sticker.name.isNotEmpty ? sticker.name[0].toUpperCase() : '?',
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.5, // This will now scale properly
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
    }
  }

  Widget _buildStickerWithControls(StickerItem sticker, int index) {
    final stickerSize = 60.0 * sticker.scale;
    final controlSize = controller.isMobile.value ? 28.0 : 32.0;
    final iconSize = controller.isMobile.value ? 14.0 : 16.0;

    return Positioned(
      left: sticker.position.dx,
      top: sticker.position.dy,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => _handleNyotaStickerTap(index),
        onPanStart: (details) => _handleNyotaStickerPanStart(index, details),
        onPanUpdate: (details) => _handleNyotaStickerPanUpdate(index, details),
        onPanEnd: (details) => _handleNyotaStickerPanEnd(index, details),
        child: SizedBox(
          width: stickerSize + 80, // Extra space for controls
          height: stickerSize + 80, // Extra space for controls
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 40, // Center the sticker
                top: 40, // Center the sticker
                child: Container(
                  width: stickerSize,
                  height: stickerSize,
                  decoration: BoxDecoration(
                    border: sticker.isSelected
                        ? Border.all(
                            color: themeHelper.primaryColor.withValues(
                              alpha: 0.8,
                            ),
                            width: 1.5, // Thin border like Nyota
                          )
                        : null,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: sticker.isSelected
                        ? [
                            BoxShadow(
                              color: themeHelper.primaryColor.withValues(
                                alpha: 0.2,
                              ),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Transform.rotate(
                    angle: sticker.rotation * math.pi / 180,
                    child: Opacity(
                      opacity: sticker.opacity,
                      child: Container(
                        padding: EdgeInsets.all(8),
                        child: Center(
                          child: buildWebCompatibleStickerContent(
                            sticker,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (sticker.isSelected && !sticker.showControls)
                Positioned(
                  left: 40,
                  top: 15,
                  right: 40,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: themeHelper.primaryColor.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      controller.isMobile.value
                          ? '👆 Tap for tools'
                          : '👆 Tap for editing',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: controller.isMobile.value ? 8 : 9,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              if (sticker.showControls)
                ..._buildNyotaStyleControls(
                  index,
                  stickerSize,
                  controlSize,
                  iconSize,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolContent() {
    switch (controller.activeToolTab.value) {
      case 'Gallery':
        return _buildGalleryTool();
      case 'Layout':
        return _buildLayoutTool();
      case 'Border':
        return _buildBorderTool();
      case 'Canvas':
        return _buildCanvasTool();
      case 'Background':
        return _buildBackgroundTool();
      case 'Filter':
        return _buildFilterTool();
      case 'Adjust':
        return _buildAdjustTool();
      case 'Effect':
        return _buildEffectTool();
      // case 'Text':
      //   return _buildTextTool();
      case 'Text':
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.activateTextTool();
        });
        return const SizedBox.shrink();
      case 'Stickers':
        return _buildStickerTool();
      case 'Doodle':
        return _buildDoodleTool();
      case 'Frame':
        return _buildFrameTool();
      case 'Rotate':
        return _buildRotateTool();
      default:
        return _buildLayoutTool();
    }
  }

  Widget _buildBackgroundTool() {
    return Container(
      padding: EdgeInsets.all(controller.isMobile.value ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Background',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                const Text(
                  'Background Type',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildBackgroundTypeButton(
                      'Color',
                      Icons.palette,
                      BackgroundType.color,
                    ),
                    _buildBackgroundTypeButton(
                      'Gradient',
                      Icons.gradient,
                      BackgroundType.gradient,
                    ),
                    _buildBackgroundTypeButton(
                      'Image',
                      Icons.image,
                      BackgroundType.image,
                    ),
                    _buildBackgroundTypeButton(
                      'Blur',
                      Icons.blur_on,
                      BackgroundType.blur,
                    ),
                    _buildBackgroundTypeButton(
                      'Pattern',
                      Icons.texture,
                      BackgroundType.pattern,
                    ),
                    _buildBackgroundTypeButton(
                      'Transparent',
                      Icons.layers_clear,
                      BackgroundType.transparent,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Obx(() {
                  switch (controller.backgroundType.value) {
                    case BackgroundType.color:
                      return _buildColorSelector();
                    case BackgroundType.gradient:
                      return _buildGradientSelector();
                    case BackgroundType.blur:
                      return _buildBlurSelector();
                    case BackgroundType.pattern:
                      return _buildPatternSelector();
                    default:
                      return const SizedBox.shrink();
                  }
                }),
                Obx(() {
                  final showControls = controller.backgroundType.value !=
                          BackgroundType.transparent &&
                      controller.backgroundType.value != BackgroundType.color;

                  return showControls
                      ? Column(
                          children: [
                            const SizedBox(height: 16),
                            _buildEnhancedBackgroundSlider(
                              'Background Scale',
                              Icons.zoom_in,
                              controller.backgroundScale.value,
                              0.0,
                              1.0,
                              (value) {
                                controller.updateBackgroundScale(value);
                                print('🎨 Background scale updated: $value');
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildEnhancedBackgroundSlider(
                              'Background Opacity',
                              Icons.opacity,
                              controller.backgroundOpacity.value,
                              0.0,
                              1.0,
                              (value) {
                                controller.updateBackgroundOpacity(value);
                                print('🎨 Background opacity updated: $value');
                              },
                            ),
                            if (kDebugMode) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Debug Info:',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Type: ${controller.backgroundType.value}',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 9,
                                      ),
                                    ),
                                    Text(
                                      'Scale: ${controller.backgroundScale.value.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 9,
                                      ),
                                    ),
                                    Text(
                                      'Opacity: ${controller.backgroundOpacity.value.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 9,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        )
                      : const SizedBox.shrink();
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustTool() {
    return Container(
      height: controller.isMobile.value ? 290 : 330,
      color: const Color(0xFF1a1a1a),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(
              left: controller.isMobile.value ? 8 : 16,
              right: 4,
              top: 12,
              bottom: 12,
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Adjust',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // Obx(() {
                    //   final selectedIndex = controller.selectedPhotoIndex.value;
                    //   final isGlobalMode = selectedIndex < 0;
                    //   return Text(
                    //     isGlobalMode
                    //         ? 'Global Mode'
                    //         : 'Photo ${selectedIndex + 1}',
                    //     style: TextStyle(
                    //       color: themeHelper.primaryColor,
                    //       fontSize: 10,
                    //       fontWeight: FontWeight.w500,
                    //     ),
                    //   );
                    // }),
                  ],
                ),
                const Spacer(),
                Container(
                  constraints: BoxConstraints(
                    maxWidth: controller.isMobile.value ? 50 : 60,
                  ),
                  child: TextButton(
                    onPressed: () {
                      final selectedIndex = controller.selectedPhotoIndex.value;
                      final isGlobalMode = selectedIndex < 0;

                      if (isGlobalMode) {
                        controller.autoIntensity.value = 0.0;
                        controller.updateGlobalBrightness(0.0);
                        controller.updateGlobalContrast(0.0);
                        controller.updateGlobalSaturation(0.0);
                        controller.updateGlobalWarmth(0.0);
                        controller.updateGlobalTint(0.0);
                        controller.updateGlobalFade(0.0);
                        controller.updateGlobalSharpness(0.0);
                        controller.updateGlobalVignette(0.0);
                        controller.showSuccessMessage(
                          'Global adjustments reset!',
                        );
                      } else {
                        controller.updateIndividualPhotoBrightness(
                          selectedIndex,
                          0.0,
                        );
                        controller.updateIndividualPhotoContrast(
                          selectedIndex,
                          0.0,
                        );
                        controller.updateIndividualPhotoSaturation(
                          selectedIndex,
                          0.0,
                        );
                        controller.updateIndividualPhotoWarmth(
                          selectedIndex,
                          0.0,
                        );
                        controller.updateIndividualPhotoTint(
                          selectedIndex,
                          0.0,
                        );
                        controller.updateIndividualPhotoFade(
                          selectedIndex,
                          0.0,
                        );
                        controller.updateIndividualPhotoSharpness(
                          selectedIndex,
                          0.0,
                        );
                        controller.updateIndividualPhotoVignette(
                          selectedIndex,
                          0.0,
                        );
                        controller.showSuccessMessage(
                          'Photo ${selectedIndex + 1} adjustments reset!',
                        );
                      }

                      controller.selectedAdjustmentType.value = '';
                      controller.forcePhotoRefresh();
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Reset',
                      style: TextStyle(
                        color: themeHelper.primaryColor,
                        fontSize: controller.isMobile.value ? 11 : 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Obx(() {
            final selectedAdjustment = controller.selectedAdjustmentType.value;
            double currentValue = _getCurrentAdjustmentValue(
              selectedAdjustment,
            );

            return Container(
              margin: EdgeInsets.only(
                left: controller.isMobile.value ? 8 : 16,
                right: 4,
              ),
              child: Column(
                children: [
                  // Row(
                  //   children: [
                  //     Container(
                  //       width: controller.isMobile.value ? 90 : 110,
                  //       child: Obx(() {
                  //         final selectedIndex =
                  //             controller.selectedPhotoIndex.value;
                  //         final isGlobalMode = selectedIndex < 0;
                  //         final selectedAdjustment =
                  //             controller.selectedAdjustmentType.value;

                  //         return Text(
                  //           selectedAdjustment.isEmpty
                  //               ? 'Select adjustment'
                  //               : '$selectedAdjustment ${isGlobalMode ? '(Global)' : '(Photo ${selectedIndex + 1})'}',
                  //           style: const TextStyle(
                  //             color: Colors.white,
                  //             fontSize: 12,
                  //             fontWeight: FontWeight.w500,
                  //           ),
                  //           overflow: TextOverflow.ellipsis,
                  //         );
                  //       }),
                  //     ),
                  //     const Spacer(),
                  //     Container(
                  //       width: controller.isMobile.value ? 35 : 40,
                  //       child: Obx(() {
                  //         final selectedAdjustment =
                  //             controller.selectedAdjustmentType.value;
                  //         final currentValue = _getCurrentAdjustmentValue(
                  //           selectedAdjustment,
                  //         );

                  //         return Text(
                  //           selectedAdjustment.isEmpty
                  //               ? ''
                  //               : '${(currentValue * 100).round()}',
                  //           style: TextStyle(
                  //             color: themeHelper.primaryColor,
                  //             fontSize: 11,
                  //             fontWeight: FontWeight.bold,
                  //           ),
                  //           textAlign: TextAlign.end,
                  //           overflow: TextOverflow.ellipsis,
                  //         );
                  //       }),
                  //     ),
                  //   ],
                  // ),

                  // const SizedBox(height: 4),

                  Container(
                    margin: EdgeInsets.only(
                      left: 2,
                      right: controller.isMobile.value ? 8 : 12,
                    ),
                    child: SliderTheme(
                      data: SliderTheme.of(Get.context!).copyWith(
                        activeTrackColor: themeHelper.primaryColor,
                        inactiveTrackColor: Colors.grey.withOpacity(0.3),
                        thumbColor: themeHelper.primaryColor,
                        overlayColor: themeHelper.primaryColor.withOpacity(0.2),
                        trackHeight: 2.0,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 6.0,
                        ),
                      ),
                      child: Slider(
                        value: selectedAdjustment.isEmpty
                            ? 0.0
                            : currentValue.clamp(-1.0, 1.0),
                        min: _getMinValue(selectedAdjustment),
                        max: _getMaxValue(selectedAdjustment),
                        onChanged: selectedAdjustment.isEmpty
                            ? null
                            : (value) {
                                _updateAdjustmentValue(
                                  selectedAdjustment,
                                  value,
                                );
                                controller.forcePhotoRefresh();
                              },
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          SizedBox(height: controller.isMobile.value ? 12 : 16),
          Container(
            height: controller.isMobile.value ? 100 : 110,
            margin: const EdgeInsets.only(left: 2, right: 2),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Row(
                children: [
                  _buildAdjustmentOption('Auto', Icons.auto_fix_high),
                  const SizedBox(width: 8),
                  _buildAdjustmentOption('Brightness', Icons.brightness_6),
                  const SizedBox(width: 8),
                  _buildAdjustmentOption('Contrast', Icons.contrast),
                  const SizedBox(width: 8),
                  _buildAdjustmentOption('Saturation', Icons.water_drop),
                  const SizedBox(width: 8),
                  _buildAdjustmentOption('Warmth', Icons.wb_sunny),
                  const SizedBox(width: 8),
                  _buildAdjustmentOption('Tint', Icons.color_lens),
                  const SizedBox(width: 8),
                  _buildAdjustmentOption('Fade', Icons.opacity),
                  const SizedBox(width: 8),
                  _buildAdjustmentOption('Sharpness', Icons.blur_off),
                  const SizedBox(width: 8),
                  _buildAdjustmentOption('Vignette', Icons.vignette),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          SizedBox(height: controller.isMobile.value ? 4 : 8),
        ],
      ),
    );
  }

  Widget _buildAdjustmentOption(String name, IconData icon) {
    return Obx(() {
      final isSelected = controller.selectedAdjustmentType.value == name;
      final currentValue = _getCurrentAdjustmentValue(name);
      final hasAdjustment = currentValue != 0.0;

      return GestureDetector(
        onTap: () {
          if (name == 'Auto') {
            if (isSelected) {
              controller.selectedAdjustmentType.value = '';
              controller.updateGlobalBrightness(0.0);
              controller.updateGlobalContrast(0.0);
              controller.updateGlobalSaturation(0.0);
              controller.forcePhotoRefresh();
              controller.showSuccessMessage('Auto adjustment reset!');
            } else {
              controller.selectedAdjustmentType.value = 'Auto';
              controller.showSuccessMessage(
                'Auto selected - use intensity slider!',
              );
            }
          } else {
            if (isSelected) {
              controller.selectedAdjustmentType.value = '';
              _updateAdjustmentValue(name, 0.0);
              controller.forcePhotoRefresh();
              controller.showSuccessMessage('$name reset!');
            } else {
              controller.selectedAdjustmentType.value = name;
            }
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: controller.isMobile.value ? 64 : 70, // Reduced from 68/75
              height: controller.isMobile.value ? 64 : 70, // Reduced from 68/75
              decoration: BoxDecoration(
                color: isSelected
                    ? themeHelper.primaryColor.withOpacity(0.2)
                    : const Color(0xFF2a2a2a),
                borderRadius: BorderRadius.circular(
                  12,
                ), // Slightly larger radius
                border: Border.all(
                  color: isSelected
                      ? themeHelper.primaryColor
                      : hasAdjustment
                          ? themeHelper.primaryColor.withOpacity(0.5)
                          : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    icon,
                    color: isSelected
                        ? themeHelper.primaryColor
                        : hasAdjustment
                            ? themeHelper.primaryColor.withOpacity(0.5)
                            : Colors.white.withOpacity(0.7),
                    size: controller.isMobile.value
                        ? 22
                        : 24, // Increased from 20
                  ),
                  if (hasAdjustment && !isSelected)
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Container(
                        width: 7, // Increased from 6
                        height: 7, // Increased from 6
                        decoration: BoxDecoration(
                          color: themeHelper.primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4), // Increased from 4
            SizedBox(
              width:
                  controller.isMobile.value ? 64 : 70, // Match container width
              child: Text(
                name,
                style: TextStyle(
                  color: isSelected
                      ? themeHelper.primaryColor
                      : hasAdjustment
                          ? themeHelper.primaryColor.withOpacity(0.8)
                          : Colors.white.withOpacity(0.7),
                  fontSize:
                      controller.isMobile.value ? 9 : 10, // Increased from 8
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (hasAdjustment)
              Padding(
                padding: const EdgeInsets.only(top: 1), // Increased from 1
                child: Text(
                  name == 'Auto'
                      ? '${(currentValue * 100).round()}%'
                      : '${(currentValue * 100).round()}',
                  style: TextStyle(
                    color: themeHelper.primaryColor,
                    fontSize:
                        controller.isMobile.value ? 7 : 8, // Increased from 6
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  double _getCurrentAdjustmentValue(String adjustmentType) {
    final selectedIndex = controller.selectedPhotoIndex.value;
    final isGlobalMode = selectedIndex < 0;

    switch (adjustmentType) {
      case 'Auto':
        return controller.autoIntensity.value;
      case 'Brightness':
        if (isGlobalMode) {
          return controller.globalBrightness.value;
        } else {
          return controller.photos[selectedIndex].brightness;
        }
      case 'Contrast':
        if (isGlobalMode) {
          return controller.globalContrast.value;
        } else {
          return controller.photos[selectedIndex].contrast;
        }
      case 'Saturation':
        if (isGlobalMode) {
          return controller.globalSaturation.value;
        } else {
          return controller.photos[selectedIndex].saturation;
        }
      case 'Warmth':
        if (isGlobalMode) {
          return controller.globalWarmth.value;
        } else {
          return controller.photos[selectedIndex].warmth;
        }
      case 'Tint':
        if (isGlobalMode) {
          return controller.globalTint.value;
        } else {
          return controller.photos[selectedIndex].tint;
        }
      case 'Fade':
        if (isGlobalMode) {
          return controller.globalFade.value;
        } else {
          return controller.photos[selectedIndex].fade;
        }
      case 'Sharpness':
        if (isGlobalMode) {
          return controller.globalSharpness.value;
        } else {
          return controller.photos[selectedIndex].sharpness;
        }
      case 'Vignette':
        if (isGlobalMode) {
          return controller.globalVignette.value;
        } else {
          return controller.photos[selectedIndex].vignette;
        }
      default:
        return 0.0;
    }
  }

  double _getMinValue(String adjustmentType) {
    switch (adjustmentType) {
      case 'Fade':
      case 'Vignette':
        return 0.0;
      default:
        return -1.0;
    }
  }

  double _getMaxValue(String adjustmentType) {
    return 1.0;
  }

  void _updateAdjustmentValue(String adjustmentType, double value) {
    final selectedIndex = controller.selectedPhotoIndex.value;
    final isGlobalMode = selectedIndex < 0;

    switch (adjustmentType) {
      case 'Auto':
        controller.autoIntensity.value = value;
        if (isGlobalMode) {
          controller.updateGlobalBrightness(0.3 * value);
          controller.updateGlobalContrast(0.4 * value);
          controller.updateGlobalSaturation(0.3 * value);
        } else {
          controller.updateIndividualPhotoBrightness(
            selectedIndex,
            0.3 * value,
          );
          controller.updateIndividualPhotoContrast(selectedIndex, 0.4 * value);
          controller.updateIndividualPhotoSaturation(
            selectedIndex,
            0.3 * value,
          );
        }
        break;

      case 'Brightness':
        if (isGlobalMode) {
          controller.updateGlobalBrightness(value);
        } else {
          controller.updateIndividualPhotoBrightness(selectedIndex, value);
        }
        break;
      case 'Contrast':
        if (isGlobalMode) {
          controller.updateGlobalContrast(value);
        } else {
          controller.updateIndividualPhotoContrast(selectedIndex, value);
        }
        break;
      case 'Saturation':
        if (isGlobalMode) {
          controller.updateGlobalSaturation(value);
        } else {
          controller.updateIndividualPhotoSaturation(selectedIndex, value);
        }
        break;
      case 'Warmth':
        if (isGlobalMode) {
          controller.updateGlobalWarmth(value);
        } else {
          controller.updateIndividualPhotoWarmth(selectedIndex, value);
        }
        break;
      case 'Tint':
        if (isGlobalMode) {
          controller.updateGlobalTint(value);
        } else {
          controller.updateIndividualPhotoTint(selectedIndex, value);
        }
        break;
      case 'Fade':
        if (isGlobalMode) {
          controller.updateGlobalFade(value);
        } else {
          controller.updateIndividualPhotoFade(selectedIndex, value);
        }
        break;
      case 'Sharpness':
        if (isGlobalMode) {
          controller.updateGlobalSharpness(value);
        } else {
          controller.updateIndividualPhotoSharpness(selectedIndex, value);
        }
        break;
      case 'Vignette':
        if (isGlobalMode) {
          controller.updateGlobalVignette(value);
        } else {
          controller.updateIndividualPhotoVignette(selectedIndex, value);
        }
        break;
    }
  }

  Widget _buildEffectTool() {
    return Container(
      padding: EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      themeHelper.primaryColor,
                      const ui.Color.fromARGB(255, 148, 30, 233),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Visual Effects',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Container(
          //   margin: const EdgeInsets.only(bottom: 8),
          //   padding: const EdgeInsets.all(8),
          //   decoration: BoxDecoration(
          //     color: Colors.grey.withOpacity(0.1),
          //     borderRadius: BorderRadius.circular(8),
          //     border: Border.all(
          //       color: themeHelper.primaryColor.withOpacity(0.3),
          //     ),
          //   ),
          //   child: Obx(() {
          //     final isGlobalMode = controller.selectedPhotoIndex.value < 0;
          //     return Row(
          //       children: [
          //         Icon(
          //           isGlobalMode ? Icons.public : Icons.photo,
          //           color: themeHelper.primaryColor,
          //           size: 16,
          //         ),
          //         const SizedBox(width: 8),
          //         Text(
          //           isGlobalMode
          //               ? 'GLOBAL EFFECTS (All Photos)'
          //               : 'INDIVIDUAL EFFECT (Photo ${controller.selectedPhotoIndex.value + 1})',
          //           style: TextStyle(
          //             color: themeHelper.primaryColor,
          //             fontSize: 11,
          //             fontWeight: FontWeight.bold,
          //           ),
          //         ),
          //         const Spacer(),
          //         if (!isGlobalMode)
          //           GestureDetector(
          //             onTap: () {
          //               controller.deselectAllPhotos();
          //             },
          //             child: Container(
          //               padding: const EdgeInsets.symmetric(
          //                 horizontal: 8,
          //                 vertical: 4,
          //               ),
          //               decoration: BoxDecoration(
          //                 color: themeHelper.primaryColor.withOpacity(0.2),
          //                 borderRadius: BorderRadius.circular(12),
          //               ),
          //               child: Text(
          //                 'SWITCH TO GLOBAL',
          //                 style: TextStyle(
          //                   color: themeHelper.primaryColor,
          //                   fontSize: 9,
          //                   fontWeight: FontWeight.bold,
          //                 ),
          //               ),
          //             ),
          //           ),
          //       ],
          //     );
          //   }),
          // ),
          // const SizedBox(height: 8),
          Container(height: 50, child: _buildEffectCategoriesRow()),
          const SizedBox(height: 8),
          _buildDynamicControlSection(),
          const SizedBox(height: 8),
          Expanded(child: _buildSubOptionsSection()),
        ],
      ),
    );
  }

  Widget _buildIndividualPhotoEffectOverlay(GridPhotoItem photo, int index) {
    return Obx(() {
      final controller = Get.find<NyotaGridController>();

      String? effectId;
      Map<String, dynamic> settings = {};

      if (controller.photoEffects.containsKey(index) &&
          controller.photoEffects[index] != 'None') {
        effectId = controller.photoEffects[index];
        settings = controller.photoEffectSettings[index] ?? {};
      } else if (controller.selectedPhotoIndex.value < 0 &&
          controller.globalEffect.value != 'None') {
        effectId = controller.globalEffect.value;
        settings = controller.globalEffectSettings;
      }

      if (effectId == null) return const SizedBox.shrink();

      return IgnorePointer(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(controller.cornerRadius.value),
          child: _buildSpecificEffectWidget(effectId, settings, index),
        ),
      );
    });
  }

  Widget _buildSpecificEffectWidget(
    String effectId,
    Map<String, dynamic> settings,
    int photoIndex,
  ) {
    final intensity = (settings['intensity'] ?? 0.5) as double;
    final selectedColor = settings['selectedColor'] as String?;
    final selectedLayout = settings['selectedLayout'] as String?;
    final dualValues = settings['dualValues'] as Map<String, double>?;

    switch (effectId) {
      case 'glitch_glitch':
        return _buildGlitchEffect(intensity);
      case 'glitch_noise':
        return _buildNoiseEffect(intensity);
      case 'glitch_tv':
        return _buildTVEffect(intensity);
      case 'glitch_rgb':
        return _buildRGBEffect(intensity);
      case 'glitch_convex':
        return _buildConvexEffect(intensity);
      case 'glitch_ghost':
        return _buildGhostEffect(intensity);
      case 'glitch_jpeg':
        return _buildJPEGEffect(intensity);

      case 'vibrate_strobe':
        return _buildStrobeEffect(intensity);
      case 'vibrate_flow':
        return _buildFlowEffect(intensity);
      case 'vibrate_multi':
        return _buildMultiEffect(intensity);

      case 'split_two':
        return _buildTwoSplitEffect(selectedLayout ?? 'horizontal', intensity);
      case 'split_four':
        return _buildFourSplitEffect();
      case 'split_nine':
        return _buildNineSplitEffect();

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildPhotoEffectOverlay(GridPhotoItem photo, int index) {
    return Obx(() {
      final effectData = controller.getActiveEffectForPhoto(index);
      if (effectData == null) return const SizedBox.shrink();

      final effectId = effectData['effect'] as String;
      final settings = effectData['settings'] as Map<String, dynamic>;
      final isIndividual = effectData['isIndividual'] as bool;

      final shouldShowEffect = isIndividual ||
          (!controller.photoEffects.containsKey(index) ||
              controller.photoEffects[index] == 'None');

      if (!shouldShowEffect) return const SizedBox.shrink();

      return Stack(
        children: [
          IgnorePointer(
            child: _buildEffectWidgetWithSettings(effectId, settings),
          ),
        ],
      );
    });
  }

  Widget _buildEffectWidgetWithSettings(
    String effectId,
    Map<String, dynamic> settings,
  ) {
    final intensity = (settings['intensity'] as double?) ?? 0.5;
    final selectedColor = settings['selectedColor'] as String?;
    final selectedLayout = settings['selectedLayout'] as String?;
    final dualValues = settings['dualValues'] as Map<String, double>?;

    final tempSubOption = EffectSubOption(
      id: effectId,
      name: '',
      type: 'slider',
      intensity: intensity,
      selectedColor: selectedColor,
      selectedLayout: selectedLayout,
      dualValues: dualValues,
    );

    return _buildSubOptionEffect(tempSubOption);
  }

  Widget _buildControlForSubOption(
    EffectSubOption subOption,
    EffectItem effect,
  ) {
    final controller = Get.find<NyotaGridController>();

    if (subOption.id == 'split_four' || subOption.id == 'split_nine') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            Text(
              subOption.id == 'split_four'
                  ? 'FOUR PANEL GRID'
                  : 'NINE PANEL GRID',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    switch (subOption.type) {
      case 'slider':
        return _buildSliderControl(subOption);

      case 'dual_slider':
        return _buildDualSliderControl(subOption);

      case 'layout':
        return _buildLayoutControl(subOption);

      case 'color':
        return _buildColorControl(subOption);

      case 'color_slider':
        return _buildColorSliderControl(subOption);

      case 'firework':
        return _buildFireworkControl(subOption);

      default:
        return _buildSliderControl(subOption); // Default to slider
    }
  }

  Widget _buildSliderControl(EffectSubOption subOption) {
    final controller = Get.find<NyotaGridController>();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Slider(
              value: subOption.intensity,
              min: 0.0,
              max: 1.0,
              activeColor: themeHelper.primaryColor,
              inactiveColor: Colors.grey.withOpacity(0.3),
              onChanged: (value) =>
                  controller.updateSubOptionIntensity(subOption.id, value),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${(subOption.intensity * 100).round()}%',
            style: TextStyle(color: Colors.grey[400], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildDualSliderControl(EffectSubOption subOption) {
    final controller = Get.find<NyotaGridController>();
    final dualValues = subOption.dualValues ?? {'value1': 0.5, 'value2': 0.5};

    List<String> labels = ['VALUE 1', 'VALUE 2'];
    if (subOption.id == 'analog_date') {
      labels = ['LIGHTNESS', 'VALUE'];
    } else if (subOption.id == 'style_depth' ||
        subOption.id == 'style_tilt_shift') {
      labels = ['RANGE', 'BLUR'];
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              Text(
                labels[0],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Slider(
                value: dualValues.values.elementAt(0),
                min: 0.0,
                max: 1.0,
                activeColor: themeHelper.primaryColor,
                inactiveColor: Colors.grey.withOpacity(0.3),
                onChanged: (value) => controller.updateDualSliderValue(
                  subOption.id,
                  dualValues.keys.elementAt(0),
                  value,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            children: [
              Text(
                labels[1],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Slider(
                value: dualValues.values.elementAt(1),
                min: 0.0,
                max: 1.0,
                activeColor: themeHelper.primaryColor,
                inactiveColor: Colors.grey.withOpacity(0.3),
                onChanged: (value) => controller.updateDualSliderValue(
                  subOption.id,
                  dualValues.keys.elementAt(1),
                  value,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLayoutControl(EffectSubOption subOption) {
    final controller = Get.find<NyotaGridController>();

    if (subOption.id == 'split_two') {
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: subOption.layouts!
                      .map(
                        (layout) => GestureDetector(
                          onTap: () => controller.updateSubOptionLayout(
                            subOption.id,
                            layout,
                          ),
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: subOption.selectedLayout == layout
                                  ? themeHelper.primaryColor
                                  : Colors.grey.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _getLayoutIcon(layout),
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              children: [
                const Text(
                  'INTENSITY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Slider(
                  value: subOption.intensity,
                  min: 0.0,
                  max: 1.0,
                  activeColor: themeHelper.primaryColor,
                  inactiveColor: Colors.grey.withOpacity(0.3),
                  onChanged: (value) => controller.updateSubOptionIntensity(
                    subOption.id,
                    value,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: subOption.layouts!
                .map(
                  (layout) => GestureDetector(
                    onTap: () => controller.updateSubOptionLayout(
                      subOption.id,
                      layout,
                    ),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: subOption.selectedLayout == layout
                            ? themeHelper.primaryColor
                            : Colors.grey.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getLayoutIcon(layout),
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 2),
          const Text(
            'INTENSITY',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          Slider(
            value: subOption.intensity,
            min: 0.0,
            max: 1.0,
            activeColor: themeHelper.primaryColor,
            inactiveColor: Colors.grey.withOpacity(0.3),
            onChanged: (value) =>
                controller.updateSubOptionIntensity(subOption.id, value),
          ),
        ],
      );
    }
  }

  Widget _buildColorControl(EffectSubOption subOption) {
    final controller = Get.find<NyotaGridController>();

    return Column(
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: subOption.colors!
              .map(
                (color) => GestureDetector(
                  onTap: () => controller.updateSubOptionColor(
                    subOption.id,
                    color,
                  ),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _getColorFromString(color),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: subOption.selectedColor == color
                            ? themeHelper.primaryColor
                            : Colors.grey.withOpacity(0.3),
                        width: subOption.selectedColor == color ? 3 : 1,
                      ),
                    ),
                    child: subOption.selectedColor == color
                        ? Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          )
                        : null,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildColorSliderControl(EffectSubOption subOption) {
    final controller = Get.find<NyotaGridController>();

    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: subOption.colors!
                    .map(
                      (color) => GestureDetector(
                        onTap: () => controller.updateSubOptionColor(
                          subOption.id,
                          color,
                        ),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: _getColorFromString(color),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: subOption.selectedColor == color
                                  ? themeHelper.primaryColor
                                  : Colors.grey.withOpacity(0.3),
                              width: subOption.selectedColor == color ? 2 : 1,
                            ),
                          ),
                          child: subOption.selectedColor == color
                              ? Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 12,
                                )
                              : null,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            children: [
              const Text(
                'INTENSITY',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Slider(
                value: subOption.intensity,
                min: 0.0,
                max: 1.0,
                activeColor: themeHelper.primaryColor,
                inactiveColor: Colors.grey.withOpacity(0.3),
                onChanged: (value) => controller.updateSubOptionIntensity(
                  subOption.id,
                  value,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFireworkControl(EffectSubOption subOption) {
    final controller = Get.find<NyotaGridController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: subOption.colors!
                .map(
                  (palette) => Container(
                    margin: const EdgeInsets.only(
                      right: 8,
                    ), // spacing between items
                    child: GestureDetector(
                      onTap: () => controller.updateSubOptionColor(
                        subOption.id,
                        palette,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: subOption.selectedColor == palette
                              ? themeHelper.primaryColor.withOpacity(
                                  0.3,
                                )
                              : Colors.grey.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(
                            color: subOption.selectedColor == palette
                                ? themeHelper.primaryColor
                                : Colors.grey.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ..._getFireworkPaletteColors(palette).map(
                              (color) => Container(
                                width: 16,
                                height: 16,
                                margin: const EdgeInsets.only(right: 4),
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _getFireworkPaletteName(palette),
                              style: TextStyle(
                                color: subOption.selectedColor == palette
                                    ? themeHelper.primaryColor
                                    : Colors.white,
                                fontSize: 11,
                                fontWeight: subOption.selectedColor == palette
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            if (subOption.selectedColor == palette)
                              Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Icon(
                                  Icons.check,
                                  color: themeHelper.primaryColor,
                                  size: 16,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'INTENSITY',
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        Slider(
          value: subOption.intensity,
          min: 0.0,
          max: 1.0,
          activeColor: themeHelper.primaryColor,
          inactiveColor: Colors.grey.withOpacity(0.3),
          onChanged: (value) =>
              controller.updateSubOptionIntensity(subOption.id, value),
        ),
      ],
    );
  }

  List<Color> _getFireworkPaletteColors(String palette) {
    switch (palette) {
      case 'red-green-blue':
        return [Colors.red, Colors.green, Colors.blue];
      case 'red-blue-white':
        return [Colors.red, Colors.blue, Colors.white];
      case 'green-yellow-blue':
        return [Colors.green, Colors.yellow, Colors.blue];
      case 'white-lightgrey-darkgrey':
        return [Colors.white, Colors.grey[300]!, Colors.grey[700]!];
      case 'red-darkpink-lightpink':
        return [Colors.red, Colors.pink[700]!, Colors.pink[100]!];
      default:
        return [Colors.red, Colors.green, Colors.blue];
    }
  }

  String _getFireworkPaletteName(String palette) {
    switch (palette) {
      case 'red-green-blue':
        return 'Classic RGB';
      case 'red-blue-white':
        return 'Patriotic';
      case 'green-yellow-blue':
        return 'Nature';
      case 'white-lightgrey-darkgrey':
        return 'Monochrome';
      case 'red-darkpink-lightpink':
        return 'Pink Burst';
      default:
        return 'Default';
    }
  }

  IconData _getLayoutIcon(String layout) {
    switch (layout) {
      case 'horizontal':
        return Icons.view_array;
      case 'vertical':
        return Icons.view_column;
      case 'left_right':
        return Icons.arrow_forward;
      case 'bottom_up':
        return Icons.arrow_upward;
      case 'four_way':
        return Icons.fullscreen;
      default:
        return Icons.view_quilt;
    }
  }

  IconData _getSubOptionIcon(String subOptionId) {
    final iconMap = {
      'glitch_glitch': Icons.blur_on,
      'glitch_noise': Icons.waves,
      'glitch_tv': Icons.tv,
      'glitch_rgb': Icons.color_lens,
      'glitch_convex': Icons.lens,
      'glitch_ghost': Icons.filter,
      'glitch_jpeg': Icons.image,
      'vibrate_strobe': Icons.flash_on,
      'vibrate_flow': Icons.blur_linear,
      'vibrate_multi': Icons.layers,
      'analog_date': Icons.calendar_today,
      'analog_shorts': Icons.videocam,
      'analog_split': Icons.call_split,
      'analog_super8': Icons.movie,
      'analog_flicker': Icons.lightbulb,
      'analog_classic': Icons.camera,
      'split_two': Icons.view_day,
      'split_four': Icons.grid_on,
      'split_nine': Icons.grid_3x3,
      'split_multi': Icons.view_carousel,
      'split_kaleido': Icons.star,
      'retro_noise': Icons.waves,
      'retro_bw': Icons.format_color_reset,
      'retro_light': Icons.brightness_5,
      'retro_rec': Icons.fiber_manual_record,
      'retro_vhs': Icons.videocam,
      'retro2_noise': Icons.waves,
      'retro2_line': Icons.remove,
      'retro2_grain': Icons.texture,
      'retro2_flash': Icons.flash_on,
      'retro2_light': Icons.brightness_5,
      'glass_shatter': Icons.shutter_speed,
      'glass_crack': Icons.broken_image,
      'glass_fracture': Icons.filter_b_and_w,
      'glass_shard': Icons.layers_clear,
      'glass_stripe': Icons.format_line_spacing,
      'glass_grid': Icons.grid_off,
      'glass_ripple': Icons.fire_hydrant,
      'glass_ring': Icons.lens_blur,
      'netting_twill': Icons.format_paint,
      'netting_wave': Icons.waves,
      'netting_dot': Icons.circle,
      'netting_arc': Icons.panorama_wide_angle,
      'netting_moire': Icons.opacity,
      'netting_bandhnu': Icons.brush,
      'weather_rain': Icons.umbrella,
      'weather_drip': Icons.water_drop,
      'weather_flashdrip': Icons.flash_on,
      'weather_snow': Icons.ac_unit,
      'weather_ripple': Icons.waves,
      'weather_lightning': Icons.bolt,
      'weather_sunlight': Icons.wb_sunny,
      'weather_dust': Icons.grain,
      'weather_cloud': Icons.cloud,
      'weather_fog': Icons.blur_on,
      'weather_wind': Icons.air,
      'weather_petal': Icons.local_florist,
      'stylize_glow': Icons.brightness_high,
      'stylize_dreamy': Icons.blur_on,
      'stylize_hdr': Icons.adjust,
      'stylize_comic': Icons.auto_awesome,
      'stylize_bw': Icons.monochrome_photos,
      'stylize_scan': Icons.scanner,
      'stylize_tv': Icons.tv,
      'stylize_sketch': Icons.edit,
      'stylize_soft': Icons.blur_circular,
      'stylize_halftone': Icons.grain,
      'celebrate_neon': Icons.lightbulb_outline,
      'celebrate_flash': Icons.flash_on,
      'celebrate_snow': Icons.ac_unit,
      'celebrate_star': Icons.star,
      'celebrate_firework': Icons.celebration,
      'celebrate_interstellar': Icons.space_bar,
      'celebrate_fire': Icons.local_fire_department,
      'celebrate_ribbon': Icons.celebration,
      'celebrate_bubble': Icons.bubble_chart,
      'celebrate_sparkle': Icons.auto_awesome,
      'celebrate_confetti': Icons.scatter_plot,
      'celebrate_glow': Icons.brightness_7,
      'celebrate_shine': Icons.flare,
      'style_mosaic': Icons.grid_on,
      'style_triangle': Icons.change_history,
      'style_dot': Icons.circle,
      'style_motion_h': Icons.arrow_forward,
      'style_motion_v': Icons.arrow_upward,
      'style_motion_x': Icons.open_with,
      'style_blur': Icons.blur_on,
      'style_glass': Icons.lens,
      'style_depth': Icons.layers,
      'style_tilt_shift': Icons.panorama_fish_eye,
      'style_print': Icons.print,
      'style_comic': Icons.bookmark,
      'style_sepia': Icons.filter_vintage,
      'style_duotone': Icons.palette,
      'style_warm': Icons.wb_incandescent,
      'style_cool': Icons.ac_unit,
      'style_vivid': Icons.color_lens,
      'style_matte': Icons.texture,
      'style_pastel': Icons.brush,
      'distort_flip': Icons.flip,
      'distort_mirror': Icons.flip_to_front,
      'distort_scan_v': Icons.scanner,
      'distort_scan_h': Icons.scanner,
      'distort_fisheye': Icons.panorama_fish_eye,
      'distort_swirl': Icons.rotate_right,
      'distort_wave': Icons.waves,
      'distort_bend': Icons.architecture,
      'distort_zoom': Icons.zoom_in,
      'distort_bulge': Icons.lens,
      'distort_twirl': Icons.refresh,
      'distort_stretch': Icons.unfold_more,
    };

    return iconMap[subOptionId] ?? Icons.filter;
  }

  Color _getColorFromString(String color) {
    final colorMap = {
      'blue': Colors.blue,
      'black': Colors.black,
      'green': Colors.green,
      'pink': Colors.pink,
      'brown': Colors.brown,
      'orange': Colors.orange,
      'yellow': Colors.yellow,
      'red': Colors.red,
      'white': Colors.white,
      'lightgrey': Colors.grey[300]!,
      'darkgrey': Colors.grey[700]!,
      'darkpink': Colors.pink[700]!,
      'lightpink': Colors.pink[100]!,
      'cyan': Colors.cyan,
      'purple': Colors.purple,
      'indigo': Colors.indigo,
      'teal': Colors.teal,
      'lime': Colors.lime,
      'amber': Colors.amber,
    };

    return colorMap[color] ?? Colors.blue;
  }

  Widget _buildWorkingEffectsOverlay() {
    final controller = Get.find<NyotaGridController>();

    return Obx(() {
      if (!controller.isInitialized.value) {
        return const SizedBox.shrink();
      }

      return const SizedBox.shrink();
    });
  }

  Widget _buildEffectCategoriesRow() {
    final controller = Get.find<NyotaGridController>();

    return Obx(() {
      return ListView.builder(
        controller: controller.effectsScrollController,
        scrollDirection: Axis.horizontal,
        itemCount: controller.effects.length,
        itemBuilder: (context, index) {
          final effect = controller.effects[index];
          final isSelected = controller.currentEffectIndex.value == index;

          return GestureDetector(
            onTap: () async {
              print("📂 Manually selected effect category: ${effect.name}");

              if (controller.isAnimating.value) return;

              controller.currentEffectIndex.value = index;
              controller.isAnimating.value = true;

              final centerPosition = controller.getEffectCenterPosition(index);
              final effectAnimation =
                  controller.effectsScrollController.animateTo(
                centerPosition,
                duration: Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );

              controller.scrollToEffectGroup(index);

              await effectAnimation;

              controller.autoSelectEffect(index);
              controller.isAnimating.value = false;

              print(
                "✅ Manually selected effect ${effect.name} - smooth transition complete",
              );
            },
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200), // Smooth visual transition
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? themeHelper.primaryColor
                    : Colors.grey.withOpacity(0.2),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: isSelected
                      ? themeHelper.primaryColor
                      : Colors.grey.withOpacity(0.3),
                  width: isSelected
                      ? 2
                      : 1, // Slightly thicker border when selected
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: themeHelper.primaryColor.withOpacity(0.3),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: AnimatedDefaultTextStyle(
                  duration: Duration(milliseconds: 200),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[300],
                    fontSize:
                        isSelected ? 13 : 12, // Slightly larger when selected
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  child: Text(effect.name),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildOriginalOption() {
    final controller = Get.find<NyotaGridController>();

    return Obx(() {
      if (!controller.isInitialized.value) {
        return Container(
          width: 80,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.hourglass_empty,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'LOADING',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      }

      final isGlobalMode = controller.selectedPhotoIndex.value < 0;
      bool hasActiveEffect = false;

      if (isGlobalMode) {
        hasActiveEffect = controller.globalEffect.value != 'None';
      } else {
        hasActiveEffect = controller.photoEffects.containsKey(
              controller.selectedPhotoIndex.value,
            ) &&
            controller.photoEffects[controller.selectedPhotoIndex.value] !=
                'None';
      }

      return GestureDetector(
        onTap: () {
          if (isGlobalMode) {
            print("Clearing global effects");
            controller.globalEffect.value = 'None';
            controller.globalEffectSettings.clear();
          } else {
            print("Clearing individual photo effect");
            controller.photoEffects.remove(controller.selectedPhotoIndex.value);
            controller.photoEffectSettings.remove(
              controller.selectedPhotoIndex.value,
            );
          }

          controller.deselectAllSubOptions();
          controller.photos.refresh();

          final target = isGlobalMode
              ? 'global effects'
              : 'photo ${controller.selectedPhotoIndex.value + 1} effect';
          controller.showSuccessMessage('Cleared $target');
        },
        child: Container(
          width: 80,
          height: 100,
          decoration: BoxDecoration(
            color: !hasActiveEffect
                ? themeHelper.primaryColor.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: !hasActiveEffect
                  ? themeHelper.primaryColor
                  : Colors.grey.withOpacity(0.3),
              width: !hasActiveEffect ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: !hasActiveEffect
                      ? themeHelper.primaryColor
                      : Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.block, color: Colors.white, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                'ORIGINAL',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: !hasActiveEffect
                      ? themeHelper.primaryColor
                      : Colors.white,
                  fontSize: 10,
                  fontWeight:
                      !hasActiveEffect ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildDynamicControlSection() {
    final controller = Get.find<NyotaGridController>();

    return Obx(() {
      if (controller.currentEffectIndex.value >= controller.effects.length) {
        return const SizedBox.shrink();
      }

      final currentEffect =
          controller.effects[controller.currentEffectIndex.value];
      final activeSubOption = FirstWhereExt(
            currentEffect.subOptions,
          ).firstWhereOrNull((s) => s.isActive) ??
          EffectSubOption(
            id: 'default',
            name: 'Default',
            type: 'slider',
            intensity: currentEffect.intensity,
          );

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: _buildControlForSubOption(activeSubOption, currentEffect),
      );
    });
  }

  Widget _buildSubOptionsSection() {
    final controller = Get.find<NyotaGridController>();

    return Obx(() {
      return Container(
        height: 120,
        child: Row(
          children: [
            _buildOriginalOption(),
            const SizedBox(width: 8),
            Expanded(
              child: ListView.builder(
                controller: controller.subOptionsScrollController,
                scrollDirection: Axis.horizontal,
                itemCount: controller.effects.length,
                itemBuilder: (context, effectIndex) {
                  final effect = controller.effects[effectIndex];

                  return Row(
                    children: [
                      if (effectIndex > 0)
                        Container(
                          width: NyotaGridController.GAP_WIDTH,
                          child: Center(
                            child: Container(
                              width: 2,
                              height: 80,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.grey.withOpacity(0.3),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ...effect.subOptions.map((subOption) {
                        return Container(
                          margin: EdgeInsets.only(right: 4),
                          child: _buildSubOptionCard(subOption, effect),
                        );
                      }).toList(),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSubOptionCard(EffectSubOption subOption, EffectItem effect) {
    final controller = Get.find<NyotaGridController>();

    return Obx(() {
      final currentEffect = controller.effects.firstWhere(
        (e) => e.id == effect.id,
      );
      final currentSubOption = currentEffect.subOptions.firstWhere(
        (s) => s.id == subOption.id,
      );
      final isActive = currentSubOption.isActive;
      final effectIndex = controller.effects.indexWhere(
        (e) => e.id == effect.id,
      );
      final isCurrentEffect =
          controller.currentEffectIndex.value == effectIndex;

      return GestureDetector(
        onTap: () {
          print("🎯 Tapped suboption: ${subOption.name} from ${effect.name}");

          controller.selectSubOption(subOption.id);

          if (!isCurrentEffect) {
            controller.scrollToEffectGroup(effectIndex);
            controller.currentEffectIndex.value = effectIndex;
            controller.smoothScrollEffectToCenter(effectIndex);
          }

          print(
            "🚀 Suboption ${subOption.id} activated with smooth transition!",
          );
        },
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200), // Smooth visual feedback
          margin: const EdgeInsets.only(right: 4),
          width: 80,
          height: 100,
          decoration: BoxDecoration(
            color: isActive
                ? themeHelper.primaryColor.withOpacity(0.2)
                : (isCurrentEffect
                    ? Colors.grey.withOpacity(
                        0.15,
                      ) // Slightly highlighted if in current effect group
                    : Colors.grey.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive
                  ? themeHelper.primaryColor
                  : (isCurrentEffect
                      ? Colors.grey.withOpacity(0.4)
                      : Colors.grey.withOpacity(0.3)),
              width: isActive ? 2 : 1,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: themeHelper.primaryColor.withOpacity(0.3),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ]
                : [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: Duration(milliseconds: 200),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isActive
                      ? themeHelper.primaryColor
                      : Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getSubOptionIcon(subOption.id),
                  color: Colors.white,
                  size: isActive ? 22 : 20, // Slightly larger when active
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AnimatedDefaultTextStyle(
                  duration: Duration(milliseconds: 200),
                  style: TextStyle(
                    color: isActive ? themeHelper.primaryColor : Colors.white,
                    fontSize: isActive ? 10 : 9, // Slightly larger when active
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                  child: Text(
                    subOption.name.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSubOptionEffect(EffectSubOption subOption) {
    switch (subOption.id) {
      case 'glitch_glitch':
        return _buildGlitchEffect(subOption.intensity);
      case 'glitch_noise':
        return _buildNoiseEffect(subOption.intensity);
      case 'glitch_tv':
        return _buildTVEffect(subOption.intensity);
      case 'glitch_rgb':
        return _buildRGBEffect(subOption.intensity);
      case 'glitch_convex':
        return _buildConvexEffect(subOption.intensity);
      case 'glitch_ghost':
        return _buildGhostEffect(subOption.intensity);
      case 'glitch_jpeg':
        return _buildJPEGEffect(subOption.intensity);

      case 'vibrate_strobe':
        return _buildStrobeEffect(subOption.intensity);
      case 'vibrate_flow':
        return _buildFlowEffect(subOption.intensity);
      case 'vibrate_multi':
        return _buildMultiEffect(subOption.intensity);

      case 'analog_date':
        return _buildDateEffect(
          subOption.intensity,
          subOption.dualValues!['lightness']!,
          subOption.dualValues!['value']!,
        );
      case 'analog_shorts':
        return _buildShortsEffect(subOption.intensity);
      case 'analog_split':
        return _buildAnalogSplitEffect(subOption.intensity);
      case 'analog_super8':
        return _buildSuper8Effect(subOption.intensity);
      case 'analog_flicker':
        return _buildFlickerEffect(subOption.intensity);
      case 'analog_classic':
        return _buildClassicEffect(subOption.intensity);

      case 'split_two':
        return _buildTwoSplitEffect(
          subOption.selectedLayout!,
          subOption.intensity,
        );
      case 'split_four':
        return _buildFourSplitEffect();
      case 'split_nine':
        return _buildNineSplitEffect();
      case 'split_multi':
        return _buildMultiSplitEffect(subOption.intensity);
      case 'split_kaleido':
        return _buildKaleidoEffect(subOption.intensity);

      case 'retro_noise':
        return _buildRetroNoiseEffect(subOption.intensity);
      case 'retro_bw':
        return _buildBWEffect(subOption.intensity);
      case 'retro_light':
        return _buildLightEffect(subOption.intensity);
      case 'retro_rec':
        return _buildRecEffect(subOption.intensity);
      case 'retro_vhs':
        return _buildVHSEffect(subOption.intensity);

      case 'retro2_noise':
        return _buildRetro2NoiseEffect(subOption.intensity);
      case 'retro2_line':
        return _buildLineEffect(subOption.intensity);
      case 'retro2_grain':
        return _buildGrainEffect(subOption.intensity);
      case 'retro2_flash':
        return _buildFlashEffect(subOption.intensity);
      case 'retro2_light':
        return _buildRetro2LightEffect(subOption.intensity);

      case 'glass_shatter':
        return _buildShatterEffect(subOption.intensity);
      case 'glass_crack':
        return _buildCrackEffect(subOption.intensity);
      case 'glass_fracture':
        return _buildFractureEffect(subOption.intensity);
      case 'glass_shard':
        return _buildShardEffect(subOption.intensity);
      case 'glass_stripe':
        return _buildStripeEffect(
          subOption.selectedLayout!,
          subOption.intensity,
        );
      case 'glass_grid':
        return _buildGridEffect(subOption.selectedLayout!, subOption.intensity);
      case 'glass_ripple':
        return _buildRippleEffect(
          subOption.selectedLayout!,
          subOption.intensity,
        );
      case 'glass_ring':
        return _buildRingEffect(subOption.selectedLayout!, subOption.intensity);

      case 'netting_twill':
        return _buildTwillEffect(subOption.selectedColor!, subOption.intensity);
      case 'netting_wave':
        return _buildWaveEffect(subOption.selectedColor!, subOption.intensity);
      case 'netting_dot':
        return _buildDotEffect(subOption.selectedColor!, subOption.intensity);
      case 'netting_arc':
        return _buildArcEffect(subOption.selectedColor!, subOption.intensity);
      case 'netting_moire':
        return _buildMoireEffect(subOption.selectedColor!, subOption.intensity);
      case 'netting_bandhnu':
        return _buildBandhnuEffect(
          subOption.selectedColor!,
          subOption.intensity,
        );

      case 'weather_rain':
        return _buildRainEffect(subOption.intensity);
      case 'weather_drip':
        return _buildDripEffect(subOption.intensity);
      case 'weather_flashdrip':
        return _buildFlashDripEffect(subOption.intensity);
      case 'weather_snow':
        return _buildSnowEffect(subOption.intensity);
      case 'weather_ripple':
        return _buildWeatherRippleEffect(subOption.intensity);
      case 'weather_lightning':
        return _buildLightningEffect(subOption.intensity);
      case 'weather_sunlight':
        return _buildSunlightEffect(subOption.intensity);

      case 'weather_dust':
        return _buildDustEffect(subOption.intensity);
      case 'weather_cloud':
        return _buildCloudEffect(subOption.intensity);
      case 'weather_fog':
        return _buildFogEffect(subOption.intensity);
      case 'weather_wind':
        return _buildWindEffect(subOption.intensity);
      case 'weather_petal':
        return _buildPetalEffect(subOption.intensity);

      case 'stylize_glow':
        return _buildGlowEffect(subOption.intensity);
      case 'stylize_dreamy':
        return _buildDreamyEffect(subOption.intensity);
      case 'stylize_hdr':
        return _buildHDREffect(subOption.intensity);

      case 'stylize_comic':
        return _buildComicEffect(subOption.intensity);
      case 'stylize_bw':
        return _buildStylizeBWEffect(subOption.intensity);
      case 'stylize_scan':
        return _buildScanEffect(subOption.intensity);
      case 'stylize_tv':
        return _buildStylizeTVEffect(subOption.intensity);
      case 'stylize_sketch':
        return _buildSketchEffect(subOption.intensity);
      case 'stylize_soft':
        return _buildSoftEffect(subOption.intensity);
      case 'stylize_halftone':
        return _buildHalftoneEffect(subOption.intensity);

      case 'celebrate_neon':
        return _buildNeonEffect(subOption.intensity);
      case 'celebrate_flash':
        return _buildCelebrateFlashEffect(subOption.intensity);
      case 'celebrate_snow':
        return _buildCelebrateSnowEffect(subOption.intensity);
      case 'celebrate_star':
        return _buildStarEffect(subOption.intensity);
      case 'celebrate_firework':
        return _buildFireworkEffect(
          subOption.intensity,
          subOption.selectedColor,
        );
      case 'celebrate_interstellar':
        return _buildInterstellarEffect(subOption.intensity);
      case 'celebrate_fire':
        return _buildFireEffect(subOption.intensity);
      case 'celebrate_ribbon':
        return _buildRibbonEffect(subOption.intensity);
      case 'celebrate_bubble':
        return _buildBubbleEffect(subOption.intensity);

      case 'celebrate_sparkle':
        return _buildSparkleEffect(subOption.intensity);
      case 'celebrate_confetti':
        return _buildConfettiEffect(subOption.intensity);
      case 'celebrate_glow':
        return _buildCelebrateGlowEffect(subOption.intensity);
      case 'celebrate_shine':
        return _buildShineEffect(subOption.intensity);

      case 'style_mosaic':
        return _buildMosaicEffect(subOption.intensity);
      case 'style_triangle':
        return _buildTriangleEffect(subOption.intensity);
      case 'style_dot':
        return _buildStyleDotEffect(subOption.intensity);
      case 'style_motion_h':
        return _buildMotionHEffect(subOption.intensity);
      case 'style_motion_v':
        return _buildMotionVEffect(subOption.intensity);
      case 'style_motion_x':
        return _buildMotionXEffect(subOption.intensity);
      case 'style_blur':
        return _buildBlurEffect(subOption.intensity);
      case 'style_glass':
        return _buildStyleGlassEffect(subOption.intensity);
      case 'style_depth':
        return _buildDepthEffect(
          subOption.dualValues!['range']!,
          subOption.dualValues!['blur']!,
        );
      case 'style_tilt_shift':
        return _buildTiltShiftEffect(
          subOption.dualValues!['range']!,
          subOption.dualValues!['blur']!,
        );
      case 'style_print':
        return _buildPrintEffect(subOption.intensity);
      case 'style_comic':
        return _buildStyleComicEffect(subOption.intensity);

      case 'style_sepia':
        return _buildSepiaEffect(subOption.intensity);
      case 'style_duotone':
        return _buildDuotoneEffect(subOption.intensity);
      case 'style_warm':
        return _buildWarmEffect(subOption.intensity);
      case 'style_cool':
        return _buildCoolEffect(subOption.intensity);
      case 'style_vivid':
        return _buildVividEffect(subOption.intensity);
      case 'style_matte':
        return _buildMatteEffect(subOption.intensity);
      case 'style_pastel':
        return _buildPastelEffect(subOption.intensity);

      case 'distort_flip':
        return _buildFlipEffect(subOption.selectedLayout!);
      case 'distort_mirror':
        return _buildMirrorEffect(subOption.selectedLayout!);
      case 'distort_scan_v':
        return _buildScanVEffect(subOption.intensity);
      case 'distort_scan_h':
        return _buildScanHEffect(subOption.intensity);
      case 'distort_fisheye':
        return _buildFisheyeEffect(subOption.intensity);
      case 'distort_swirl':
        return _buildSwirlEffect(subOption.intensity);
      case 'distort_wave':
        return _buildWaveDistortEffect(subOption.intensity);

      case 'distort_bend':
        return _buildBendEffect(subOption.intensity);
      case 'distort_zoom':
        return _buildZoomEffect(subOption.intensity);
      case 'distort_bulge':
        return _buildBulgeEffect(subOption.intensity);
      case 'distort_twirl':
        return _buildTwirlEffect(subOption.intensity);
      case 'distort_stretch':
        return _buildStretchEffect(subOption.intensity);

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCloudEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 0.5;

        return Stack(
          children: List.generate(5, (index) {
            final random = math.Random(index);
            final x = (random.nextDouble() *
                            controller.dynamicCanvasWidth.value *
                            1.5 +
                        time * 20) %
                    (controller.dynamicCanvasWidth.value + 100) -
                100;
            final y = random.nextDouble() *
                controller.dynamicCanvasHeight.value *
                0.6;
            final size = 80 + random.nextDouble() * 120;

            return Positioned(
              left: x,
              top: y,
              child: Container(
                width: size,
                height: size * 0.6,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(intensity * 0.4),
                  borderRadius: BorderRadius.circular(size / 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(intensity * 0.2),
                      blurRadius: 20,
                      spreadRadius: 10,
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildFogEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 2;

        return Stack(
          children: List.generate(8, (index) {
            final random = math.Random(index);
            final offset = math.sin(time + index * 0.3) * 30;

            return Positioned(
              left: random.nextDouble() * controller.dynamicCanvasWidth.value +
                  offset,
              top: random.nextDouble() * controller.dynamicCanvasHeight.value,
              child: Container(
                width: 100 + random.nextDouble() * 200,
                height: 60 + random.nextDouble() * 100,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      Colors.grey.withOpacity(intensity * 0.3),
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildWindEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 8;

        return Stack(
          children: List.generate((intensity * 20).round(), (index) {
            final random = math.Random(index);
            final speed = 1 + random.nextDouble() * 3;
            final x =
                (random.nextDouble() * controller.dynamicCanvasWidth.value * 2 +
                            time * speed * 50) %
                        (controller.dynamicCanvasWidth.value + 50) -
                    50;
            final y =
                random.nextDouble() * controller.dynamicCanvasHeight.value;
            final length = 20 + random.nextDouble() * 40;

            return Positioned(
              left: x,
              top: y,
              child: Transform.rotate(
                angle: -0.2 + random.nextDouble() * 0.4,
                child: Container(
                  width: length,
                  height: 1 + random.nextDouble(),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.white.withOpacity(intensity * 0.6),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildPetalEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 3;

        return Stack(
          children: List.generate((intensity * 30).round(), (index) {
            final random = math.Random(index);
            final speed = 0.3 + random.nextDouble() * 0.7;
            final drift = math.sin(time + index * 0.1) * 15;
            final rotation = time + index * 0.5;
            final y = (random.nextDouble() *
                            controller.dynamicCanvasHeight.value *
                            2 +
                        time * speed * 40) %
                    (controller.dynamicCanvasHeight.value + 20) -
                20;

            return Positioned(
              left: random.nextDouble() * controller.dynamicCanvasWidth.value +
                  drift,
              top: y,
              child: Transform.rotate(
                angle: rotation,
                child: Container(
                  width: 8 + random.nextDouble() * 12,
                  height: 4 + random.nextDouble() * 6,
                  decoration: BoxDecoration(
                    color: [
                      Colors.pink[200]!,
                      Colors.pink[100]!,
                      Colors.white,
                      Colors.pink[50]!,
                    ][random.nextInt(4)]
                        .withOpacity(intensity * 0.8),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.pink.withOpacity(intensity * 0.3),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildStylizeBWEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final flicker =
            (math.sin(controller.animationController.value * 15) * 0.2 + 0.8) *
                intensity;

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withOpacity(intensity * 0.3),
                Colors.white.withOpacity(flicker * 0.2),
                Colors.black.withOpacity(intensity * 0.3),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildScanEffect(double intensity) {
    return Stack(
      children: List.generate(
        (controller.dynamicCanvasHeight.value / 6).round(),
        (index) {
          return Positioned(
            left: 0,
            top: index * 6.0,
            child: Container(
              width: controller.dynamicCanvasWidth.value,
              height: 2,
              color: Colors.black.withOpacity(intensity * 0.4),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStylizeTVEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 10;
        final shake = math.sin(time * 50) * intensity * 2;

        return Transform.translate(
          offset: Offset(shake, shake * 0.5),
          child: Stack(
            children: [
              Positioned(
                left: -intensity * 2,
                child: Container(
                  width: controller.dynamicCanvasWidth.value,
                  height: controller.dynamicCanvasHeight.value,
                  color: Colors.red.withOpacity(intensity * 0.2),
                ),
              ),
              Positioned(
                left: intensity * 2,
                child: Container(
                  width: controller.dynamicCanvasWidth.value,
                  height: controller.dynamicCanvasHeight.value,
                  color: Colors.blue.withOpacity(intensity * 0.2),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSketchEffect(double intensity) {
    return Stack(
      children: [
        ...List.generate((intensity * 100).round(), (index) {
          final random = math.Random(index);
          return Positioned(
            left: random.nextDouble() * controller.dynamicCanvasWidth.value,
            top: random.nextDouble() * controller.dynamicCanvasHeight.value,
            child: Transform.rotate(
              angle: random.nextDouble() * math.pi,
              child: Container(
                width: 10 + random.nextDouble() * 30,
                height: 1,
                color: Colors.black.withOpacity(intensity * 0.3),
              ),
            ),
          );
        }),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.grey[100]!.withOpacity(intensity * 0.3),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSoftEffect(double intensity) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            Colors.white.withOpacity(intensity * 0.3),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildConfettiEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 5;

        return Stack(
          children: List.generate((intensity * 60).round(), (index) {
            final random = math.Random(index);
            final speed = 0.5 + random.nextDouble();
            final rotation = time * (1 + random.nextDouble() * 2);
            final y = (random.nextDouble() *
                            controller.dynamicCanvasHeight.value *
                            2 +
                        time * speed * 80) %
                    (controller.dynamicCanvasHeight.value + 30) -
                30;

            return Positioned(
              left: random.nextDouble() * controller.dynamicCanvasWidth.value,
              top: y,
              child: Transform.rotate(
                angle: rotation,
                child: Container(
                  width: 4 + random.nextDouble() * 8,
                  height: 2 + random.nextDouble() * 4,
                  decoration: BoxDecoration(
                    color: [
                      Colors.red,
                      Colors.blue,
                      Colors.yellow,
                      Colors.green,
                      Colors.purple,
                      Colors.orange,
                    ][random.nextInt(6)]
                        .withOpacity(intensity * 0.8),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildCelebrateGlowEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final pulse =
            (math.sin(controller.animationController.value * 6) * 0.3 + 0.7) *
                intensity;

        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                const ui.Color.fromARGB(
                  255,
                  235,
                  180,
                  50,
                ).withOpacity(pulse * 0.4),
                Colors.orange.withOpacity(pulse * 0.2),
                Colors.transparent,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildShineEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 4;
        final angle = time * math.pi * 2;

        return Stack(
          children: List.generate(8, (index) {
            final rayAngle = angle + (index * math.pi / 4);
            final length = 100 + intensity * 200;

            return Positioned(
              left: controller.dynamicCanvasWidth.value / 2,
              top: controller.dynamicCanvasHeight.value / 2,
              child: Transform.rotate(
                angle: rayAngle,
                child: Container(
                  width: 2,
                  height: length,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(intensity * 0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildSepiaEffect(double intensity) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.brown.withOpacity(intensity * 0.4),
            Colors.amber.withOpacity(intensity * 0.3),
          ],
        ),
      ),
    );
  }

  Widget _buildDuotoneEffect(double intensity) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.withOpacity(intensity * 0.4),
            Colors.orange.withOpacity(intensity * 0.4),
          ],
        ),
      ),
    );
  }

  Widget _buildWarmEffect(double intensity) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.orange.withOpacity(intensity * 0.3),
            Colors.red.withOpacity(intensity * 0.2),
          ],
        ),
      ),
    );
  }

  Widget _buildCoolEffect(double intensity) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.withOpacity(intensity * 0.3),
            Colors.cyan.withOpacity(intensity * 0.2),
          ],
        ),
      ),
    );
  }

  Widget _buildVividEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final pulse =
            (math.sin(controller.animationController.value * 8) * 0.2 + 0.8) *
                intensity;

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.pink.withOpacity(pulse * 0.2),
                Colors.purple.withOpacity(pulse * 0.2),
                Colors.blue.withOpacity(pulse * 0.2),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMatteEffect(double intensity) {
    return Container(color: Colors.grey.withOpacity(intensity * 0.3));
  }

  Widget _buildPastelEffect(double intensity) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.pink[100]!.withOpacity(intensity * 0.3),
            Colors.purple[100]!.withOpacity(intensity * 0.3),
            Colors.blue[100]!.withOpacity(intensity * 0.3),
          ],
        ),
      ),
    );
  }

  Widget _buildBendEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 3;
        final bend = math.sin(time) * intensity * 20;

        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(bend * 0.1)
            ..rotateY(bend * 0.05),
          alignment: Alignment.center,
          child: Container(color: Colors.blue.withOpacity(intensity * 0.1)),
        );
      },
    );
  }

  Widget _buildZoomEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 6;
        final zoom = 1.0 + math.sin(time) * intensity * 0.1;

        return Transform.scale(
          scale: zoom,
          child: Container(color: Colors.white.withOpacity(intensity * 0.1)),
        );
      },
    );
  }

  Widget _buildBulgeEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final pulse =
            (math.sin(controller.animationController.value * 4) * 0.5 + 0.5) *
                intensity;

        return Center(
          child: Container(
            width: controller.dynamicCanvasWidth.value * (0.3 + pulse * 0.4),
            height: controller.dynamicCanvasHeight.value * (0.3 + pulse * 0.4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withOpacity(intensity * 0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTwirlEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 2;

        return Transform.rotate(
          angle: time * intensity * 2,
          child: Container(
            decoration: BoxDecoration(
              gradient: SweepGradient(
                colors: [
                  Colors.purple.withOpacity(intensity * 0.3),
                  Colors.transparent,
                  Colors.blue.withOpacity(intensity * 0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStretchEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 4;
        final stretch = 1.0 + math.sin(time) * intensity * 0.3;

        return Transform(
          transform: Matrix4.diagonal3Values(stretch, 1.0 / stretch, 1.0),
          alignment: Alignment.center,
          child: Container(color: Colors.orange.withOpacity(intensity * 0.2)),
        );
      },
    );
  }

  Widget _buildGlitchEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 10;
        final random = math.Random((time * 1000).round());

        return Stack(
          children: [
            Positioned(
              left: -intensity * (5 + random.nextDouble() * 10),
              child: Container(
                width: controller.dynamicCanvasWidth.value,
                height: controller.dynamicCanvasHeight.value,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.red.withOpacity(intensity * 0.6),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: intensity * (5 + random.nextDouble() * 10),
              child: Container(
                width: controller.dynamicCanvasWidth.value,
                height: controller.dynamicCanvasHeight.value,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.cyan.withOpacity(intensity * 0.6),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            ...List.generate((intensity * 25).round(), (index) {
              final y =
                  random.nextDouble() * controller.dynamicCanvasHeight.value;
              return Positioned(
                left: 0,
                top: y,
                child: Container(
                  width: controller.dynamicCanvasWidth.value,
                  height: random.nextBool() ? 2 : 4,
                  color: [
                    Colors.red,
                    Colors.green,
                    Colors.blue,
                    Colors.white,
                  ][random.nextInt(4)]
                      .withOpacity(intensity * 0.8),
                ),
              );
            }),
            ...List.generate((intensity * 50).round(), (index) {
              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: random.nextDouble() * controller.dynamicCanvasHeight.value,
                child: Container(
                  width: random.nextDouble() * 8 + 2,
                  height: random.nextDouble() * 8 + 2,
                  color: Colors.white.withOpacity(
                    intensity * random.nextDouble(),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildNoiseEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final random = math.Random(
          (controller.animationController.value * 1000).round(),
        );

        return Stack(
          children: List.generate((intensity * 800).round(), (index) {
            return Positioned(
              left: random.nextDouble() * controller.dynamicCanvasWidth.value,
              top: random.nextDouble() * controller.dynamicCanvasHeight.value,
              child: Container(
                width: 1,
                height: 1,
                color: [
                  Colors.white,
                  Colors.grey[300]!,
                  Colors.grey[600]!,
                  Colors.black,
                ][random.nextInt(
                  4,
                )]
                    .withOpacity(intensity * random.nextDouble()),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildTVEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 20;
        final flicker = (math.sin(time * math.pi) * 0.5 + 0.5) * intensity;

        return Stack(
          children: [
            ...List.generate(
              (controller.dynamicCanvasHeight.value / 3).round(),
              (index) {
                return Positioned(
                  left: 0,
                  top: index * 3.0,
                  child: Container(
                    width: controller.dynamicCanvasWidth.value,
                    height: 1,
                    color: Colors.black.withOpacity(flicker * 0.4),
                  ),
                );
              },
            ),
            Container(
              width: controller.dynamicCanvasWidth.value,
              height: controller.dynamicCanvasHeight.value,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(flicker * 0.1),
                    Colors.transparent,
                    Colors.white.withOpacity(flicker * 0.1),
                  ],
                ),
              ),
            ),
            if (flicker > 0.7)
              ...List.generate(5, (index) {
                final random = math.Random(index);
                return Positioned(
                  left: 0,
                  top: random.nextDouble() *
                      controller.dynamicCanvasHeight.value,
                  child: Container(
                    width: controller.dynamicCanvasWidth.value,
                    height: 8,
                    color: Colors.white.withOpacity(0.3),
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  Widget _buildRGBEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 15;
        final random = math.Random((time * 100).round());

        return Stack(
          children: [
            Positioned(
              left: -intensity * (8 + random.nextDouble() * 5),
              top: random.nextDouble() * intensity * 3 - intensity * 1.5,
              child: Container(
                width: controller.dynamicCanvasWidth.value,
                height: controller.dynamicCanvasHeight.value,
                color: Colors.red.withOpacity(intensity * 0.7),
              ),
            ),
            Positioned(
              left: intensity * (8 + random.nextDouble() * 5),
              top: -random.nextDouble() * intensity * 3 + intensity * 1.5,
              child: Container(
                width: controller.dynamicCanvasWidth.value,
                height: controller.dynamicCanvasHeight.value,
                color: Colors.green.withOpacity(intensity * 0.7),
              ),
            ),
            Positioned(
              left: random.nextDouble() * intensity * 6 - intensity * 3,
              top: intensity * (4 + random.nextDouble() * 3),
              child: Container(
                width: controller.dynamicCanvasWidth.value,
                height: controller.dynamicCanvasHeight.value,
                color: Colors.blue.withOpacity(intensity * 0.7),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildConvexEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 5;
        final pulse = (math.sin(time) * 0.3 + 0.7) * intensity;

        return Stack(
          children: [
            ...List.generate(5, (index) {
              final size = (index + 1) * 0.2 * pulse;
              return Center(
                child: Container(
                  width: controller.dynamicCanvasWidth.value * size,
                  height: controller.dynamicCanvasHeight.value * size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withOpacity(intensity * 0.3 / (index + 1)),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            }),
            Center(
              child: Container(
                width: 30 + pulse * 50,
                height: 30 + pulse * 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withOpacity(intensity * 0.9),
                      Colors.yellow.withOpacity(intensity * 0.6),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGhostEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 8;

        return Stack(
          children: List.generate(7, (index) {
            final offset = index * 8.0 * intensity;
            final opacity = intensity * 0.3 / (index * 0.5 + 1);
            final flicker = (math.sin(time + index * 0.5) * 0.3 + 0.7);

            return Positioned(
              left: offset,
              top: offset * 0.3,
              child: Container(
                width: controller.dynamicCanvasWidth.value,
                height: controller.dynamicCanvasHeight.value,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(opacity * flicker),
                      Colors.cyan.withOpacity(opacity * flicker * 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildJPEGEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 12;
        final random = math.Random((time * 10).round());

        return Stack(
          children: [
            ...List.generate((intensity * 30).round(), (index) {
              final blockRandom = math.Random(index + (time * 10).round());
              final blockSize = 16.0 + blockRandom.nextDouble() * 32;

              return Positioned(
                left: (blockRandom.nextDouble() *
                            controller.dynamicCanvasWidth.value /
                            blockSize)
                        .round() *
                    blockSize,
                top: (blockRandom.nextDouble() *
                            controller.dynamicCanvasHeight.value /
                            blockSize)
                        .round() *
                    blockSize,
                child: Container(
                  width: blockSize,
                  height: blockSize,
                  color: [
                    Colors.red,
                    Colors.green,
                    Colors.blue,
                    Colors.yellow,
                    Colors.pink,
                    Colors.cyan,
                  ][blockRandom.nextInt(6)]
                      .withOpacity(intensity * 0.7),
                ),
              );
            }),
            ...List.generate((intensity * 15).round(), (index) {
              final lineRandom = math.Random(index * 2);
              return Positioned(
                left: 0,
                top: (lineRandom.nextDouble() *
                            controller.dynamicCanvasHeight.value /
                            8)
                        .round() *
                    8.0,
                child: Container(
                  width: controller.dynamicCanvasWidth.value,
                  height: 8,
                  color: Colors.grey.withOpacity(intensity * 0.5),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildStrobeEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final strobeSpeed = 1 + intensity * 10; // Faster strobe with intensity
        final flash =
            (controller.animationController.value * strobeSpeed * 10) % 1 < 0.1;

        return Container(
          width: controller.dynamicCanvasWidth.value,
          height: controller.dynamicCanvasHeight.value,
          color: flash
              ? Colors.white.withOpacity(intensity * 0.9)
              : Colors.transparent,
        );
      },
    );
  }

  Widget _buildFlowEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 5;

        return Stack(
          children: List.generate(7, (index) {
            final offset = math.sin(time + index * 0.5) * intensity * 15;
            return Transform.translate(
              offset: Offset(offset, 0),
              child: Container(
                width: controller.dynamicCanvasWidth.value,
                height: controller.dynamicCanvasHeight.value,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.withOpacity(intensity * 0.1 / (index + 1)),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildMultiEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 10;

        return Stack(
          children: List.generate(5, (index) {
            final offset = math.sin(time + index * 1.2) * intensity * 15;
            final colorIndex = index % 3;
            final colors = [Colors.red, Colors.green, Colors.blue];

            return Transform.translate(
              offset: Offset(offset, offset * 0.5),
              child: Container(
                width: controller.dynamicCanvasWidth.value,
                height: controller.dynamicCanvasHeight.value,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colors[colorIndex].withOpacity(
                        intensity * 0.4 / (index * 0.3 + 1),
                      ),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildShortsEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 8;
        final flicker = (math.sin(time * 3) * 0.5 + 0.5) * intensity;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.brown.withOpacity(intensity * 0.3),
                    Colors.orange.withOpacity(intensity * 0.2),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              child: Container(
                width: 5 + intensity * 10,
                height: controller.dynamicCanvasHeight.value,
                color: Colors.red.withOpacity(flicker * 0.8),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 5 + intensity * 10,
                height: controller.dynamicCanvasHeight.value,
                color: Colors.red.withOpacity(flicker * 0.8),
              ),
            ),
            ...List.generate(
              (controller.dynamicCanvasHeight.value / 15).round(),
              (index) {
                return Positioned(
                  left: 0,
                  top: index * 15.0,
                  child: Container(
                    width: controller.dynamicCanvasWidth.value,
                    height: 2,
                    color: Colors.white.withOpacity(flicker * 0.4),
                  ),
                );
              },
            ),
            ...List.generate(5, (index) {
              final random = math.Random(index);
              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: 0,
                child: Container(
                  width: 1,
                  height: controller.dynamicCanvasHeight.value,
                  color: Colors.white.withOpacity(intensity * 0.6),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildDateEffect(double intensity, double lightness, double value) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final flicker =
            (math.sin(controller.animationController.value * 6) * 0.3 + 0.7) *
                intensity;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.brown.withOpacity(intensity * lightness * 0.3),
                    Colors.yellow.withOpacity(intensity * value * 0.2),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: 20,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${DateTime.now().day.toString().padLeft(2, '0')}/${DateTime.now().month.toString().padLeft(2, '0')}/${DateTime.now().year} ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: Colors.yellow.withOpacity(flicker),
                    fontSize: 16,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnalogSplitEffect(double intensity) {
    return Stack(
      children: [
        Positioned(
          left: 0,
          child: Container(
            width: Get.find<NyotaGridController>().dynamicCanvasWidth.value / 2,
            height: Get.find<NyotaGridController>().dynamicCanvasHeight.value,
            color: Colors.red.withOpacity(intensity * 0.3),
          ),
        ),
        Positioned(
          right: 0,
          child: Container(
            width: Get.find<NyotaGridController>().dynamicCanvasWidth.value / 2,
            height: Get.find<NyotaGridController>().dynamicCanvasHeight.value,
            color: Colors.blue.withOpacity(intensity * 0.3),
          ),
        ),
      ],
    );
  }

  Widget _buildSuper8Effect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 6;
        final flicker = (math.sin(time * 4) * 0.4 + 0.6) * intensity;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.brown.withOpacity(intensity * 0.4),
                    Colors.yellow.withOpacity(intensity * 0.3),
                    Colors.orange.withOpacity(intensity * 0.2),
                  ],
                ),
              ),
            ),
            ...List.generate(20, (index) {
              return Positioned(
                left: 5,
                top: index * (controller.dynamicCanvasHeight.value / 20),
                child: Container(
                  width: 8,
                  height: 15,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(intensity * 0.8),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
            ...List.generate(20, (index) {
              return Positioned(
                right: 5,
                top: index * (controller.dynamicCanvasHeight.value / 20),
                child: Container(
                  width: 8,
                  height: 15,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(intensity * 0.8),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
            ...List.generate(8, (index) {
              return Positioned(
                left: 20,
                top: index * (controller.dynamicCanvasHeight.value / 8),
                child: Container(
                  width: controller.dynamicCanvasWidth.value - 40,
                  height: 3,
                  color: Colors.black.withOpacity(flicker * 0.6),
                ),
              );
            }),
            ...List.generate(3, (index) {
              final random = math.Random(index);
              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: random.nextDouble() * controller.dynamicCanvasHeight.value,
                child: Container(
                  width: 50 + random.nextDouble() * 100,
                  height: 50 + random.nextDouble() * 100,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        Colors.yellow.withOpacity(flicker * 0.5),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            }),
            ...List.generate((intensity * 20).round(), (index) {
              final random = math.Random(index);
              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: random.nextDouble() * controller.dynamicCanvasHeight.value,
                child: Container(
                  width: random.nextBool() ? 1 : 2,
                  height: random.nextDouble() * 50 + 10,
                  color: Colors.white.withOpacity(intensity * 0.7),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildClassicEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 2;
        final warmth = (math.sin(time) * 0.2 + 0.8) * intensity;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(
                      0xFF8B4513,
                    ).withOpacity(intensity * 0.4), // Saddle brown
                    Color(0xFFDEB887).withOpacity(intensity * 0.3), // Burlywood
                    Color(
                      0xFFF4A460,
                    ).withOpacity(intensity * 0.2), // Sandy brown
                  ],
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.8,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(intensity * 0.4),
                  ],
                ),
              ),
            ),
            ...List.generate((intensity * 100).round(), (index) {
              final random = math.Random(index);
              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: random.nextDouble() * controller.dynamicCanvasHeight.value,
                child: Container(
                  width: 1,
                  height: 1,
                  color: Colors.brown.withOpacity(warmth * 0.3),
                ),
              );
            }),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.yellow.withOpacity(warmth * 0.1),
                    Colors.transparent,
                    Colors.orange.withOpacity(warmth * 0.1),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildKaleidoEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 3;
        final rotation = time * intensity;

        return Stack(
          children: List.generate(8, (index) {
            final angle = (index * math.pi / 4) + rotation;
            final colors = [
              Colors.red,
              Colors.orange,
              Colors.yellow,
              Colors.green,
              Colors.blue,
              Colors.indigo,
              Colors.purple,
              Colors.pink,
            ];

            return Transform.rotate(
              angle: angle,
              child: Container(
                decoration: BoxDecoration(
                  gradient: SweepGradient(
                    colors: [
                      colors[index].withOpacity(intensity * 0.3),
                      Colors.transparent,
                      colors[(index + 1) % colors.length].withOpacity(
                        intensity * 0.3,
                      ),
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.25, 0.5, 1.0],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildRetroNoiseEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 20;
        final random = math.Random((time * 100).round());

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.grey.withOpacity(intensity * 0.2),
                    Colors.black.withOpacity(intensity * 0.1),
                  ],
                ),
              ),
            ),
            ...List.generate((intensity * 1500).round(), (index) {
              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: random.nextDouble() * controller.dynamicCanvasHeight.value,
                child: Container(
                  width: 1,
                  height: 1,
                  color: [
                    Colors.white,
                    Colors.grey[300]!,
                    Colors.grey[600]!,
                    Colors.black,
                    Colors.red,
                    Colors.green,
                    Colors.blue,
                  ][random.nextInt(
                    7,
                  )]
                      .withOpacity(intensity * random.nextDouble()),
                ),
              );
            }),
            ...List.generate(5, (index) {
              final y =
                  random.nextDouble() * controller.dynamicCanvasHeight.value;
              return Positioned(
                left: 0,
                top: y,
                child: Container(
                  width: controller.dynamicCanvasWidth.value,
                  height: 4 + random.nextDouble() * 8,
                  color: Colors.white.withOpacity(intensity * 0.4),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildBWEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 12;
        final contrast = (math.sin(time) * 0.3 + 0.7) * intensity;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(contrast * 0.4),
                    Colors.white.withOpacity(contrast * 0.3),
                    Colors.black.withOpacity(contrast * 0.4),
                  ],
                ),
              ),
            ),
            if (contrast > 0.8) Container(color: Colors.white.withOpacity(0.1)),
            ...List.generate((intensity * 80).round(), (index) {
              final random = math.Random(index);
              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: random.nextDouble() * controller.dynamicCanvasHeight.value,
                child: Container(
                  width: 2,
                  height: 2,
                  color: random.nextBool()
                      ? Colors.white.withOpacity(intensity * 0.3)
                      : Colors.black.withOpacity(intensity * 0.3),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildLightEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 4;
        final brightness = (math.sin(time * 2) * 0.4 + 0.6) * intensity;

        return Stack(
          children: [
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: controller.dynamicCanvasWidth.value * 0.6,
                height: controller.dynamicCanvasHeight.value * 0.6,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topRight,
                    radius: 0.8,
                    colors: [
                      Colors.yellow.withOpacity(brightness * 0.6),
                      Colors.orange.withOpacity(brightness * 0.4),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              child: Container(
                width: controller.dynamicCanvasWidth.value * 0.4,
                height: controller.dynamicCanvasHeight.value * 0.4,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.bottomLeft,
                    radius: 0.6,
                    colors: [
                      Colors.white.withOpacity(brightness * 0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            ...List.generate(6, (index) {
              final angle = (index * math.pi / 3) + time;
              return Transform.rotate(
                angle: angle,
                child: Positioned(
                  right: 0,
                  top: controller.dynamicCanvasHeight.value * 0.3,
                  child: Container(
                    width: controller.dynamicCanvasWidth.value * 0.8,
                    height: 3,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withOpacity(brightness * 0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildDripEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 6;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.blue.withOpacity(intensity * 0.1),
                  ],
                ),
              ),
            ),
            ...List.generate((intensity * 40).round(), (index) {
              final random = math.Random(index);
              final speed = 0.8 + random.nextDouble() * 1.2;
              final size = 3 + random.nextDouble() * 5;
              final y = (random.nextDouble() *
                              controller.dynamicCanvasHeight.value *
                              2 +
                          time * speed * 60) %
                      (controller.dynamicCanvasHeight.value + 20) -
                  20;

              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: y,
                child: Container(
                  width: size,
                  height: size * 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.lightBlue.withOpacity(intensity * 0.8),
                        Colors.blue.withOpacity(intensity * 0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(size),
                      bottom: Radius.circular(size / 2),
                    ),
                  ),
                ),
              );
            }),
            ...List.generate(8, (index) {
              final random = math.Random(index * 3);
              final splash = (time + index * 0.5) % 2 < 0.2;

              if (splash) {
                return Positioned(
                  left:
                      random.nextDouble() * controller.dynamicCanvasWidth.value,
                  bottom: 0,
                  child: Container(
                    width: 15 + random.nextDouble() * 20,
                    height: 8 + random.nextDouble() * 12,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(intensity * 0.8),
                          Colors.blue.withOpacity(intensity * 0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                );
              }
              return SizedBox.shrink();
            }),
          ],
        );
      },
    );
  }

  Widget _buildFlashDripEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 8;
        final flash = (time % 1) < 0.1;

        return Stack(
          children: [
            if (flash)
              Container(color: Colors.white.withOpacity(intensity * 0.4)),
            ...List.generate((intensity * 35).round(), (index) {
              final random = math.Random(index);
              final speed = 1.0 + random.nextDouble() * 1.5;
              final size = 4 + random.nextDouble() * 6;
              final y = (random.nextDouble() *
                              controller.dynamicCanvasHeight.value *
                              2 +
                          time * speed * 50) %
                      (controller.dynamicCanvasHeight.value + 25) -
                  25;

              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: y,
                child: Container(
                  width: size,
                  height: size * 2.5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: flash
                          ? [
                              Colors.white.withOpacity(intensity * 0.9),
                              Colors.yellow.withOpacity(intensity * 0.8),
                            ]
                          : [
                              Colors.grey.withOpacity(intensity * 0.7),
                              Colors.blue.withOpacity(intensity * 0.6),
                            ],
                    ),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(size),
                      bottom: Radius.circular(size / 2),
                    ),
                    boxShadow: flash
                        ? [
                            BoxShadow(
                              color: Colors.white.withOpacity(
                                intensity * 0.5,
                              ),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ]
                        : [],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildWeatherRippleEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 4;

        return Stack(
          children: List.generate(6, (index) {
            final phase = time + index * 0.8;
            final radius = (phase % 3) / 3;
            final opacity = (1 - radius) * intensity;

            return Center(
              child: Container(
                width: controller.dynamicCanvasWidth.value * radius * 1.5,
                height: controller.dynamicCanvasHeight.value * radius * 1.5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.blue.withOpacity(opacity * 0.8),
                    width: 2 + intensity * 3,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildSunlightEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 2;
        final brightness = (math.sin(time) * 0.3 + 0.7) * intensity;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.yellow.withOpacity(brightness * 0.5),
                    Colors.orange.withOpacity(brightness * 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            ...List.generate(12, (index) {
              final angle = (index * math.pi / 6) + time * 0.5;
              return Transform.rotate(
                angle: angle,
                child: Positioned(
                  top: 0,
                  left: controller.dynamicCanvasWidth.value / 2 - 2,
                  child: Container(
                    width: 4,
                    height: controller.dynamicCanvasHeight.value * 0.7,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withOpacity(brightness * 0.6),
                          Colors.yellow.withOpacity(brightness * 0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            Positioned(
              top: 50,
              left: controller.dynamicCanvasWidth.value / 2 - 30,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withOpacity(brightness * 0.8),
                      Colors.yellow.withOpacity(brightness * 0.4),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFlickerEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 200.0,
      ),
      builder: (context, child) {
        final flicker =
            (math.sin(DateTime.now().millisecondsSinceEpoch / 200.0) * 0.5 +
                    0.5) *
                intensity;
        return Container(color: Colors.white.withOpacity(flicker * 0.3));
      },
    );
  }

  Widget _buildFourSplitEffect() {
    final controller = Get.find<NyotaGridController>();

    return Container(
      width: controller.dynamicCanvasWidth.value,
      height: controller.dynamicCanvasHeight.value,
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _buildGridPanel('1', Colors.red.withOpacity(0.3)),
                ),
                Container(width: 2, color: Colors.white.withOpacity(0.8)),
                Expanded(
                  child: _buildGridPanel('2', Colors.green.withOpacity(0.3)),
                ),
              ],
            ),
          ),
          Container(height: 2, color: Colors.white.withOpacity(0.8)),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _buildGridPanel('3', Colors.blue.withOpacity(0.3)),
                ),
                Container(width: 2, color: Colors.white.withOpacity(0.8)),
                Expanded(
                  child: _buildGridPanel('4', Colors.yellow.withOpacity(0.3)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNineSplitEffect() {
    final controller = Get.find<NyotaGridController>();

    return Container(
      width: controller.dynamicCanvasWidth.value,
      height: controller.dynamicCanvasHeight.value,
      child: Column(
        children: List.generate(
          3,
          (row) => Expanded(
            child: Column(
              children: [
                if (row > 0)
                  Container(height: 1, color: Colors.white.withOpacity(0.8)),
                Expanded(
                  child: Row(
                    children: List.generate(
                      3,
                      (col) => Expanded(
                        child: Row(
                          children: [
                            if (col > 0)
                              Container(
                                width: 1,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            Expanded(
                              child: _buildGridPanel(
                                '${row * 3 + col + 1}',
                                Colors.primaries[row * 3 + col].withOpacity(
                                  0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final pulse =
            (math.sin(controller.animationController.value * 8) * 0.5 + 0.5);

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topLeft,
                  radius: 0.6,
                  colors: [
                    Colors.red.withOpacity(intensity * 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Positioned(
              top: 20,
              left: 20,
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(pulse * intensity),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'REC',
                    style: TextStyle(
                      color: Colors.red.withOpacity(intensity),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVHSEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 3;
        final tracking = math.sin(time) * intensity * 5;

        return Stack(
          children: [
            Transform.translate(
              offset: Offset(tracking, 0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.withOpacity(intensity * 0.2),
                      Colors.purple.withOpacity(intensity * 0.15),
                    ],
                  ),
                ),
              ),
            ),
            ...List.generate(
              (controller.dynamicCanvasHeight.value / 4).round(),
              (index) {
                return Positioned(
                  left: 0,
                  top: index * 4.0,
                  child: Container(
                    width: controller.dynamicCanvasWidth.value,
                    height: 1,
                    color: Colors.white.withOpacity(intensity * 0.2),
                  ),
                );
              },
            ),
            ...List.generate(3, (index) {
              final y = (controller.dynamicCanvasHeight.value / 3) * index +
                  tracking * 2;
              return Positioned(
                left: 0,
                top: y,
                child: Container(
                  width: controller.dynamicCanvasWidth.value,
                  height: 15,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.grey.withOpacity(intensity * 0.4),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildRetro2NoiseEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 25;
        final random = math.Random((time * 100).round());

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.purple.withOpacity(intensity * 0.2),
                    Colors.orange.withOpacity(intensity * 0.15),
                  ],
                ),
              ),
            ),
            ...List.generate((intensity * 2000).round(), (index) {
              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: random.nextDouble() * controller.dynamicCanvasHeight.value,
                child: Container(
                  width: 1 + random.nextDouble(),
                  height: 1 + random.nextDouble(),
                  color: [
                    Colors.red,
                    Colors.green,
                    Colors.blue,
                    Colors.yellow,
                    Colors.pink,
                    Colors.cyan,
                    Colors.white,
                    Colors.orange,
                  ][random.nextInt(
                    8,
                  )]
                      .withOpacity(intensity * random.nextDouble()),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildLineEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 8;
        final flicker = (math.sin(time * 3) * 0.3 + 0.7) * intensity;

        return Stack(
          children: [
            ...List.generate(8, (index) {
              final y = (controller.dynamicCanvasHeight.value / 8) * index +
                  math.sin(time + index * 0.5) * 10;
              return Positioned(
                left: 0,
                top: y,
                child: Container(
                  width: controller.dynamicCanvasWidth.value,
                  height: 3 + math.sin(time + index) * 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.white.withOpacity(flicker * 0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            }),
            ...List.generate(5, (index) {
              final x = (time * 20 + index * 50) %
                      (controller.dynamicCanvasWidth.value + 20) -
                  20;
              return Positioned(
                left: x,
                top: 0,
                child: Container(
                  width: 1,
                  height: controller.dynamicCanvasHeight.value,
                  color: Colors.white.withOpacity(intensity * 0.6),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildGrainEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 15;
        final random = math.Random((time * 50).round());

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.brown.withOpacity(intensity * 0.2),
                    Colors.grey.withOpacity(intensity * 0.15),
                  ],
                ),
              ),
            ),
            ...List.generate((intensity * 500).round(), (index) {
              final grainRandom = math.Random(index + (time * 10).round());
              final size = 1 + grainRandom.nextDouble() * 3;
              return Positioned(
                left: grainRandom.nextDouble() *
                    controller.dynamicCanvasWidth.value,
                top: grainRandom.nextDouble() *
                    controller.dynamicCanvasHeight.value,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: [
                      Colors.brown,
                      Colors.grey,
                      Colors.black,
                      Colors.white,
                    ][grainRandom.nextInt(
                      4,
                    )]
                        .withOpacity(intensity * grainRandom.nextDouble()),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
            ...List.generate(20, (index) {
              final clusterRandom = math.Random(index * 2);
              final x = (clusterRandom.nextDouble() *
                              controller.dynamicCanvasWidth.value +
                          time * 30) %
                      (controller.dynamicCanvasWidth.value + 50) -
                  50;
              final y = clusterRandom.nextDouble() *
                  controller.dynamicCanvasHeight.value;

              return Positioned(
                left: x,
                top: y,
                child: Container(
                  width: 8 + clusterRandom.nextDouble() * 12,
                  height: 8 + clusterRandom.nextDouble() * 12,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        Colors.grey.withOpacity(intensity * 0.4),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildFlashEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 12;
        final flashFrequency =
            1 + intensity * 4; // Faster flashing with higher intensity
        final flash = (time * flashFrequency) % 2 < 0.2; // Short flash duration

        return Stack(
          children: [
            if (flash)
              Container(color: Colors.white.withOpacity(intensity * 0.9)),
            if (flash)
              Center(
                child: Container(
                  width: 100 + intensity * 200,
                  height: 100 + intensity * 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withOpacity(intensity),
                        Colors.yellow.withOpacity(intensity * 0.7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            if (flash)
              ...List.generate(12, (index) {
                final angle = (index * math.pi / 6);
                return Transform.rotate(
                  angle: angle,
                  child: Positioned(
                    left: controller.dynamicCanvasWidth.value / 2 - 3,
                    top: controller.dynamicCanvasHeight.value / 2 - 100,
                    child: Container(
                      width: 6,
                      height: 200,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withOpacity(intensity * 0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  Widget _buildRetro2LightEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 3;
        final brightness = (math.sin(time * 2) * 0.4 + 0.6) * intensity;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.orange.withOpacity(brightness * 0.4),
                    Colors.red.withOpacity(brightness * 0.3),
                    Colors.yellow.withOpacity(brightness * 0.2),
                  ],
                ),
              ),
            ),
            ...List.generate(4, (index) {
              final lightRandom = math.Random(index);
              final lightTime = time + index * 0.5;
              final lightIntensity =
                  (math.sin(lightTime * 3) * 0.3 + 0.7) * intensity;

              return Positioned(
                left: lightRandom.nextDouble() *
                    controller.dynamicCanvasWidth.value *
                    0.8,
                top: lightRandom.nextDouble() *
                    controller.dynamicCanvasHeight.value *
                    0.6,
                child: Container(
                  width: 80 + lightRandom.nextDouble() * 120,
                  height: 80 + lightRandom.nextDouble() * 120,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        Colors.orange.withOpacity(lightIntensity * 0.6),
                        Colors.yellow.withOpacity(lightIntensity * 0.4),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            }),
            ...List.generate(6, (index) {
              final edgeFlicker =
                  (math.sin(time * 8 + index) * 0.5 + 0.5) * intensity;
              final isVertical = index % 2 == 0;

              return Positioned(
                left: isVertical
                    ? (index / 2) * (controller.dynamicCanvasWidth.value / 3)
                    : 0,
                top: !isVertical
                    ? (index / 2) * (controller.dynamicCanvasHeight.value / 3)
                    : 0,
                child: Container(
                  width: isVertical ? 3 : controller.dynamicCanvasWidth.value,
                  height:
                      !isVertical ? 3 : controller.dynamicCanvasHeight.value,
                  color: Colors.orange.withOpacity(edgeFlicker * 0.5),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildStyleComicEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 5;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.yellow.withOpacity(intensity * 0.3),
                    Colors.red.withOpacity(intensity * 0.2),
                    Colors.blue.withOpacity(intensity * 0.2),
                  ],
                ),
              ),
            ),
            ...List.generate((intensity * 150).round(), (index) {
              final dotRandom = math.Random(index);
              final gridSize = 12.0;
              final dotSize = 3 + intensity * 4;

              return Positioned(
                left: (dotRandom.nextDouble() *
                            controller.dynamicCanvasWidth.value /
                            gridSize)
                        .round() *
                    gridSize,
                top: (dotRandom.nextDouble() *
                            controller.dynamicCanvasHeight.value /
                            gridSize)
                        .round() *
                    gridSize,
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: [
                      Colors.cyan,
                      Colors.pink,
                      Colors.yellow,
                      Colors.black,
                    ][dotRandom.nextInt(4)]
                        .withOpacity(intensity * 0.6),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
            ...List.generate(15, (index) {
              final lineRandom = math.Random(index);
              final angle = lineRandom.nextDouble() * math.pi * 2;

              return Transform.rotate(
                angle: angle,
                child: Positioned(
                  left: lineRandom.nextDouble() *
                      controller.dynamicCanvasWidth.value,
                  top: lineRandom.nextDouble() *
                      controller.dynamicCanvasHeight.value,
                  child: Container(
                    width: 30 + lineRandom.nextDouble() * 60,
                    height: 2,
                    color: Colors.black.withOpacity(intensity * 0.7),
                  ),
                ),
              );
            }),
            if (intensity > 0.7)
              Center(
                child: Transform.rotate(
                  angle: time,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          Colors.yellow.withOpacity(intensity * 0.8),
                          Colors.red.withOpacity(intensity * 0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCelebrateSnowEffect(double intensity) {
    return _buildSnowEffect(intensity);
  }

  Widget _buildCelebrateFlashEffect(double intensity) {
    return _buildFlashEffect(intensity);
  }

  Widget _buildStyleGlassEffect(double intensity) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(intensity * 0.3),
            Colors.cyan.withOpacity(intensity * 0.2),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildTwoSplitEffect(String layout, double intensity) {
    return layout == 'horizontal'
        ? Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.red.withOpacity(intensity * 0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Container(width: 2, color: Colors.white.withOpacity(intensity)),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue.withOpacity(intensity * 0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          )
        : Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.red.withOpacity(intensity * 0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Container(height: 2, color: Colors.white.withOpacity(intensity)),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue.withOpacity(intensity * 0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
  }

  Widget _buildMultiSplitEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 6;

        return Stack(
          children: List.generate((intensity * 8).round(), (index) {
            final splitRandom = math.Random(index);
            final x = (splitRandom.nextDouble() *
                        controller.dynamicCanvasWidth.value +
                    math.sin(time + index) * 20) %
                controller.dynamicCanvasWidth.value;
            final y = (splitRandom.nextDouble() *
                        controller.dynamicCanvasHeight.value +
                    math.cos(time + index * 0.7) * 15) %
                controller.dynamicCanvasHeight.value;
            final size = 40 + splitRandom.nextDouble() * 80;

            return Positioned(
              left: x,
              top: y,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: [
                    Colors.red,
                    Colors.green,
                    Colors.blue,
                    Colors.yellow,
                    Colors.purple,
                  ][splitRandom.nextInt(5)]
                      .withOpacity(intensity * 0.4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white.withOpacity(intensity * 0.6),
                    width: 1,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildGridPanel(String number, Color color) {
    return Container(
      color: color,
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildShatterEffect(double intensity) {
    return Stack(
      children: List.generate((intensity * 10).round(), (index) {
        final random = math.Random(index);
        return Positioned(
          left: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasWidth.value,
          top: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasHeight.value,
          child: Transform.rotate(
            angle: random.nextDouble() * math.pi,
            child: Container(
              width: random.nextDouble() * 50 + 10,
              height: 2,
              color: Colors.white.withOpacity(intensity * 0.6),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCrackEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final flicker =
            (math.sin(DateTime.now().millisecondsSinceEpoch / 1000.0) * 0.5 +
                    0.5) *
                intensity;
        return Stack(
          children: List.generate(3, (index) {
            final random = math.Random(index);
            return Positioned(
              left: random.nextDouble() *
                  Get.find<NyotaGridController>().dynamicCanvasWidth.value,
              child: Container(
                width: 2,
                height:
                    Get.find<NyotaGridController>().dynamicCanvasHeight.value *
                        intensity,
                color: Colors.white.withOpacity(flicker * 0.8),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildFractureEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final flicker =
            (math.sin(DateTime.now().millisecondsSinceEpoch / 1000.0) * 0.5 +
                    0.5) *
                intensity;
        return Stack(
          children: List.generate((intensity * 15).round(), (index) {
            final random = math.Random(index);
            return Positioned(
              left: random.nextDouble() *
                  Get.find<NyotaGridController>().dynamicCanvasWidth.value,
              top: random.nextDouble() *
                  Get.find<NyotaGridController>().dynamicCanvasHeight.value,
              child: Transform.rotate(
                angle: random.nextDouble() * math.pi,
                child: Container(
                  width: random.nextDouble() * 30 + 10,
                  height: 1,
                  color: Colors.white.withOpacity(flicker * 0.7),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildShardEffect(double intensity) {
    return Stack(
      children: List.generate((intensity * 20).round(), (index) {
        final random = math.Random(index);
        return Positioned(
          left: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasWidth.value,
          top: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasHeight.value,
          child: Transform.rotate(
            angle: random.nextDouble() * math.pi,
            child: Container(
              width: random.nextDouble() * 15 + 5,
              height: random.nextDouble() * 15 + 5,
              color: Colors.cyan.withOpacity(intensity * 0.6),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStripeEffect(String layout, double intensity) {
    return Stack(
      children: List.generate(5, (index) {
        return Positioned(
          left: layout == 'left_right'
              ? index *
                  (Get.find<NyotaGridController>().dynamicCanvasWidth.value / 5)
              : 0,
          top: layout == 'bottom_up'
              ? index *
                  (Get.find<NyotaGridController>().dynamicCanvasHeight.value /
                      5)
              : 0,
          child: Container(
            width: layout == 'left_right'
                ? 1
                : Get.find<NyotaGridController>().dynamicCanvasWidth.value,
            height: layout == 'bottom_up'
                ? 1
                : Get.find<NyotaGridController>().dynamicCanvasHeight.value,
            color: Colors.white.withOpacity(intensity * 0.5),
          ),
        );
      }),
    );
  }

  Widget _buildGridEffect(String layout, double intensity) {
    return Stack(
      children: [
        for (int i = 0; i <= 5; i++)
          if (layout == 'left_right')
            Positioned(
              left: i *
                  (Get.find<NyotaGridController>().dynamicCanvasWidth.value /
                      5),
              top: 0,
              child: Container(
                width: 1,
                height:
                    Get.find<NyotaGridController>().dynamicCanvasHeight.value,
                color: Colors.white.withOpacity(intensity * 0.5),
              ),
            )
          else
            Positioned(
              top: i *
                  (Get.find<NyotaGridController>().dynamicCanvasHeight.value /
                      5),
              left: 0,
              child: Container(
                width: Get.find<NyotaGridController>().dynamicCanvasWidth.value,
                height: 1,
                color: Colors.white.withOpacity(intensity * 0.5),
              ),
            ),
      ],
    );
  }

  Widget _buildRippleEffect(String layout, double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final flicker =
            (math.sin(DateTime.now().millisecondsSinceEpoch / 1000.0) * 0.5 +
                    0.5) *
                intensity;
        return Center(
          child: Container(
            width: Get.find<NyotaGridController>().dynamicCanvasWidth.value *
                intensity,
            height: Get.find<NyotaGridController>().dynamicCanvasHeight.value *
                intensity,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.blue.withOpacity(flicker * 0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRingEffect(String layout, double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final flicker =
            (math.sin(DateTime.now().millisecondsSinceEpoch / 1000.0) * 0.5 +
                    0.5) *
                intensity;
        return Center(
          child: Container(
            width: Get.find<NyotaGridController>().dynamicCanvasWidth.value *
                intensity,
            height: Get.find<NyotaGridController>().dynamicCanvasHeight.value *
                intensity,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(flicker * 0.7),
                width: 2,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTwillEffect(String color, double intensity) {
    final selectedColor = _getColorFromString(color);
    return Stack(
      children: List.generate(
        (Get.find<NyotaGridController>().dynamicCanvasHeight.value / 20)
            .round(),
        (index) {
          return Positioned(
            left: 0,
            top: index * 20.0,
            child: Container(
              width: Get.find<NyotaGridController>().dynamicCanvasWidth.value,
              height: 1,
              color: selectedColor.withOpacity(intensity * 0.3),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWaveEffect(String color, double intensity) {
    final selectedColor = _getColorFromString(color);
    return Stack(
      children: List.generate(5, (index) {
        return Positioned(
          left: 0,
          top: index *
              (Get.find<NyotaGridController>().dynamicCanvasHeight.value / 5),
          child: Container(
            width: Get.find<NyotaGridController>().dynamicCanvasWidth.value,
            height: 2,
            color: selectedColor.withOpacity(intensity * 0.4),
          ),
        );
      }),
    );
  }

  Widget _buildDotEffect(String color, double intensity) {
    final selectedColor = _getColorFromString(color);
    return Stack(
      children: List.generate((intensity * 50).round(), (index) {
        final random = math.Random(index);
        return Positioned(
          left: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasWidth.value,
          top: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasHeight.value,
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: selectedColor.withOpacity(intensity * 0.6),
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildArcEffect(String color, double intensity) {
    final selectedColor = _getColorFromString(color);
    return Stack(
      children: List.generate(5, (index) {
        return Positioned(
          left: index *
              (Get.find<NyotaGridController>().dynamicCanvasWidth.value / 5),
          top: 0,
          child: Container(
            width: 1,
            height: Get.find<NyotaGridController>().dynamicCanvasHeight.value *
                intensity,
            color: selectedColor.withOpacity(intensity * 0.5),
          ),
        );
      }),
    );
  }

  Widget _buildMoireEffect(String color, double intensity) {
    final selectedColor = _getColorFromString(color);
    return Stack(
      children: List.generate(10, (index) {
        return Positioned(
          left: 0,
          top: index *
              (Get.find<NyotaGridController>().dynamicCanvasHeight.value / 10),
          child: Container(
            width: Get.find<NyotaGridController>().dynamicCanvasWidth.value,
            height: 1,
            color: selectedColor.withOpacity(intensity * 0.4),
          ),
        );
      })
        ..addAll(
          List.generate(10, (index) {
            return Positioned(
              left: index *
                  (Get.find<NyotaGridController>().dynamicCanvasWidth.value /
                      10),
              top: 0,
              child: Container(
                width: 1,
                height:
                    Get.find<NyotaGridController>().dynamicCanvasHeight.value,
                color: selectedColor.withOpacity(intensity * 0.4),
              ),
            );
          }),
        ),
    );
  }

  Widget _buildBandhnuEffect(String color, double intensity) {
    final selectedColor = _getColorFromString(color);
    return Center(
      child: Container(
        width: Get.find<NyotaGridController>().dynamicCanvasWidth.value *
            intensity,
        height: Get.find<NyotaGridController>().dynamicCanvasHeight.value *
            intensity,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              selectedColor.withOpacity(intensity * 0.5),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRainEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 8;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.grey.withOpacity(intensity * 0.2),
                    Colors.blue.withOpacity(intensity * 0.1),
                  ],
                ),
              ),
            ),
            ...List.generate((intensity * 150).round(), (index) {
              final random = math.Random(index);
              final speed = 1.5 + random.nextDouble() * 2;
              final y = (random.nextDouble() *
                          controller.dynamicCanvasHeight.value *
                          2 +
                      time * speed * 100) %
                  (controller.dynamicCanvasHeight.value + 30);

              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: y - 30,
                child: Container(
                  width: 1 + random.nextDouble(),
                  height: 15 + random.nextDouble() * 20,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.lightBlue.withOpacity(intensity * 0.8),
                        Colors.white.withOpacity(intensity * 0.6),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(0.5),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildSnowEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 2;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(intensity * 0.1),
                    Colors.grey.withOpacity(intensity * 0.05),
                  ],
                ),
              ),
            ),
            ...List.generate((intensity * 80).round(), (index) {
              final random = math.Random(index);
              final size = 2 + random.nextDouble() * 6;
              final speed = 0.3 + random.nextDouble() * 0.7;
              final drift = math.sin(time + index * 0.1) * 20;
              final y = (random.nextDouble() *
                          controller.dynamicCanvasHeight.value *
                          2 +
                      time * speed * 50) %
                  (controller.dynamicCanvasHeight.value + 20);

              return Positioned(
                left:
                    random.nextDouble() * controller.dynamicCanvasWidth.value +
                        drift,
                top: y - 20,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(intensity * 0.8),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(intensity * 0.3),
                        blurRadius: size / 2,
                        spreadRadius: size / 4,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildDustEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 1.5;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.brown.withOpacity(intensity * 0.15),
                    Colors.orange.withOpacity(intensity * 0.1),
                  ],
                ),
              ),
            ),
            ...List.generate((intensity * 60).round(), (index) {
              final random = math.Random(index);
              final size = 1 + random.nextDouble() * 3;
              final speed = 0.1 + random.nextDouble() * 0.3;
              final x = (random.nextDouble() *
                          controller.dynamicCanvasWidth.value *
                          2 +
                      time * speed * 30) %
                  (controller.dynamicCanvasWidth.value + 10);
              final y =
                  random.nextDouble() * controller.dynamicCanvasHeight.value +
                      math.sin(time + index * 0.1) * 10;

              return Positioned(
                left: x - 10,
                top: y,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: Colors.brown.withOpacity(intensity * 0.4),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildLightningEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 20;
        final flash = (time % (5 / intensity)) < 0.1;
        final random = math.Random((time * 100).round());

        return Stack(
          children: [
            if (flash)
              Container(color: Colors.white.withOpacity(intensity * 0.6)),
            if (flash)
              ...List.generate(2 + (intensity * 3).round(), (index) {
                final startX =
                    random.nextDouble() * controller.dynamicCanvasWidth.value;
                final segments = 8 + random.nextInt(12);

                return CustomPaint(
                  size: Size(
                    controller.dynamicCanvasWidth.value,
                    controller.dynamicCanvasHeight.value,
                  ),
                  painter: LightningPainter(
                    startX: startX,
                    segments: segments,
                    intensity: intensity,
                    random: Random(index),
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  Widget _buildComicEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.yellow.withOpacity(intensity * 0.2),
                    Colors.red.withOpacity(intensity * 0.1),
                    Colors.blue.withOpacity(intensity * 0.1),
                  ],
                ),
              ),
            ),
            ...List.generate((intensity * 100).round(), (index) {
              final random = math.Random(index);
              final size = 2 + random.nextDouble() * 4;

              return Positioned(
                left: (random.nextDouble() *
                            controller.dynamicCanvasWidth.value /
                            8)
                        .round() *
                    8.0,
                top: (random.nextDouble() *
                            controller.dynamicCanvasHeight.value /
                            8)
                        .round() *
                    8.0,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: [
                      Colors.red,
                      Colors.blue,
                      Colors.yellow,
                      Colors.black,
                    ][random.nextInt(4)]
                        .withOpacity(intensity * 0.3),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
            ...List.generate(15, (index) {
              final random = math.Random(index);
              return Positioned(
                left: random.nextDouble() * controller.dynamicCanvasWidth.value,
                top: random.nextDouble() * controller.dynamicCanvasHeight.value,
                child: Container(
                  width: 20 + random.nextDouble() * 40,
                  height: 2,
                  color: Colors.black.withOpacity(intensity * 0.4),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildHalftoneEffect(double intensity) {
    return Stack(
      children: List.generate((intensity * 200).round(), (index) {
        final random = math.Random(index);
        final gridSize = 8.0;
        final dotSize = 1 + intensity * 4;

        return Positioned(
          left: (random.nextDouble() *
                      controller.dynamicCanvasWidth.value /
                      gridSize)
                  .round() *
              gridSize,
          top: (random.nextDouble() *
                      controller.dynamicCanvasHeight.value /
                      gridSize)
                  .round() *
              gridSize,
          child: Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              color: [
                Colors.cyan,
                Colors.pink,
                Colors.yellow,
                Colors.black,
              ][random.nextInt(4)]
                  .withOpacity(intensity * 0.6),
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildFireworkEffect(double intensity, String? palette) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 5;
        final burst = (time % 2) < 0.3;

        final colors = palette != null
            ? {
                'red-green-blue': [Colors.red, Colors.green, Colors.blue],
                'red-blue-white': [Colors.red, Colors.blue, Colors.white],
                'green-yellow-blue': [
                  Colors.green,
                  Colors.yellow,
                  Colors.blue,
                ],
                'white-lightgrey-darkgrey': [
                  Colors.white,
                  Colors.grey[300]!,
                  Colors.grey[700]!,
                ],
                'red-darkpink-lightpink': [
                  Colors.red,
                  Colors.pink[700]!,
                  Colors.pink[100]!,
                ],
              }[palette]
            : [Colors.red, Colors.green, Colors.blue];

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.purple.withOpacity(intensity * 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            if (burst)
              ...List.generate((intensity * 8).round(), (burstIndex) {
                final random = math.Random(burstIndex);
                final centerX =
                    random.nextDouble() * controller.dynamicCanvasWidth.value;
                final centerY = random.nextDouble() *
                    controller.dynamicCanvasHeight.value *
                    0.7;

                List<Widget> particles = [];
                for (int particleIndex = 0;
                    particleIndex < 20;
                    particleIndex++) {
                  final angle = (particleIndex / 20) * 2 * math.pi;
                  final distance = 30 + random.nextDouble() * 80;
                  final x = centerX + math.cos(angle) * distance;
                  final y = centerY + math.sin(angle) * distance;

                  particles.add(
                    Positioned(
                      left: x,
                      top: y,
                      child: Container(
                        width: 4 + random.nextDouble() * 6,
                        height: 4 + random.nextDouble() * 6,
                        decoration: BoxDecoration(
                          color: colors![random.nextInt(colors.length)]
                              .withOpacity(intensity * 0.8),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: colors[random.nextInt(colors.length)]
                                  .withOpacity(intensity * 0.4),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return Stack(children: particles);
              }),
          ],
        );
      },
    );
  }

  Widget _buildSparkleEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 10;

        return Stack(
          children: List.generate((intensity * 40).round(), (index) {
            final random = math.Random(index);
            final twinkle = (math.sin(time + index * 0.5) * 0.5 + 0.5);
            final size = 2 + random.nextDouble() * 6;

            return Positioned(
              left: random.nextDouble() * controller.dynamicCanvasWidth.value,
              top: random.nextDouble() * controller.dynamicCanvasHeight.value,
              child: Transform.rotate(
                angle: time + index,
                child: Icon(
                  Icons.star,
                  size: size * twinkle,
                  color: [
                    Colors.white,
                    Colors.yellow,
                    Colors.cyan,
                    Colors.pink,
                  ][random.nextInt(4)]
                      .withOpacity(intensity * twinkle),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildWaveDistortEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 4;

        return Stack(
          children: List.generate(10, (index) {
            final y = (controller.dynamicCanvasHeight.value / 10) * index;
            final offset = math.sin(time + index * 0.5) * intensity * 25;

            return Positioned(
              left: offset,
              top: y,
              child: Container(
                width: controller.dynamicCanvasWidth.value,
                height: controller.dynamicCanvasHeight.value / 10,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.withOpacity(intensity * 0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildSwirlEffect(double intensity) {
    return AnimatedBuilder(
      animation: controller.animationController,
      builder: (context, child) {
        final time = controller.animationController.value * 3;

        return Transform.rotate(
          angle: time * intensity * 0.5,
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                colors: [
                  Colors.transparent,
                  Colors.purple.withOpacity(intensity * 0.3),
                  Colors.transparent,
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGlowEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final flicker =
            (math.sin(DateTime.now().millisecondsSinceEpoch / 1000.0) * 0.5 +
                    0.5) *
                intensity;
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 0.8,
              colors: [
                Colors.white.withOpacity(flicker * 0.5),
                Colors.transparent,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDreamyEffect(double intensity) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.withOpacity(intensity * 0.3),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildHDREffect(double intensity) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(intensity * 0.2),
                Colors.transparent,
              ],
            ),
          ),
        ),
        ...List.generate(5, (index) {
          return Positioned(
            left: index *
                (Get.find<NyotaGridController>().dynamicCanvasWidth.value / 5),
            top: 0,
            child: Container(
              width: 1,
              height: Get.find<NyotaGridController>().dynamicCanvasHeight.value,
              color: Colors.white.withOpacity(intensity * 0.3),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildNeonEffect(double intensity) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.pink.withOpacity(intensity * 0.4),
            Colors.blue.withOpacity(intensity * 0.4),
          ],
        ),
      ),
    );
  }

  Widget _buildStarEffect(double intensity) {
    return Stack(
      children: List.generate((intensity * 20).round(), (index) {
        final random = math.Random(index);
        return Positioned(
          left: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasWidth.value,
          top: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasHeight.value,
          child: Icon(
            Icons.star,
            color: Colors.yellow.withOpacity(intensity * 0.7),
            size: random.nextDouble() * 10 + 5,
          ),
        );
      }),
    );
  }

  Widget _buildInterstellarEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final flicker =
            (math.sin(DateTime.now().millisecondsSinceEpoch / 1000.0) * 0.5 +
                    0.5) *
                intensity;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.purple.withOpacity(flicker * 0.3), Colors.black],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFireEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 100.0,
      ),
      builder: (context, child) {
        final time = DateTime.now().millisecondsSinceEpoch / 100.0;
        return Stack(
          children: List.generate((intensity * 30).round(), (index) {
            final random = math.Random(index);
            final y =
                Get.find<NyotaGridController>().dynamicCanvasHeight.value -
                    (random.nextDouble() * 100 + time * 2) % 100;
            return Positioned(
              left: random.nextDouble() *
                  Get.find<NyotaGridController>().dynamicCanvasWidth.value,
              top: y,
              child: Container(
                width: 5,
                height: 10,
                color: Colors.orange.withOpacity(intensity * 0.7),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildRibbonEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
        final flicker = (math.sin(time) * 0.5 + 0.5) * intensity;
        return Stack(
          children: [
            Positioned(
              left:
                  Get.find<NyotaGridController>().dynamicCanvasWidth.value / 2 -
                      50,
              top: (math.sin(time) * 50 +
                      Get.find<NyotaGridController>()
                              .dynamicCanvasHeight
                              .value /
                          2)
                  .clamp(
                0,
                Get.find<NyotaGridController>().dynamicCanvasHeight.value,
              ),
              child: Container(
                width: 100,
                height: 5,
                color: Colors.pink.withOpacity(flicker * 0.7),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBubbleEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 100.0,
      ),
      builder: (context, child) {
        final time = DateTime.now().millisecondsSinceEpoch / 100.0;
        return Stack(
          children: List.generate((intensity * 20).round(), (index) {
            final random = math.Random(index);
            final y =
                Get.find<NyotaGridController>().dynamicCanvasHeight.value -
                    (random.nextDouble() * 100 + time * 1.5) % 100;
            return Positioned(
              left: random.nextDouble() *
                  Get.find<NyotaGridController>().dynamicCanvasWidth.value,
              top: y,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(intensity * 0.6),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildMosaicEffect(double intensity) {
    return Stack(
      children: List.generate((intensity * 50).round(), (index) {
        final random = math.Random(index);
        return Positioned(
          left: (random.nextDouble() *
                      Get.find<NyotaGridController>().dynamicCanvasWidth.value /
                      10)
                  .round() *
              10.0,
          top: (random.nextDouble() *
                      Get.find<NyotaGridController>()
                          .dynamicCanvasHeight
                          .value /
                      10)
                  .round() *
              10.0,
          child: Container(
            width: 10,
            height: 10,
            color: Colors.grey.withOpacity(intensity * 0.5),
          ),
        );
      }),
    );
  }

  Widget _buildTriangleEffect(double intensity) {
    return Stack(
      children: List.generate((intensity * 20).round(), (index) {
        final random = math.Random(index);
        return Positioned(
          left: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasWidth.value,
          top: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasHeight.value,
          child: Transform.rotate(
            angle: random.nextDouble() * math.pi,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withOpacity(intensity * 0.6),
                    width: 2,
                  ),
                  left: BorderSide(
                    color: Colors.white.withOpacity(intensity * 0.6),
                    width: 2,
                  ),
                  right: BorderSide(
                    color: Colors.white.withOpacity(intensity * 0.6),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStyleDotEffect(double intensity) {
    return Stack(
      children: List.generate((intensity * 50).round(), (index) {
        final random = math.Random(index);
        return Positioned(
          left: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasWidth.value,
          top: random.nextDouble() *
              Get.find<NyotaGridController>().dynamicCanvasHeight.value,
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(intensity * 0.6),
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildMotionHEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
        final offset = math.cos(time * 2) * intensity * 20;
        return Transform.translate(
          offset: Offset(offset, 0),
          child: Container(
            width: Get.find<NyotaGridController>().dynamicCanvasWidth.value,
            height: Get.find<NyotaGridController>().dynamicCanvasHeight.value,
            color: Colors.grey.withOpacity(intensity * 0.2),
          ),
        );
      },
    );
  }

  Widget _buildMotionVEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
        final offset = math.cos(time * 2) * intensity * 20;
        return Transform.translate(
          offset: Offset(0, offset),
          child: Container(
            width: Get.find<NyotaGridController>().dynamicCanvasWidth.value,
            height: Get.find<NyotaGridController>().dynamicCanvasHeight.value,
            color: Colors.grey.withOpacity(intensity * 0.2),
          ),
        );
      },
    );
  }

  Widget _buildMotionXEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
        final offsetX = math.cos(time * 2) * intensity * 20;
        final offsetY = math.sin(time * 2) * intensity * 20;
        return Transform.translate(
          offset: Offset(offsetX, offsetY),
          child: Container(
            width: Get.find<NyotaGridController>().dynamicCanvasWidth.value,
            height: Get.find<NyotaGridController>().dynamicCanvasHeight.value,
            color: Colors.grey.withOpacity(intensity * 0.2),
          ),
        );
      },
    );
  }

  Widget _buildBlurEffect(double intensity) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(intensity * 0.3),
        backgroundBlendMode: BlendMode.overlay,
      ),
    );
  }

  Widget _buildDepthEffect(double range, double blur) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withOpacity(blur * 0.3),
                Colors.transparent,
              ],
            ),
          ),
        ),
        Positioned(
          left: Get.find<NyotaGridController>().dynamicCanvasWidth.value *
              (1 - range),
          top: 0,
          child: Container(
            width: Get.find<NyotaGridController>().dynamicCanvasWidth.value *
                range,
            height: Get.find<NyotaGridController>().dynamicCanvasHeight.value,
            color: Colors.grey.withOpacity(0.2),
          ),
        ),
      ],
    );
  }

  Widget _buildTiltShiftEffect(double range, double blur) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withOpacity(blur * 0.3),
                Colors.transparent,
                Colors.black.withOpacity(blur * 0.3),
              ],
              stops: [0, range, 1],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrintEffect(double intensity) {
    return Stack(
      children: List.generate((intensity * 20).round(), (index) {
        final random = math.Random(index);
        return Positioned(
          left: (random.nextDouble() *
                      Get.find<NyotaGridController>().dynamicCanvasWidth.value /
                      10)
                  .round() *
              10.0,
          top: (random.nextDouble() *
                      Get.find<NyotaGridController>()
                          .dynamicCanvasHeight
                          .value /
                      10)
                  .round() *
              10.0,
          child: Container(
            width: 10,
            height: 10,
            color: Colors.grey.withOpacity(intensity * 0.4),
          ),
        );
      }),
    );
  }

  Widget _buildFlipEffect(String layout) {
    return Transform(
      transform: layout == 'vertical'
          ? Matrix4.rotationY(math.pi)
          : layout == 'horizontal'
              ? Matrix4.rotationX(math.pi)
              : Matrix4.rotationY(math.pi) * Matrix4.rotationX(math.pi),
      alignment: Alignment.center,
      child: Container(
        width: Get.find<NyotaGridController>().dynamicCanvasWidth.value,
        height: Get.find<NyotaGridController>().dynamicCanvasHeight.value,
        color: Colors.grey.withOpacity(0.2),
      ),
    );
  }

  Widget _buildMirrorEffect(String layout) {
    return Stack(
      children: [
        if (layout == 'vertical' || layout == 'four_way')
          Positioned(
            left: 0,
            top: 0,
            child: Transform(
              transform: Matrix4.identity()..scale(-1.0, 1.0),
              alignment: Alignment.center,
              child: Container(
                width:
                    Get.find<NyotaGridController>().dynamicCanvasWidth.value /
                        2,
                height:
                    Get.find<NyotaGridController>().dynamicCanvasHeight.value,
                color: Colors.grey.withOpacity(0.2),
              ),
            ),
          ),
        if (layout == 'horizontal' || layout == 'four_way')
          Positioned(
            left: 0,
            top: 0,
            child: Transform(
              transform: Matrix4.identity()..scale(1.0, -1.0),
              alignment: Alignment.center,
              child: Container(
                width: Get.find<NyotaGridController>().dynamicCanvasWidth.value,
                height:
                    Get.find<NyotaGridController>().dynamicCanvasHeight.value /
                        2,
                color: Colors.grey.withOpacity(0.2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildScanVEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
        final y = (time * 100) %
            Get.find<NyotaGridController>().dynamicCanvasHeight.value;
        return Stack(
          children: [
            Positioned(
              left: 0,
              top: y - 10,
              child: Container(
                width: Get.find<NyotaGridController>().dynamicCanvasWidth.value,
                height: 20,
                color: Colors.white.withOpacity(intensity * 0.6),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildScanHEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
        final x = (time * 100) %
            Get.find<NyotaGridController>().dynamicCanvasWidth.value;
        return Stack(
          children: [
            Positioned(
              left: x - 10,
              top: 0,
              child: Container(
                width: 20,
                height:
                    Get.find<NyotaGridController>().dynamicCanvasHeight.value,
                color: Colors.white.withOpacity(intensity * 0.6),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFisheyeEffect(double intensity) {
    return AnimatedBuilder(
      animation: AlwaysStoppedAnimation(
        DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
      builder: (context, child) {
        final flicker =
            (math.sin(DateTime.now().millisecondsSinceEpoch / 1000.0) * 0.5 +
                    0.5) *
                intensity;
        return Transform(
          transform: Matrix4.diagonal3Values(
            1.0 + flicker * 0.5,
            1.0 + flicker * 0.5,
            1.0,
          ),
          alignment: Alignment.center,
          child: Container(
            width: Get.find<NyotaGridController>().dynamicCanvasWidth.value,
            height: Get.find<NyotaGridController>().dynamicCanvasHeight.value,
            color: Colors.grey.withOpacity(0.2),
          ),
        );
      },
    );
  }

  Widget _buildFrameTool() {
    final isMobile = Get.width < 768;
    final isTablet = Get.width >= 768 && Get.width < 1024;

    return Container(
      padding: EdgeInsets.all(
        isMobile
            ? 8
            : isTablet
                ? 12
                : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: themeHelper.primaryColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Frame Styles',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile
                      ? 14
                      : isTablet
                          ? 16
                          : 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 8 : 12),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  flex: 3, // Give more space to frames
                  child: DefaultTabController(
                    length: 3,
                    child: Column(
                      children: [
                        Container(
                          height: isMobile ? 30 : 35,
                          child: TabBar(
                            indicatorColor: themeHelper.primaryColor,
                            labelColor: Colors.white,
                            unselectedLabelColor: Colors.grey,
                            labelStyle: TextStyle(fontSize: isMobile ? 9 : 10),
                            tabs: const [
                              Tab(text: 'Basic'),
                              Tab(text: 'Professional'),
                              Tab(text: 'Artistic'),
                            ],
                          ),
                        ),
                        SizedBox(height: isMobile ? 6 : 8),
                        Expanded(
                          child: TabBarView(
                            children: [
                              SingleChildScrollView(
                                child: BasicFramesGrid(
                                  controller: controller,
                                  themeHelper: themeHelper,
                                  isMobile: isMobile,
                                  isTablet: isTablet,
                                ),
                              ),
                              SingleChildScrollView(
                                child: ProfessionalFramesGrid(
                                  controller: controller,
                                  themeHelper: themeHelper,
                                  isMobile: isMobile,
                                  isTablet: isTablet,
                                ),
                              ),
                              SingleChildScrollView(
                                child: ArtisticFramesGrid(
                                  controller: controller,
                                  themeHelper: themeHelper,
                                  isMobile: isMobile,
                                  isTablet: isTablet,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: isMobile ? 8 : 12),
                Expanded(
                  flex: 2, // Give less space to controls
                  child: SingleChildScrollView(
                    child: ResponsiveFrameControls(
                      controller: controller,
                      themeHelper: themeHelper,
                      isMobile: isMobile,
                      isTablet: isTablet,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRotateTool() {
    return Container(
      padding: EdgeInsets.all(controller.isMobile.value ? 8 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final activePhoto = controller.currentActivePhoto;
            final selectedIndex = controller.getSelectedPhotoIndex();

            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [themeHelper.primaryColor, Color(0xFFD946EF)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.rotate_right,
                    color: Colors.white,
                    size: controller.isMobile.value ? 20 : 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedIndex != -1
                              ? 'Editing Photo ${selectedIndex + 1}'
                              : 'Editing Photo 1 (Default)',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: controller.isMobile.value ? 12 : 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (activePhoto != null)
                          Text(
                            'Rotation: ${activePhoto.rotation.round()}° • Scale: ${(activePhoto.scale * 100).round()}%',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: controller.isMobile.value ? 9 : 10,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (controller.photos.length > 1)
                    PopupMenuButton<int>(
                      icon: const Icon(
                        Icons.photo_library,
                        color: Colors.white,
                      ),
                      onSelected: (index) {
                        for (int i = 0; i < controller.photos.length; i++) {
                          controller.photos[i] = controller.photos[i].copyWith(
                            isSelected: i == index,
                          );
                        }
                        controller.photos.refresh();
                      },
                      itemBuilder: (context) => List.generate(
                        controller.photos.length,
                        (index) => PopupMenuItem(
                          value: index,
                          child: Text('Photo ${index + 1}'),
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          Expanded(
            child: DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  Container(
                    height: 35,
                    child: TabBar(
                      isScrollable: true,
                      indicatorColor: themeHelper.primaryColor,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.grey,
                      labelStyle: TextStyle(
                        fontSize: controller.isMobile.value ? 9 : 10,
                      ),
                      tabs: const [
                        Tab(text: 'Rotate'),
                        Tab(text: 'Flip'),
                        Tab(text: 'Angle'),
                        Tab(text: 'Zoom'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildRotateTab(),
                        _buildFlipTab(),
                        _buildAngleTab(),
                        _buildZoomTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRotateTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildNyotaButtonGrid([
            _buildNyotaRotateButton('↺ 90°', Icons.rotate_left, () {
              controller.rotateSelectedPhoto();
            }),
            _buildNyotaRotateButton('↻ 90°', Icons.rotate_right, () {
              controller.rotatePhotoByAngle(
                controller.getSelectedPhotoIndex() != -1
                    ? controller.getSelectedPhotoIndex()
                    : 0,
                90.0,
              );
            }),
            _buildNyotaRotateButton('180°', Icons.flip, () {
              controller.rotatePhotoByAngle(
                controller.getSelectedPhotoIndex() != -1
                    ? controller.getSelectedPhotoIndex()
                    : 0,
                180.0,
              );
            }),
            _buildNyotaRotateButton('Reset', Icons.refresh, () {
              controller.setSelectedPhotoRotation(0.0);
            }),
          ]),
          const SizedBox(height: 16),
          Obx(() {
            final activePhoto = controller.currentActivePhoto;
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: themeHelper.primaryColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 300),
                    tween: Tween(
                      begin: 0,
                      end: (activePhoto?.rotation ?? 0) / 360,
                    ),
                    builder: (context, value, child) {
                      return Transform.rotate(
                        angle: value * 2 * math.pi,
                        child: Icon(
                          Icons.crop_rotate,
                          color: themeHelper.primaryColor,
                          size: controller.isMobile.value ? 32 : 40,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(activePhoto?.rotation ?? 0).round()}°',
                    style: TextStyle(
                      color: themeHelper.primaryColor,
                      fontSize: controller.isMobile.value ? 18 : 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFlipTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildNyotaButtonGrid([
            _buildNyotaRotateButton('Flip H', Icons.flip, () {
              controller.flipSelectedPhotoHorizontal();
            }),
            _buildNyotaRotateButton('Flip V', Icons.flip_camera_android, () {
              controller.flipSelectedPhotoVertical();
            }),
            _buildNyotaRotateButton('Mirror', Icons.filter_none, () {
              controller.flipSelectedPhotoHorizontal();
              controller.flipSelectedPhotoVertical();
            }),
            _buildNyotaRotateButton('Reset', Icons.refresh, () {
              final selectedIndex = controller.getSelectedPhotoIndex();
              final index = selectedIndex != -1 ? selectedIndex : 0;
              if (index < controller.photos.length) {
                controller.photos[index] = controller.photos[index].copyWith(
                  isFlippedH: false,
                  isFlippedV: false,
                );
                controller.photos.refresh();
              }
            }),
          ]),
          const SizedBox(height: 16),
          Obx(() {
            final activePhoto = controller.currentActivePhoto;
            return Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: themeHelper.primaryColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildFlipIndicator(
                        'Horizontal',
                        activePhoto?.isFlippedH ?? false,
                        Icons.flip,
                      ),
                      _buildFlipIndicator(
                        'Vertical',
                        activePhoto?.isFlippedV ?? false,
                        Icons.flip_camera_android,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAngleTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: themeHelper.primaryColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text(
                  'Fine Angle Control',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() {
                  final activePhoto = controller.currentActivePhoto;
                  return SliderTheme(
                    data: SliderTheme.of(Get.context!).copyWith(
                      activeTrackColor: themeHelper.primaryColor,
                      inactiveTrackColor: Colors.grey[700],
                      thumbColor: themeHelper.primaryColor,
                      overlayColor: themeHelper.primaryColor.withValues(
                        alpha: 0.2,
                      ),
                      trackHeight: 4.0,
                      thumbShape: RoundSliderThumbShape(
                        enabledThumbRadius:
                            controller.isMobile.value ? 10.0 : 12.0,
                      ),
                    ),
                    child: Slider(
                      value: activePhoto?.rotation ?? 0,
                      min: 0,
                      max: 360,
                      divisions: 72,
                      onChanged: (value) {
                        controller.setSelectedPhotoRotation(value);
                      },
                    ),
                  );
                }),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '0°',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: controller.isMobile.value ? 8 : 9,
                      ),
                    ),
                    Text(
                      '90°',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: controller.isMobile.value ? 8 : 9,
                      ),
                    ),
                    Text(
                      '180°',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: controller.isMobile.value ? 8 : 9,
                      ),
                    ),
                    Text(
                      '270°',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: controller.isMobile.value ? 8 : 9,
                      ),
                    ),
                    Text(
                      '360°',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: controller.isMobile.value ? 8 : 9,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Preset Angles',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                [15, 30, 45, 60, 90, 120, 135, 150, 180, 270].map((angle) {
              return _buildAnglePresetButton(angle);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildNyotaButtonGrid([
            _buildNyotaRotateButton('Zoom In', Icons.zoom_in, () {
              controller.zoomSelectedPhoto(1.2);
            }),
            _buildNyotaRotateButton('Zoom Out', Icons.zoom_out, () {
              controller.zoomSelectedPhoto(0.8);
            }),
            _buildNyotaRotateButton('Fit', Icons.fit_screen, () {
              final selectedIndex = controller.getSelectedPhotoIndex();
              final index = selectedIndex != -1 ? selectedIndex : 0;
              controller.updatePhotoScale(index, 0.8);
            }),
            _buildNyotaRotateButton('Fill', Icons.fullscreen, () {
              final selectedIndex = controller.getSelectedPhotoIndex();
              final index = selectedIndex != -1 ? selectedIndex : 0;
              controller.updatePhotoScale(index, 1.0);
            }),
          ]),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: themeHelper.primaryColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text(
                  'Zoom Level',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() {
                  final activePhoto = controller.currentActivePhoto;
                  return SliderTheme(
                    data: SliderTheme.of(Get.context!).copyWith(
                      activeTrackColor: themeHelper.primaryColor,
                      inactiveTrackColor: Colors.grey[700],
                      thumbColor: themeHelper.primaryColor,
                      overlayColor: themeHelper.primaryColor.withValues(
                        alpha: 0.2,
                      ),
                      trackHeight: 4.0,
                      thumbShape: RoundSliderThumbShape(
                        enabledThumbRadius:
                            controller.isMobile.value ? 10.0 : 12.0,
                      ),
                    ),
                    child: Slider(
                      value: activePhoto?.scale ?? 1.0,
                      min: 0.1,
                      max: 5.0,
                      divisions: 49,
                      onChanged: (value) {
                        final selectedIndex =
                            controller.getSelectedPhotoIndex();
                        final index = selectedIndex != -1 ? selectedIndex : 0;
                        controller.updatePhotoScale(index, value);
                      },
                    ),
                  );
                }),
                Obx(() {
                  final activePhoto = controller.currentActivePhoto;
                  return Text(
                    '${((activePhoto?.scale ?? 1.0) * 100).round()}%',
                    style: TextStyle(
                      color: themeHelper.primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNyotaButtonGrid(List<Widget> buttons) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      crossAxisSpacing: 2,
      mainAxisSpacing: 2,
      childAspectRatio: 1.9,
      children: buttons,
    );
  }

  Widget _buildNyotaRotateButton(
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: controller.isMobile.value ? 16 : 18),
      label: FittedBox(
        child: Text(
          label,
          style: TextStyle(
            fontSize: controller.isMobile.value ? 10 : 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: themeHelper.primaryColor.withValues(alpha: 0.2),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: controller.isMobile.value ? 8 : 12,
          vertical: controller.isMobile.value ? 8 : 10,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildFlipIndicator(String label, bool isFlipped, IconData icon) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isFlipped ? themeHelper.primaryColor : Colors.grey[700],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: controller.isMobile.value ? 20 : 24,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: isFlipped ? themeHelper.primaryColor : Colors.grey,
            fontSize: controller.isMobile.value ? 10 : 12,
            fontWeight: isFlipped ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildAnglePresetButton(int angle) {
    return ElevatedButton(
      onPressed: () {
        controller.setSelectedPhotoRotation(angle.toDouble());
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: themeHelper.primaryColor.withValues(alpha: 0.2),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: controller.isMobile.value ? 8 : 12,
          vertical: controller.isMobile.value ? 6 : 8,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: Text(
        '${angle}°',
        style: TextStyle(
          fontSize: controller.isMobile.value ? 9 : 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBackgroundTypeButton(
    String label,
    IconData icon,
    BackgroundType type,
  ) {
    return Obx(() {
      final isSelected = controller.backgroundType.value == type;
      return GestureDetector(
        onTap: () => controller.handleBackgroundTypeSelection(type),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: controller.isMobile.value ? 8 : 12,
            vertical: controller.isMobile.value ? 6 : 8,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? themeHelper.primaryColor
                : themeHelper.primaryColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? themeHelper.primaryColor : Colors.grey,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : Colors.grey,
                size: controller.isMobile.value ? 14 : 16,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey,
                  fontSize: controller.isMobile.value ? 9 : 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildGradientSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gradient Colors',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildGradientDirectionButton(
              '↘',
              'Diagonal',
              Alignment.topLeft,
              Alignment.bottomRight,
            ),
            const SizedBox(width: 8),
            _buildGradientDirectionButton(
              '→',
              'Horizontal',
              Alignment.centerLeft,
              Alignment.centerRight,
            ),
            const SizedBox(width: 8),
            _buildGradientDirectionButton(
              '↓',
              'Vertical',
              Alignment.topCenter,
              Alignment.bottomCenter,
            ),
            const SizedBox(width: 8),
            _buildGradientDirectionButton(
              '↙',
              'Diagonal 2',
              Alignment.topRight,
              Alignment.bottomLeft,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Preset Gradients',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 8,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
            childAspectRatio: 1.0,
          ),
          itemCount: _getGradientPresets().length,
          itemBuilder: (context, index) {
            final gradientData = _getGradientPresets()[index];
            return GestureDetector(
              onTap: () {
                final colors = gradientData['colors'] as List<Color>;
                print('🎨 Tapping gradient: $colors');

                controller.applySelectedGradient(
                  colors,
                  gradientData['begin'] as AlignmentGeometry,
                  gradientData['end'] as AlignmentGeometry,
                );

                controller.debugBackgroundState();
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientData['colors'] as List<Color>,
                    begin: gradientData['begin'] as AlignmentGeometry,
                    end: gradientData['end'] as AlignmentGeometry,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.grey.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    gradientData['name'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          offset: Offset(1, 1),
                          blurRadius: 2,
                          color: Colors.black,
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildGradientDirectionButton(
    String icon,
    String label,
    AlignmentGeometry begin,
    AlignmentGeometry end,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          controller.setGradientDirection(begin, end);

          controller.forceBackgroundRefresh();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: themeHelper.primaryColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Text(
                icon,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getGradientPresets() {
    return [
      {
        'name': 'Sunset',
        'colors': [themeHelper.primaryColor, Color(0xFFFFD23F)],
        'begin': Alignment.topLeft,
        'end': Alignment.bottomRight,
      },
      {
        'name': 'Ocean',
        'colors': [const Color(0xFF667eea), const Color(0xFF764ba2)],
        'begin': Alignment.topCenter,
        'end': Alignment.bottomCenter,
      },
      {
        'name': 'Forest',
        'colors': [const Color(0xFF56ab2f), const Color(0xFFa8e6cf)],
        'begin': Alignment.centerLeft,
        'end': Alignment.centerRight,
      },
      {
        'name': 'Fire',
        'colors': [const Color(0xFFf12711), const Color(0xFFf5af19)],
        'begin': Alignment.topRight,
        'end': Alignment.bottomLeft,
      },
      {
        'name': 'Purple',
        'colors': [const Color(0xFF667eea), const Color(0xFF764ba2)],
        'begin': Alignment.topLeft,
        'end': Alignment.bottomRight,
      },
      {
        'name': 'Cool',
        'colors': [const Color(0xFF2196F3), const Color(0xFF21CBF3)],
        'begin': Alignment.topCenter,
        'end': Alignment.bottomCenter,
      },
    ];
  }

  Widget _buildBlurSelector() {
    return Column(
      children: [
        const Text(
          'Blur Background Photo',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => controller.photos.isNotEmpty
              ? SizedBox(
                  height: controller.isMobile.value ? 80 : 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.photos.length,
                    itemBuilder: (context, index) {
                      final photo = controller.photos[index];
                      final size = controller.isMobile.value ? 70.0 : 90.0;
                      final isSelected =
                          controller.blurPhotoIndex.value == index;

                      return GestureDetector(
                        onTap: () => controller.setBackgroundBlur(index),
                        child: Container(
                          width: size,
                          height: size,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? themeHelper.primaryColor
                                  : Colors.grey,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.memory(
                                  photo.originalImageBytes,
                                  fit: BoxFit.cover,
                                ),
                                if (isSelected)
                                  Container(
                                    color: const Color(
                                      0xFFFF6B35,
                                    ).withValues(alpha: 0.3),
                                    child: const Center(
                                      child: Icon(
                                        Icons.check_circle,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                )
              : const Text(
                  'No photos available for blur background',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
        ),
      ],
    );
  }

  IconData _getPatternIcon(String pattern) {
    switch (pattern) {
      case 'dots':
        return Icons.blur_circular;
      case 'lines':
        return Icons.horizontal_rule;
      case 'grid':
        return Icons.grid_4x4;
      case 'diagonal':
        return Icons.texture;
      case 'none':
      default:
        return Icons.clear;
    }
  }

  Widget _buildPatternSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pattern Type',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              ['none', 'dots', 'lines', 'grid', 'diagonal'].map((pattern) {
            return Obx(() {
              final isSelected = controller.patternType.value == pattern;
              return GestureDetector(
                onTap: () {
                  print('🎨 Pattern button tapped: $pattern');
                  controller.setBackgroundPattern(pattern);

                  controller.forceBackgroundRefresh();

                  // if (controller.isMobile.value) {
                  //   HapticFeedback.lightImpact();
                  // }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: controller.isMobile.value ? 8 : 12,
                    vertical: controller.isMobile.value ? 6 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? themeHelper.primaryColor
                        : themeHelper.primaryColor.withValues(
                            alpha: 0.2,
                          ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          isSelected ? themeHelper.primaryColor : Colors.grey,
                      width: 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: themeHelper.primaryColor.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getPatternIcon(pattern),
                        color: isSelected ? Colors.white : Colors.grey,
                        size: controller.isMobile.value ? 14 : 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        pattern.toUpperCase(),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey,
                          fontSize: controller.isMobile.value ? 9 : 10,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            });
          }).toList(),
        ),
        const SizedBox(height: 12),
        Obx(
          () => controller.patternType.value != 'none'
              ? Container(
                  height: 80,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.3),
                    ),
                  ),
                  child: CustomPaint(
                    painter: PatternPainter(controller.patternType.value),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildDoodleTool() {
    return Container(
      padding: EdgeInsets.all(controller.isMobile.value ? 8 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [themeHelper.primaryColor, Color(0xFFD946EF)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.brush, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Drawing Tools',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Obx(
                      () => Text(
                        'Mode: ${controller.isDrawingMode.value ? "ON" : "OFF"} • Brush: ${controller.selectedBrushType.value}',
                        style: const TextStyle(color: Colors.grey, fontSize: 9),
                      ),
                    ),
                  ],
                ),
              ),
              Obx(
                () => Switch(
                  value: controller.isDrawingMode.value,
                  onChanged: (value) {
                    if (value) {
                      controller.enterDrawingMode();
                    } else {
                      controller.exitDrawingMode();
                    }
                  },
                  activeColor: themeHelper.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  Container(
                    height: 28,
                    child: TabBar(
                      isScrollable: true,
                      indicatorColor: themeHelper.primaryColor,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.grey,
                      labelStyle: TextStyle(
                        fontSize: controller.isMobile.value ? 8 : 9,
                      ),
                      tabs: const [
                        Tab(text: 'Brush'),
                        Tab(text: 'Size'),
                        Tab(text: 'Color'),
                        Tab(text: 'Settings'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildBrushTypesTab(),
                        _buildBrushSizeTab(),
                        _buildBrushColorTab(),
                        _buildBrushSettingsTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrushTypesTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const Text(
            'Brush Types',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.5,
              children: [
                _buildBrushTypeButton(
                  'pen',
                  'Pen',
                  Icons.edit,
                  'Smooth & precise',
                ),
                _buildBrushTypeButton(
                  'marker',
                  'Marker',
                  Icons.brush,
                  'Bold & opaque',
                ),
                _buildBrushTypeButton(
                  'highlighter',
                  'Highlighter',
                  Icons.highlight,
                  'Transparent overlay',
                ),
                _buildBrushTypeButton(
                  'pencil',
                  'Pencil',
                  Icons.create,
                  'Soft & textured',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: themeHelper.primaryColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                const Text(
                  'Brush Preview',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomPaint(
                    size: const Size(double.infinity, 60),
                    painter: BrushPreviewPainter(
                      brushType: controller.selectedBrushType.value,
                      color: controller.drawingColor.value,
                      strokeWidth: controller.drawingStrokeWidth.value,
                      opacity: controller.brushOpacity.value,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrushTypeButton(
    String type,
    String name,
    IconData icon,
    String description,
  ) {
    final isSelected = controller.selectedBrushType.value == type;

    return GestureDetector(
      onTap: () => controller.setBrushType(type),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? themeHelper.primaryColor
              : themeHelper.primaryColor.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? themeHelper.primaryColor
                : Colors.grey.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: controller.isMobile.value ? 10 : 11,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              description,
              style: TextStyle(
                color: Colors.white70,
                fontSize: controller.isMobile.value ? 7 : 8,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrushSizeTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Obx(
            () => _buildEnhancedSliderTool(
              'Brush Size',
              Icons.brush,
              controller.drawingStrokeWidth.value,
              1.0,
              50.0,
              (value) => controller.setDrawingStrokeWidth(value),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Quick Sizes',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [2.0, 5.0, 10.0, 15.0, 25.0, 40.0].map((size) {
              return GestureDetector(
                onTap: () => controller.setDrawingStrokeWidth(size),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: themeHelper.primaryColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: size.clamp(4, 30),
                      height: size.clamp(4, 30),
                      decoration: BoxDecoration(
                        color: controller.drawingColor.value,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBrushColorTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const Text(
            'Color Palette',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: controller.isMobile.value ? 6 : 8,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            children: [
              Colors.black,
              Colors.white,
              Colors.red,
              Colors.pink,
              Colors.purple,
              Colors.deepPurple,
              Colors.indigo,
              Colors.blue,
              Colors.lightBlue,
              Colors.cyan,
              Colors.teal,
              Colors.green,
              Colors.lightGreen,
              Colors.lime,
              Colors.yellow,
              Colors.amber,
              Colors.orange,
              Colors.deepOrange,
              Colors.brown,
              Colors.grey,
            ].map((color) {
              return Obx(
                () => GestureDetector(
                  onTap: () => controller.setDrawingColor(color),
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      border: Border.all(
                        color: controller.drawingColor.value == color
                            ? themeHelper.primaryColor
                            : Colors.grey.withValues(alpha: 0.3),
                        width: controller.drawingColor.value == color ? 3 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: controller.drawingColor.value == color
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          )
                        : null,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBrushSettingsTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Obx(
            () => _buildEnhancedSliderTool(
              'Opacity',
              Icons.opacity,
              controller.brushOpacity.value,
              0.1,
              1.0,
              (value) => controller.setBrushOpacity(value),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Smoothing', style: TextStyle(color: Colors.white)),
              Obx(
                () => Switch(
                  value: controller.brushSmoothing.value,
                  onChanged: (value) => controller.toggleBrushSmoothing(),
                  activeColor: themeHelper.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.undoDrawingEnhanced,
                  icon: const Icon(Icons.undo, size: 16),
                  label: const Text('Undo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeHelper.primaryColor.withValues(
                      alpha: 0.2,
                    ),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.redoDrawingEnhanced,
                  icon: const Icon(Icons.redo, size: 16),
                  label: const Text('Redo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeHelper.primaryColor.withValues(
                      alpha: 0.2,
                    ),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: controller.clearAllDrawing,
              icon: const Icon(Icons.clear_all, size: 16),
              label: const Text('Clear All'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedBackgroundSlider(
    String label,
    IconData icon,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: themeHelper.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: themeHelper.primaryColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: themeHelper.primaryColor, size: 16),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: themeHelper.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  label.contains('Opacity')
                      ? '${(value * 100).round()}%'
                      : '${(value * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(Get.context!).copyWith(
              activeTrackColor: themeHelper.primaryColor,
              inactiveTrackColor: Colors.grey[700],
              thumbColor: themeHelper.primaryColor,
              overlayColor: themeHelper.primaryColor.withValues(alpha: 0.2),
              trackHeight: 4.0,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10.0),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: 50,
              onChanged: (newValue) {
                onChanged(newValue);

                // if (controller.isMobile.value) {
                //   HapticFeedback.selectionClick();
                // }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatternBackground() {
    return Positioned.fill(
      child: Obx(() {
        if (controller.patternType.value != 'none') {
          final opacity = controller.backgroundOpacity.value;
          final scale = controller.backgroundScale.value;

          return Opacity(
            opacity: opacity,
            child: CustomPaint(
              size: Size.infinite,
              painter: PatternPainter(
                controller.patternType.value,
                scale: scale,
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      }),
    );
  }

  Widget _buildFrameOverlay() {
    if (controller.frameType.value == 'None') return const SizedBox.shrink();

    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: AdvancedFramePainter(
            frameType: controller.frameType.value,
            frameColor: controller.frameColor.value,
            frameThickness: controller.frameThickness.value,
            frameOpacity: controller.frameOpacity.value,
            canvasSize: Size(
              controller.dynamicCanvasWidth.value,
              controller.dynamicCanvasHeight.value,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGalleryTool() {
    return Container(
      padding: EdgeInsets.all(controller.isMobile.value ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Photo Management',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Obx(
                () => Text(
                  '${controller.photos.length}/12 Photos',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await controller.addMorePhotos();

                      controller.filterLayoutsByPhotoCount();
                      controller.applySelectedLayout();
                    },
                    icon: const Icon(Icons.add_photo_alternate, size: 20),
                    label: const Text('Add More Photos'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeHelper.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const Text(
                  'Current Photos',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Obx(
                  () => controller.photos.isNotEmpty
                      ? Container(
                          height: controller.isMobile.value ? 200 : 400,
                          child: ReorderableListView.builder(
                            itemCount: controller.photos.length,
                            onReorder: (oldIndex, newIndex) {
                              if (oldIndex < newIndex) {
                                newIndex -= 1;
                              }
                              final item = controller.photos.removeAt(
                                oldIndex,
                              );
                              controller.photos.insert(newIndex, item);
                              controller.applySelectedLayout();
                              controller.showSuccessMessage(
                                'Photo position changed!',
                              );
                            },
                            itemBuilder: (context, index) {
                              final photo = controller.photos[index];
                              return Container(
                                key: ValueKey('photo_gallery_$index'),
                                margin: const EdgeInsets.only(bottom: 8),
                                child: Card(
                                  color: themeHelper.primaryColor.withValues(
                                    alpha: 0.2,
                                  ),
                                  child: ListTile(
                                    leading: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          6,
                                        ),
                                        border: Border.all(
                                          color: Colors.grey,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          5,
                                        ),
                                        child: Image.memory(
                                          photo.originalImageBytes,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      'Photo ${index + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Position: Row ${photo.gridRow + 1}, Col ${photo.gridCol + 1}',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 11,
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.refresh,
                                            color: Colors.blue,
                                            size: 18,
                                          ),
                                          onPressed: () async {
                                            await controller.replacePhoto(
                                              index,
                                            );
                                            controller.applySelectedLayout();
                                          },
                                          tooltip: 'Replace photo',
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            controller.deletePhoto(index);

                                            controller
                                                .filterLayoutsByPhotoCount();
                                            if (controller.photos.isNotEmpty) {
                                              controller.applySelectedLayout();
                                            }
                                          },
                                          tooltip: 'Remove photo',
                                        ),
                                        Icon(
                                          Icons.drag_handle,
                                          color: Colors.grey,
                                          size: 18,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      : Container(
                          padding: const EdgeInsets.all(20),
                          child: const Text(
                            'No photos in collage',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        controller.photos.shuffle();
                        controller.photos.refresh();
                        controller.applySelectedLayout();
                        controller.showSuccessMessage('Photos shuffled!');
                      },
                      icon: const Icon(Icons.shuffle, size: 16),
                      label: const Text('Shuffle'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeHelper.primaryColor.withValues(
                          alpha: 0.2,
                        ),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: controller.goBackToImageSelection,
                      icon: const Icon(Icons.arrow_back, size: 16),
                      label: const Text('Reselect'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLayoutTool() {
    return buildEnhancedLayoutTool(); // REPLACE entire method with this
  }

  Widget buildEnhancedLayoutTool() {
    return Container(
      padding: EdgeInsets.all(controller.isMobile.value ? 8 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // FIXED: Prevent overflow
        children: [
          Row(
            children: [
              const Text(
                'Smart Layouts',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Obx(
                () => controller.hasMultipleLayouts()
                    ? IconButton(
                        icon: Icon(
                          Icons.auto_fix_high,
                          color: themeHelper.primaryColor,
                          size: 20,
                        ),
                        onPressed: controller.cycleEnhancedLayouts,
                        tooltip: 'Auto Switch',
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          Obx(() {
            final layout = controller.currentEnhancedLayout.value;
            if (layout != null) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: themeHelper.primaryColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.grid_view, color: Colors.white, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '${layout.name} (${layout.imageCount} images)',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          const SizedBox(height: 8),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(
              () => controller.enhancedLayouts.isNotEmpty
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount =
                            controller.isMobile.value ? 4 : 6;

                        return GridView.builder(
                            shrinkWrap: true,
                            physics: const AlwaysScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 4,
                              mainAxisSpacing: 4,
                              childAspectRatio: 1.0,
                            ),
                            itemCount: controller.enhancedLayouts.length,
                            itemBuilder: (context, index) {
                              final layout = controller.enhancedLayouts[index];

                              // Wrap each item with Obx for reactive selection change detection
                              return Obx(() {
                                final isSelected = index ==
                                    controller.currentLayoutIndex.value;

                                return GestureDetector(
                                  onTap: () =>
                                      controller.selectEnhancedLayout(index),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(4),
                                      // No border here; painter handles border drawing
                                    ),
                                    child: Column(
                                      children: [
                                        Expanded(
                                          flex: 1,
                                          child: Container(
                                            margin: const EdgeInsets.all(16),
                                            child: CustomPaint(
                                              painter: LayoutPreviewPainter(
                                                layout,
                                                isSelected: isSelected,
                                              ),
                                              child: Container(),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              });
                            });
                      },
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.grid_view,
                            color: Colors.grey,
                            size: controller.isMobile.value ? 30 : 40,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            controller.photos.isEmpty
                                ? 'Add photos to see layouts'
                                : 'No layouts available',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBorderTool() {
    return Container(
      padding: EdgeInsets.all(controller.isMobile.value ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 10,
                decoration: BoxDecoration(
                  color: themeHelper.primaryColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Border',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(
                  Icons.info_outline,
                  color: Colors.grey,
                  size: 15,
                ),
                onPressed: () => _showNyotaSpacingInfo(),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              children: [
                _buildNyotaSpacingSection(),
                const SizedBox(height: 20),
                _buildNyotaBorderSection(),
                const SizedBox(height: 20),
                _buildNyotaPresetSection(),
                const SizedBox(height: 20),
                _buildNyotaResetSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNyotaSpacingSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeHelper.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.space_bar, color: themeHelper.primaryColor, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Spacing',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Obx(
                () => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: themeHelper.primaryColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    controller.getSpacingInfo(),
                    style: TextStyle(
                      color: themeHelper.primaryColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildNyotaSlider(
            'Inner',
            'Gap between photos',
            Icons.unfold_more,
            controller.innerSpacing,
            0.0,
            20.0,
            (value) => controller.updateInnerSpacing(value),
            'px',
          ),
          const SizedBox(height: 12),
          _buildNyotaSlider(
            'Outer',
            'Layout margin from edges',
            Icons.crop_free,
            controller.outerSpacing,
            0.0,
            50.0,
            (value) => controller.updateOuterSpacing(value),
            'px',
          ),
          const SizedBox(height: 12),
          _buildNyotaSlider(
            'Corner',
            'Photo corner roundness',
            Icons.rounded_corner,
            controller.cornerRadius,
            0.0,
            45.0,
            (value) => controller.updateCornerRadius(value),
            'px',
          ),
        ],
      ),
    );
  }

  Widget _buildNyotaBorderSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeHelper.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.border_outer,
                color: themeHelper.primaryColor,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'Border',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Obx(
                () => Switch(
                  value: controller.showBorder.value,
                  onChanged: (value) {
                    controller.toggleBorder();
                    // HapticFeedback.lightImpact();
                  },
                  activeColor: themeHelper.primaryColor,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          Obx(
            () => controller.showBorder.value
                ? Column(
                    children: [
                      const SizedBox(height: 16),
                      _buildNyotaSlider(
                        'Width',
                        'Border thickness',
                        Icons.line_weight,
                        controller.borderWidth,
                        1.0,
                        10.0,
                        (value) => controller.updateBorderWidth(value),
                        'px',
                      ),
                      const SizedBox(height: 16),
                      _buildNyotaColorPicker(),
                    ],
                  )
                : Container(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(
                          Icons.border_clear,
                          color: Colors.grey.withValues(alpha: 0.5),
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Enable border to customize',
                          style: TextStyle(
                            color: Colors.grey.withValues(alpha: 0.8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildNyotaPresetSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeHelper.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune, color: themeHelper.primaryColor, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Presets',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildNyotaPresetButton(
                'None',
                '0px',
                Icons.clear,
                () => controller.applyNyotaBorderPreset('None'),
              ),
              _buildNyotaPresetButton(
                'Tight',
                '2px',
                Icons.compress,
                () => controller.applyNyotaBorderPreset('Tight'),
              ),
              _buildNyotaPresetButton(
                'Normal',
                '4px',
                Icons.crop_square,
                () => controller.applyNyotaBorderPreset('Normal'),
              ),
              _buildNyotaPresetButton(
                'Loose',
                '8px',
                Icons.unfold_more,
                () => controller.applyNyotaBorderPreset('Loose'),
              ),
              _buildNyotaPresetButton(
                'Wide',
                '12px',
                Icons.open_in_full,
                () => controller.applyNyotaBorderPreset('Wide'),
              ),
              _buildNyotaPresetButton(
                'Framed',
                '+Border',
                Icons.crop_portrait,
                () => controller.applyNyotaBorderPreset('Framed'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNyotaResetSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeHelper.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.refresh, color: themeHelper.primaryColor, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Reset',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildNyotaResetButton(
                  'Inner',
                  controller.resetInnerSpacing,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildNyotaResetButton(
                  'Outer',
                  controller.resetOuterSpacing,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildNyotaResetButton(
                  'Corner',
                  controller.resetCornerRadius,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: controller.resetSpacing,
              icon: const Icon(Icons.restore, size: 18),
              label: const Text('Reset All Spacing'),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeHelper.primaryColor.withValues(
                  alpha: 0.2,
                ),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNyotaSlider(
    String label,
    String description,
    IconData icon,
    RxDouble value,
    double min,
    double max,
    Function(double) onChanged,
    String unit,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: themeHelper.primaryColor, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Obx(
              () => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: themeHelper.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${value.value.toStringAsFixed(0)}$unit',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: const TextStyle(color: Colors.grey, fontSize: 11),
        ),
        const SizedBox(height: 8),
        Obx(
          () => SliderTheme(
            data: SliderTheme.of(Get.context!).copyWith(
              activeTrackColor: themeHelper.primaryColor,
              inactiveTrackColor: themeHelper.primaryColor.withValues(
                alpha: 0.25,
              ),
              thumbColor: Colors.white,
              overlayColor: themeHelper.primaryColor.withValues(alpha: 0.2),
              trackHeight: 4.0,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8.0),
            ),
            child: Slider(
              value: value.value,
              min: min,
              max: max,
              divisions: (max - min).round(),
              onChanged: (newValue) {
                onChanged(newValue);
                // HapticFeedback.selectionClick();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNyotaColorPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Border Color',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => controller.buildColorPickerButton(
            label: 'Border Color',
            currentColor: controller.borderColor.value,
            context: 'border',
            isMobile: controller.isMobile.value,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Colors.white,
            Colors.black,
            themeHelper.primaryColor,
            Colors.red,
            Colors.blue,
            Colors.green,
            Colors.yellow,
            Colors.purple,
            Colors.pink,
            Colors.cyan,
          ].map((color) {
            return Obx(
              () => GestureDetector(
                onTap: () {
                  controller.updateBorderColor(color);
                  // HapticFeedback.lightImpact();
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: controller.borderColor.value == color
                          ? themeHelper.primaryColor
                          : Colors.grey.withValues(alpha: 0.3),
                      width: controller.borderColor.value == color ? 3 : 1,
                    ),
                    boxShadow: controller.borderColor.value == color
                        ? [
                            BoxShadow(
                              color: const Color(
                                0xFFFF6B35,
                              ).withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildNyotaPresetButton(
    String name,
    String value,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          onTap();
          // HapticFeedback.lightImpact();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: themeHelper.primaryColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: themeHelper.primaryColor, size: 16),
              const SizedBox(height: 4),
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                value,
                style: const TextStyle(color: Colors.grey, fontSize: 8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNyotaResetButton(String label, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: () {
        onTap();
        // HapticFeedback.lightImpact();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: themeHelper.primaryColor.withValues(alpha: 0.2),
        foregroundColor: Colors.white70,
        padding: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }

  void _showNyotaSpacingInfo() {
    Get.dialog(
      AlertDialog(
        backgroundColor: themeHelper.primaryColor.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.info, color: themeHelper.primaryColor),
            SizedBox(width: 8),
            Text('Spacing Guide', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '• Inner: Gap between photos (0-20px)\n'
              '• Outer: Layout margin from canvas edges (0-50px)\n'
              '• Corner: Photo corner roundness (0-30px)\n\n'
              'Layout structure remains unchanged.\n'
              'Only spacing values are adjusted.',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Got it',
              style: TextStyle(color: themeHelper.primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Background Color',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => controller.buildColorPickerButton(
            label: 'Background Color',
            currentColor: controller.backgroundColor.value,
            context: 'background',
            isMobile: controller.isMobile.value,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Quick Colors',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Colors.white,
            Colors.black,
            Colors.grey,
            Colors.red,
            Colors.blue,
            Colors.green,
            Colors.yellow,
            themeHelper.primaryColor,
            Colors.purple,
            Colors.pink,
            Colors.cyan,
            Colors.orange,
          ].map((color) {
            return GestureDetector(
              onTap: () {
                controller.setBackgroundColor(color);
              },
              child: Container(
                width: controller.isMobile.value ? 32 : 36,
                height: controller.isMobile.value ? 32 : 36,
                decoration: BoxDecoration(
                  color: color,
                  border: Border.all(
                    color: controller.backgroundColor.value == color
                        ? themeHelper.primaryColor
                        : Colors.grey,
                    width: controller.backgroundColor.value == color ? 3 : 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: controller.backgroundColor.value == color
                      ? [
                          BoxShadow(
                            color: const Color(
                              0xFFFF6B35,
                            ).withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCanvasTool() {
    return Container(
      padding: EdgeInsets.all(controller.isMobile.value ? 8 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Canvas & Aspect Ratio',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Obx(
                () => Row(
                  children: [
                    Text(
                      'Smart Reflow',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: controller.isMobile.value ? 9 : 10,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Switch(
                      value: controller.smartReflowEnabled.value,
                      onChanged: (value) =>
                          controller.smartReflowEnabled.value = value,
                      activeColor: themeHelper.primaryColor,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  Container(
                    height: 30,
                    child: TabBar(
                      indicatorColor: themeHelper.primaryColor,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.grey,
                      labelStyle: TextStyle(
                        fontSize: controller.isMobile.value ? 9 : 10,
                      ),
                      tabs: const [
                        Tab(text: 'Popular'),
                        Tab(text: 'Social'),
                        Tab(text: 'Custom'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildPopularRatiosTab(),
                        _buildSocialMediaRatiosTab(),
                        _buildCustomRatioTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularRatiosTab() {
    final popularRatios = AspectRatioDatabase.getPopularPresets();

    return Column(
      children: [
        Obx(
          () => Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: themeHelper.primaryColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: themeHelper.primaryColor, width: 1),
            ),
            child: Row(
              children: [
                Icon(
                  controller.currentAspectRatioPreset.value?.icon ??
                      Icons.crop_square,
                  color: controller.currentAspectRatioPreset.value?.color ??
                      themeHelper.primaryColor,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller
                                .currentAspectRatioPreset.value?.displayName ??
                            'Square',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${controller.dynamicCanvasWidth.value.round()} × ${controller.dynamicCanvasHeight.value.round()}px',
                        style: const TextStyle(color: Colors.grey, fontSize: 9),
                      ),
                    ],
                  ),
                ),
                Text(
                  controller.currentAspectRatioPreset.value?.ratioText ?? '1:1',
                  style: TextStyle(
                    color: themeHelper.primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: SingleChildScrollView(
            child: GridView.builder(
              shrinkWrap: true, // IMPORTANT: Allow grid to size itself
              physics:
                  const NeverScrollableScrollPhysics(), // Disable grid's own scrolling
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: controller.isMobile.value ? 2 : 3,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                childAspectRatio: 2.2,
              ),
              itemCount: popularRatios.length,
              itemBuilder: (context, index) {
                final preset = popularRatios[index];
                return _buildAspectRatioButton(preset);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialMediaRatiosTab() {
    final categories = [
      'Instagram',
      'YouTube',
      'TikTok',
      'WhatsApp',
      'Twitter',
      'Facebook',
    ];

    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final ratios = AspectRatioDatabase.getByCategory(category);

        if (ratios.isEmpty) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  category,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: controller.isMobile.value ? 11 : 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: controller.isMobile.value ? 35 : 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: ratios.length,
                  itemBuilder: (context, ratioIndex) {
                    final preset = ratios[ratioIndex];
                    return Container(
                      width: controller.isMobile.value ? 90 : 100,
                      margin: const EdgeInsets.only(right: 6),
                      child: _buildAspectRatioButton(preset, isCompact: true),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCustomRatioTab() {
    return Obx(
      () => SingleChildScrollView(
        child: Column(
          children: [
            const Text(
              'Quick Custom Ratios',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildQuickCustomRatio('2:3', 2, 3),
                _buildQuickCustomRatio('3:4', 3, 4),
                _buildQuickCustomRatio('4:3', 4, 3),
                _buildQuickCustomRatio('3:2', 3, 2),
                _buildQuickCustomRatio('21:9', 21, 9),
                _buildQuickCustomRatio('1:2', 1, 2),
                _buildQuickCustomRatio('5:4', 5, 4),
                _buildQuickCustomRatio('4:5', 4, 5),
                _buildQuickCustomRatio('7:5', 7, 5),
                _buildQuickCustomRatio('5:7', 5, 7),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: themeHelper.primaryColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Custom Ratio',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller.customWidthController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Width',
                            labelStyle: const TextStyle(color: Colors.grey),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(
                                color: themeHelper.primaryColor,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        ':',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: controller.customHeightController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Height',
                            labelStyle: const TextStyle(color: Colors.grey),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(
                                color: themeHelper.primaryColor,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.applyCustomRatio,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeHelper.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text('Apply Custom Ratio'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAspectRatioButton(
    AspectRatioPreset preset, {
    bool isCompact = false,
  }) {
    return Obx(() {
      final isSelected =
          controller.currentAspectRatioPreset.value?.id == preset.id;

      return GestureDetector(
        onTap: () => controller.applyAspectRatioPreset(preset),
        child: Container(
          padding: EdgeInsets.all(isCompact ? 6 : 8),
          decoration: BoxDecoration(
            color: isSelected
                ? preset.color.withValues(alpha: 0.2)
                : themeHelper.primaryColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected
                  ? preset.color
                  : Colors.grey.withValues(alpha: 0.3),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: isCompact
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      preset.icon,
                      color: isSelected ? preset.color : Colors.white,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        preset.displayName,
                        style: TextStyle(
                          color: isSelected ? preset.color : Colors.white,
                          fontSize: 8,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      preset.icon,
                      color: isSelected ? preset.color : Colors.white,
                      size: controller.isMobile.value ? 16 : 18,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      preset.displayName,
                      style: TextStyle(
                        color: isSelected ? preset.color : Colors.white,
                        fontSize: controller.isMobile.value ? 9 : 10,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      preset.ratioText,
                      style: TextStyle(
                        color: isSelected ? preset.color : Colors.grey,
                        fontSize: controller.isMobile.value ? 7 : 8,
                      ),
                    ),
                  ],
                ),
        ),
      );
    });
  }

  Widget _buildQuickCustomRatio(String label, double width, double height) {
    return GestureDetector(
      onTap: () {
        controller.customWidthController.text = width.toString();
        controller.customHeightController.text = height.toString();
        controller.applyCustomRatio();
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: controller.isMobile.value ? 8 : 10,
          vertical: controller.isMobile.value ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: themeHelper.primaryColor.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: controller.isMobile.value ? 9 : 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildTextActionRow() {
    return Container(
      height: 60,
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => controller.deactivateTextTool(),
            icon: const Icon(Icons.close, color: Colors.white, size: 24),
          ),
          const Spacer(),
          Obx(() => _buildActionButton(
                icon: Icons.keyboard,
                isActive: controller.activeTextAction.value == 'keyboard',
                onTap: () => controller.switchTextAction('keyboard'),
              )),
          const SizedBox(width: 16),
          Obx(() => _buildActionButton(
                icon: Icons.palette,
                isActive: controller.activeTextAction.value == 'palette',
                onTap: () => controller.switchTextAction('palette'),
              )),
          const SizedBox(width: 16),
          Obx(() => _buildActionButton(
                icon: Icons.text_fields,
                isActive: controller.activeTextAction.value == 'fonts',
                onTap: () => controller.switchTextAction('fonts'),
              )),
          const SizedBox(width: 16),
          Obx(() => _buildActionButton(
                icon: Icons.format_align_center,
                isActive: controller.activeTextAction.value == 'alignment',
                onTap: () => controller.switchTextAction('alignment'),
              )),
          const Spacer(),
          IconButton(
            onPressed: () => controller.deactivateTextTool(),
            icon: const Icon(Icons.check, color: Colors.white, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isActive
              ? Border.all(color: Colors.white.withOpacity(0.3))
              : null,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

// Keyboard Mode
  Widget _buildKeyboardMode() {
    return Container(
      height: 60,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: controller.textEditController,
              autofocus: true,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: const InputDecoration(
                hintText: 'Type your text...',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 15),
              ),
              onChanged: (text) => controller.updateTextContent(text),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }

// Color Palette Panel
  Widget _buildColorPalettePanel() {
    return Container(
      height: 350,
      color: Colors.black87,
      child: Column(
        children: [
          // Tab Row
          Container(
            height: 40,
            child: Row(
              children: ['TEXT', 'BORDER', 'SHADOW', 'GLOW', 'LABEL', 'OPACITY']
                  .map((tab) {
                return Obx(() {
                  final isActive = controller.textToolActiveTab.value == tab;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => controller.textToolActiveTab.value = tab,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color:
                                  isActive ? Colors.white : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Text(
                          tab,
                          style: TextStyle(
                            color: isActive ? Colors.white : Colors.grey,
                            fontSize: 11,
                            fontWeight:
                                isActive ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                });
              }).toList(),
            ),
          ),

          // Color Tools Row
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // Eyedropper
                GestureDetector(
                  onTap: controller.activateEyedropper,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.colorize, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),

                // Full Palette
                GestureDetector(
                  onTap: () => _showUniversalColorPicker(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Colors.red,
                          Colors.blue,
                          Colors.green,
                          Colors.yellow
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Color Swatches
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: _buildColorSwatches()),
                  ),
                ),
              ],
            ),
          ),

          // Tab Content
          Expanded(
            child: Obx(() => _buildTabContent()),
          ),
        ],
      ),
    );
  }

// Tab Content Switcher
  Widget _buildTabContent() {
    switch (controller.textToolActiveTab.value) {
      case 'TEXT':
        return _buildTextTab();
      case 'BORDER':
        return _buildBorderTab();
      case 'SHADOW':
        return _buildShadowTab();
      case 'GLOW':
        return _buildGlowTab();
      case 'LABEL':
        return _buildLabelTab();
      case 'OPACITY':
        return _buildOpacityTab();
      default:
        return _buildTextTab();
    }
  }

// TEXT TAB
  Widget _buildTextTab() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Background Styles',
            style: TextStyle(
                color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: controller.backgroundTextPairs.length,
              itemBuilder: (context, index) {
                return Obx(() {
                  final pair = controller.backgroundTextPairs[index];
                  final isSelected =
                      controller.selectedLabelStyle.value == index;

                  return GestureDetector(
                    onTap: () => controller.applyBackgroundTextPair(index),
                    child: Container(
                      width: 70,
                      height: 60,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: pair['background'],
                        borderRadius: BorderRadius.circular(8),
                        border: isSelected
                            ? Border.all(color: Colors.blue, width: 3)
                            : Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Aa',
                            style: TextStyle(
                              color: pair['text'],
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pair['label'],
                            style: TextStyle(
                              color: pair['text'],
                              fontSize: 8,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }

// BORDER TAB
  Widget _buildBorderTab() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Text('Border Width', style: TextStyle(color: Colors.white)),
              const Spacer(),
              Obx(() => Text('${controller.borderWidth.value.round()}px',
                  style: const TextStyle(color: Colors.white))),
            ],
          ),
          const SizedBox(height: 8),
          Obx(() => Slider(
                value: controller.borderWidth.value,
                min: 0,
                max: 20,
                onChanged: (value) {
                  controller.borderWidth.value = value;
                  controller.updateTextStyle(
                    hasOutline: value > 0,
                    outlineColor: controller.borderColor.value,
                  );
                },
              )),
        ],
      ),
    );
  }

// SHADOW TAB
  Widget _buildShadowTab() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildShadowSlider('Offset X', Icons.arrow_forward,
                controller.shadowOffsetX, -20, 20),
            _buildShadowSlider('Offset Y', Icons.arrow_downward,
                controller.shadowOffsetY, -20, 20),
            _buildShadowSlider(
                'Blur', Icons.blur_on, controller.shadowBlur, 0, 20),
            _buildShadowSlider(
                'Opacity', Icons.opacity, controller.shadowOpacity, 0, 1),
          ],
        ),
      ),
    );
  }

  Widget _buildShadowSlider(
      String label, IconData icon, RxDouble value, double min, double max) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white)),
            const Spacer(),
            Obx(() => Text(
                max == 1
                    ? '${(value.value * 100).round()}%'
                    : '${value.value.round()}px',
                style: const TextStyle(color: Colors.white))),
          ],
        ),
        Obx(() => Slider(
              value: value.value,
              min: min,
              max: max,
              onChanged: (newValue) {
                value.value = newValue;
                controller.updateTextStyle(
                  hasShadow: true,
                  shadowColor: controller.shadowColor.value,
                );
              },
            )),
        const SizedBox(height: 8),
      ],
    );
  }

// GLOW TAB
  Widget _buildGlowTab() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Glow Style', style: TextStyle(color: Colors.white)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Obx(() => GestureDetector(
                      onTap: () => controller.glowStyle.value = 1,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: controller.glowStyle.value == 1
                                ? Colors.white
                                : Colors.grey,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white,
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text('A',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 20)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text('Outer Glow',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 10)),
                          ],
                        ),
                      ),
                    )),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(() => GestureDetector(
                      onTap: () => controller.glowStyle.value = 2,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: controller.glowStyle.value == 2
                                ? Colors.white
                                : Colors.grey,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Center(
                                child: Text('A',
                                    style: TextStyle(
                                        color: Colors.black, fontSize: 20)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text('Inner Glow',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 10)),
                          ],
                        ),
                      ),
                    )),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              const Text('Intensity', style: TextStyle(color: Colors.white)),
              const Spacer(),
              Obx(() => Text('${controller.glowIntensity.value.round()}%',
                  style: const TextStyle(color: Colors.white))),
            ],
          ),
          Obx(() => Slider(
                value: controller.glowIntensity.value,
                min: 0,
                max: 100,
                onChanged: (value) => controller.glowIntensity.value = value,
              )),
        ],
      ),
    );
  }

// OPACITY TAB (Fixed - No Colors)
  Widget _buildOpacityTab() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.opacity, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              const Text('Text Opacity',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              const Spacer(),
              Obx(() => Text('${controller.textOpacity.value.round()}%',
                  style: const TextStyle(color: Colors.white))),
            ],
          ),
          const SizedBox(height: 20),

          // Opacity Preview
          Container(
            height: 60,
            width: double.infinity,
            decoration: BoxDecoration(
              color:
                  Colors.white.withOpacity(controller.textOpacity.value / 100),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: const Center(
              child: Text(
                'Sample Text',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Obx(() => Slider(
                value: controller.textOpacity.value,
                min: 0,
                max: 100,
                divisions: 100,
                onChanged: (value) {
                  controller.textOpacity.value = value;
                  final selectedIndex = controller.textItems
                      .indexWhere((item) => item.isSelected);
                  if (selectedIndex >= 0) {
                    controller.textItems.refresh();
                  }
                },
              )),
        ],
      ),
    );
  }

// LABEL TAB
  Widget _buildLabelTab() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Label Styles',
            style: TextStyle(
                color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => controller.selectedLabelStyle.value = index,
                  child: Container(
                    decoration: BoxDecoration(
                      color: _getLabelColor(index),
                      borderRadius:
                          BorderRadius.circular(_getLabelRadius(index)),
                      border: _getLabelBorder(index),
                    ),
                    child: const Center(
                      child: Text('Label',
                          style: TextStyle(color: Colors.white, fontSize: 10)),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

// FONTS PANEL
  Widget _buildFontsPanel() {
    return Container(
      height: 400,
      color: Colors.black87,
      child: Column(
        children: [
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('Font Families',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.favorite_border, color: Colors.white),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.download, color: Colors.white),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.settings, color: Colors.white),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: controller.getAvailableFontFamilies().length,
              itemBuilder: (context, index) {
                final font = controller.getAvailableFontFamilies()[index];
                return Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    title: Text(
                      font,
                      style: TextStyle(
                        fontFamily: font,
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      'The quick brown fox jumps',
                      style: TextStyle(
                        fontFamily: font,
                        color: Colors.grey[400],
                        fontSize: 14,
                      ),
                    ),
                    onTap: () {
                      controller.applyFontFamily(font);
                      controller.showSuccessMessage('Font applied: $font');
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

// TYPOGRAPHY PANEL (Complete with all features)
  Widget _buildTypographyPanel() {
    return Container(
      height: 450,
      color: Colors.black87,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Font Size Slider
            _buildStableSlider('Font Size', Icons.text_fields, 24, 8, 72,
                (value) {
              controller.applyFontSize(value);
            }),

            const SizedBox(height: 16),

            // Line Spacing Slider
            _buildStableSlider(
                'Line Spacing', Icons.format_line_spacing, 1.0, 0.5, 3.0,
                (value) {
              controller.lineSpacing.value = value;
              controller.applyTypographyChanges();
            }),

            const SizedBox(height: 16),

            // Letter Spacing Slider
            _buildStableSlider('Letter Spacing', Icons.space_bar, 0, -5, 5,
                (value) {
              controller.letterSpacing.value = value;
              controller.applyTypographyChanges();
            }),

            const SizedBox(height: 16),

            // Alignment Row
            Row(
              children: [
                _buildAlignmentButton(Icons.format_align_left, TextAlign.left),
                const SizedBox(width: 4),
                _buildAlignmentButton(
                    Icons.format_align_center, TextAlign.center),
                const SizedBox(width: 4),
                _buildAlignmentButton(
                    Icons.format_align_right, TextAlign.right),
              ],
            ),

            const SizedBox(height: 16),

            // Style Options Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              children: [
                // Bold
                Obx(() => _buildToggleButton(
                      Icons.format_bold,
                      controller.isBold.value,
                      'Bold',
                      () {
                        controller.isBold.value = !controller.isBold.value;
                        controller.applyTypographyChanges();
                      },
                    )),

                // Italic
                Obx(() => _buildToggleButton(
                      Icons.format_italic,
                      controller.isItalic.value,
                      'Italic',
                      () {
                        controller.isItalic.value = !controller.isItalic.value;
                        controller.applyTypographyChanges();
                      },
                    )),

                // Underline
                Obx(() => _buildToggleButton(
                      Icons.format_underlined,
                      controller.isUnderline.value,
                      'Underline',
                      () {
                        controller.isUnderline.value =
                            !controller.isUnderline.value;
                        controller.applyTypographyChanges();
                      },
                    )),

                // Uppercase
                Obx(() => _buildToggleButton(
                      Icons.text_fields,
                      controller.isUppercase.value,
                      'Uppercase',
                      () {
                        controller.isUppercase.value =
                            !controller.isUppercase.value;
                        controller.applyTypographyChanges();
                      },
                    )),
              ],
            ),

            const SizedBox(height: 16),

            // Text Bend Button
            Container(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showTextBendPanel,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Text Bend'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[800],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

// TEXT BEND PANEL
  void _showTextBendPanel() {
    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: Colors.black87,
      builder: (context) => Container(
        height: 300,
        child: Column(
          children: [
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('Text Bend',
                      style: TextStyle(color: Colors.white, fontSize: 18)),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.check, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Bend Options
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildBendOption('None', Icons.remove, 'None'),
                  _buildBendOption('Arc', Icons.architecture, 'Arc'),
                  _buildBendOption('Tilde', Icons.waves, 'Tilde'),
                  _buildBendOption('Heart', Icons.favorite, 'Heart'),
                ],
              ),
            ),

            // Intensity Slider (for Arc and Tilde)
            if (controller.textBendMode.value == 'Arc' ||
                controller.textBendMode.value == 'Tilde')
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text('Intensity',
                            style: TextStyle(color: Colors.white)),
                        const Spacer(),
                        Obx(() => Text(
                            '${controller.bendIntensity.value.round()}%',
                            style: const TextStyle(color: Colors.white))),
                      ],
                    ),
                    Obx(() => Slider(
                          value: controller.bendIntensity.value,
                          min: 0,
                          max: 100,
                          onChanged: (value) =>
                              controller.bendIntensity.value = value,
                        )),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBendOption(String mode, IconData icon, String bendType) {
    return Obx(() {
      final isSelected = controller.textBendMode.value == bendType;
      return GestureDetector(
        onTap: () => controller.applyTextBend(bendType),
        child: Container(
          width: 70,
          height: 90,
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue : Colors.grey[800],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(height: 4),
              Text(mode,
                  style: const TextStyle(color: Colors.white, fontSize: 10)),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildTextItemWithEnhancedControls(GridTextItem textItem, int index) {
    return Positioned(
      left: textItem.position.dx,
      top: textItem.position.dy,
      child: GestureDetector(
        onTap: () {
          if (controller.isTextToolActive.value) {
            if (textItem.isSelected && !textItem.showControls) {
              controller.toggleTextControls(index);
            } else if (!textItem.isSelected) {
              controller.selectTextItemEnhanced(index);
              controller.selectedTextItemIndex.value = index;
            }
          }
        },
        onDoubleTap: () {
          if (controller.isTextToolActive.value) {
            controller.switchTextAction('keyboard');
            controller.startInlineTextEdit(index);
          }
        },
        onScaleUpdate: (details) {
          // handle dragging (translation)
          if (details.focalPointDelta != Offset.zero) {
            controller.updateTextPositionFree(index, details.focalPointDelta);
          }
          // handle scaling
          if (details.scale != 1.0) {
            controller.handlePinchResize(index, details.scale);
          }
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _buildEnhancedTextWithBend(textItem),
            if (textItem.showControls && controller.isTextToolActive.value)
              ..._buildTextControllers(index),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedTextWithBend(GridTextItem textItem) {
    if (controller.textBendMode.value != 'None') {
      return CustomPaint(
        painter: CircularTextBendPainter(
          text: controller.isUppercase.value
              ? textItem.text.toUpperCase()
              : textItem.text,
          style: _buildTextStyle(textItem),
          bendMode: controller.textBendMode.value,
          intensity: controller.bendIntensity.value / 100,
          borderWidth: controller.borderWidth.value,
          borderColor: controller.borderColor.value,
          shadowOffset: Offset(
              controller.shadowOffsetX.value, controller.shadowOffsetY.value),
          shadowBlur: controller.shadowBlur.value,
          shadowColor: controller.shadowColor.value
              .withOpacity(controller.shadowOpacity.value),
          glowIntensity: controller.glowIntensity.value / 100,
          glowColor: controller.glowColor.value,
          glowStyle: controller.glowStyle.value,
          hasBackground: controller.selectedLabelStyle.value > 0,
          backgroundColor: textItem.backgroundColor,
        ),
        size: Size(300, 150),
      );
    }

    // Regular text without bend
    return _buildRegularTextDisplay(textItem);
  }

  Widget _buildRegularTextDisplay(GridTextItem textItem) {
    TextStyle baseStyle = _buildTextStyle(textItem);
    String displayText = controller.isUppercase.value
        ? textItem.text.toUpperCase()
        : textItem.text;

    Widget textWidget = Stack(
      children: [
        // Shadow Effect
        if (controller.shadowBlur.value > 0 ||
            controller.shadowOffsetX.value != 0 ||
            controller.shadowOffsetY.value != 0)
          Transform.translate(
            offset: Offset(
                controller.shadowOffsetX.value, controller.shadowOffsetY.value),
            child: Text(
              displayText,
              textAlign: textItem.alignment,
              style: baseStyle.copyWith(
                color: controller.shadowColor.value
                    .withOpacity(controller.shadowOpacity.value),
                shadows: [
                  Shadow(
                    blurRadius: controller.shadowBlur.value,
                    color: controller.shadowColor.value
                        .withOpacity(controller.shadowOpacity.value),
                  ),
                ],
              ),
            ),
          ),

        // Glow Effect
        if (controller.glowIntensity.value > 0)
          Text(
            displayText,
            textAlign: textItem.alignment,
            style: baseStyle.copyWith(shadows: _buildGlowShadows()),
          ),

        // Border Effect
        if (controller.borderWidth.value > 0)
          Text(
            displayText,
            textAlign: textItem.alignment,
            style: baseStyle.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = controller.borderWidth.value
                ..color = controller.borderColor.value,
            ),
          ),

        // Main Text
        Text(
          displayText,
          textAlign: textItem.alignment,
          style: baseStyle,
        ),
      ],
    );

    // Apply Background Label
    if (controller.selectedLabelStyle.value > 0) {
      textWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: textItem.backgroundColor.withOpacity(0.9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: textWidget,
      );
    }

    return textWidget;
  }

  TextStyle _buildTextStyle(GridTextItem textItem) {
    return TextStyle(
      fontSize: textItem.fontSize,
      fontFamily: textItem.fontFamily,
      fontWeight: textItem.fontWeight,
      color: textItem.color.withOpacity(controller.textOpacity.value / 100),
      letterSpacing: controller.letterSpacing.value,
      height: controller.lineSpacing.value,
      decoration:
          controller.isUnderline.value ? TextDecoration.underline : null,
      fontStyle:
          controller.isItalic.value ? FontStyle.italic : FontStyle.normal,
    );
  }

  List<Shadow> _buildGlowShadows() {
    final intensity = controller.glowIntensity.value / 100;
    final color = controller.glowColor.value.withOpacity(intensity);

    if (controller.glowStyle.value == 1) {
      return [
        Shadow(
            blurRadius: intensity * 10,
            color: color,
            offset: const Offset(0, 0)),
        Shadow(
            blurRadius: intensity * 15,
            color: color,
            offset: const Offset(0, 0)),
        Shadow(
            blurRadius: intensity * 20,
            color: color,
            offset: const Offset(0, 0)),
      ];
    } else {
      return [
        Shadow(
            blurRadius: intensity * 5,
            color: color,
            offset: const Offset(0, 0)),
      ];
    }
  }

// TEXT CONTROLLERS
  List<Widget> _buildTextControllers(int index) {
    return [
      // Delete Controller (Top-Left)
      Positioned(
        left: -12,
        top: -12,
        child: GestureDetector(
          onTap: () => controller.deleteTextWorking(index),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.close, color: Colors.white, size: 14),
          ),
        ),
      ),

      // Resize Controller (Bottom-Left)
      Positioned(
        left: -12,
        bottom: -12,
        child: GestureDetector(
          onPanUpdate: (details) {
            final delta = details.delta;
            final distance =
                math.sqrt(delta.dx * delta.dx + delta.dy * delta.dy);
            final scaleFactor = 1.0 + (distance * 0.005);
            controller.resizeTextWorking(index, scaleFactor);
          },
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child:
                const Icon(Icons.open_in_full, color: Colors.black, size: 14),
          ),
        ),
      ),

      // Edit Controller (Top-Right)
      Positioned(
        right: -12,
        top: -12,
        child: GestureDetector(
          onTap: () => _showEditMenu(index),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: themeHelper.primaryColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.more_horiz, color: Colors.white, size: 14),
          ),
        ),
      ),
    ];
  }

  void _showEditMenu(int index) {
    showDialog(
      context: Get.context!,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy, color: Colors.white),
              title: const Text('Copy', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                controller.duplicateTextItem(index);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.white),
              title: const Text('Edit', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                controller.switchTextAction('keyboard');
                controller.startInlineTextEdit(index);
              },
            ),
          ],
        ),
      ),
    );
  }

// COMPLETE TEXT TOOL OVERLAY SYSTEM
  Widget _buildCompleteTextToolOverlay() {
    return Obx(() {
      if (!controller.isTextToolActive.value) return const SizedBox.shrink();

      return Container(
        child: Column(
          children: [
            // Canvas Area
            Expanded(
              child: Stack(
                children: [
                  // Main Canvas
                  GestureDetector(
                    onTap: controller.handleCanvasTapWithCollapse,
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      child: _buildEnhancedGridCanvas(),
                    ),
                  ),

                  // Eyedropper Overlay
                  if (controller.isEyedropperActive.value)
                    GestureDetector(
                      onTapDown: (details) =>
                          controller.handleEyedropperTap(details.localPosition),
                      child: Container(
                        color: Colors.black26,
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.colorize,
                                  color: Colors.white, size: 50),
                              SizedBox(height: 16),
                              Text(
                                'Tap to pick color',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Tool Panels
            if (controller.activeTextAction.value == 'palette')
              _buildColorPalettePanel(),

            if (controller.activeTextAction.value == 'fonts')
              _buildFontsPanel(),

            if (controller.activeTextAction.value == 'alignment')
              _buildTypographyPanel(),

            if (controller.activeTextAction.value == 'keyboard')
              _buildKeyboardMode(),

            // Action Row (always visible)
            _buildTextActionRow(),
          ],
        ),
      );
    });
  }

// HELPER METHODS
  void _showUniversalColorPicker() async {
    final selectedColor = await showUniversalColorPicker(
      context: Get.context!,
      initialColor: Colors.white,
      title: 'Select Color',
      showRecentColors: true,
      showPalettes: true,
    );

    if (selectedColor != null) {
      controller.applyColorFromPalette(selectedColor);
    }
  }

  List<Widget> _buildColorSwatches() {
    final colors = [
      Colors.white,
      Colors.grey[300]!,
      Colors.grey[600]!,
      Colors.black,
      Colors.red,
      Colors.pink[300]!,
      Colors.purple,
      Colors.deepPurple,
      Colors.orange,
      Colors.amber,
      Colors.yellow,
      Colors.lime,
      Colors.green,
      Colors.teal,
      Colors.cyan,
      Colors.blue,
    ];

    return colors
        .map((color) => GestureDetector(
              onTap: () => controller.applyColorFromPalette(color),
              child: Container(
                width: 28,
                height: 28,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.3), width: 1),
                ),
              ),
            ))
        .toList();
  }

  Widget _buildStableSlider(String label, IconData icon, double currentValue,
      double min, double max, Function(double) onChanged) {
    return Obx(() {
      double actualValue = currentValue;
      if (label.contains('Font Size')) {
        final selectedIndex =
            controller.textItems.indexWhere((item) => item.isSelected);
        if (selectedIndex >= 0) {
          actualValue = controller.textItems[selectedIndex].fontSize;
        }
      } else if (label.contains('Line Spacing')) {
        actualValue = controller.lineSpacing.value;
      } else if (label.contains('Letter Spacing')) {
        actualValue = controller.letterSpacing.value;
      }

      return Column(
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${actualValue.toStringAsFixed(1)}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(Get.context!).copyWith(
              activeTrackColor: Colors.white,
              inactiveTrackColor: Colors.grey,
              thumbColor: Colors.white,
              trackHeight: 4.0,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            ),
            child: Slider(
              value: actualValue.clamp(min, max),
              min: min,
              max: max,
              divisions: ((max - min) * 10).round(),
              onChanged: onChanged,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildAlignmentButton(IconData icon, TextAlign alignment) {
    return Obx(() {
      final selectedIndex =
          controller.textItems.indexWhere((item) => item.isSelected);
      final isActive = selectedIndex >= 0 &&
          controller.textItems[selectedIndex].alignment == alignment;

      return Expanded(
        child: GestureDetector(
          onTap: () {
            controller.applyTextAlignment(alignment);
            // HapticFeedback.lightImpact();
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isActive ? Colors.blue : Colors.grey[800],
              borderRadius: BorderRadius.circular(6),
              border:
                  isActive ? Border.all(color: Colors.white, width: 1) : null,
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
        ),
      );
    });
  }

  Widget _buildToggleButton(
      IconData icon, bool isActive, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? Colors.blue : Colors.grey[800],
          borderRadius: BorderRadius.circular(8),
          border: isActive ? Border.all(color: Colors.white, width: 1) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Color _getLabelColor(int index) {
    if (index == 0) return Colors.transparent;
    if (index < 3) return Colors.white.withOpacity(0.3);
    if (index < 6) return Colors.grey[800]!;
    if (index < 9) return Colors.blue.withOpacity(0.3);
    return Colors.red.withOpacity(0.3);
  }

  double _getLabelRadius(int index) {
    switch (index % 3) {
      case 1:
        return 8.0;
      case 2:
        return 20.0;
      default:
        return 0.0;
    }
  }

  Border? _getLabelBorder(int index) {
    return index % 2 == 1 ? Border.all(color: Colors.white, width: 1) : null;
  }

  Widget _buildEyedropperOverlay() {
    return Obx(() {
      if (!controller.isEyedropperActive.value) return const SizedBox.shrink();

      return GestureDetector(
        onPanUpdate: (details) =>
            controller.handleEyedropperDrag(details.localPosition),
        onPanEnd: (details) => controller.finishEyedropper(),
        onTap: () => controller.finishEyedropper(),
        child: Container(
          color: Colors.black26,
          child: Stack(
            children: [
              const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.colorize, color: Colors.white, size: 50),
                    SizedBox(height: 16),
                    Text(
                      'Drag to pick color',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),

              // FIXED: Eyedropper cursor
              if (controller.isDraggingEyedropper.value)
                Positioned(
                  left: controller.eyedropperPosition.value.dx - 15,
                  top: controller.eyedropperPosition.value.dy - 15,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      color: controller.eyedropperPreviewColor.value ??
                          Colors.transparent,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildFullColorPicker() {
    return Container(
      height: Get.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => controller.showFullColorPicker.value = false,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => controller.showFullColorPicker.value = false,
                  icon: const Icon(Icons.check, color: Colors.white),
                ),
              ],
            ),
          ),

          // Color Picker Area
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.red,
                    Colors.yellow,
                    Colors.green,
                    Colors.cyan,
                    Colors.blue,
                    Colors.pink,
                    Colors.red,
                  ],
                ),
              ),
              child: GestureDetector(
                onTapDown: (details) {
                  final color = Color.fromRGBO(
                    (details.localPosition.dx % 255).toInt(),
                    (details.localPosition.dy % 255).toInt(),
                    ((details.localPosition.dx + details.localPosition.dy) %
                            255)
                        .toInt(),
                    1.0,
                  );
                  controller.applyColorToText(color);
                },
              ),
            ),
          ),

          // Hue Slider
          Container(
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.circle, color: Colors.white, size: 20),
                Expanded(
                  child: Container(
                    height: 30,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.red,
                          Colors.yellow,
                          Colors.green,
                          Colors.cyan,
                          Colors.blue,
                          Colors.pink,
                          Colors.red,
                        ],
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullColorPickerOverlay() {
    return Obx(() {
      if (!controller.showFullColorPicker.value) return const SizedBox.shrink();

      return Container(
        color: Colors.black54,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: _buildFullColorPicker(),
        ),
      );
    });
  }

  Widget _buildEnhancedSliderTool(
    String label,
    IconData icon,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: themeHelper.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: themeHelper.primaryColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: themeHelper.primaryColor, size: 16),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: controller.isMobile.value ? 12 : 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: themeHelper.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  value is double ? value.toStringAsFixed(1) : value.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(Get.context!).copyWith(
              activeTrackColor: themeHelper.primaryColor,
              inactiveTrackColor: Colors.grey[700],
              thumbColor: themeHelper.primaryColor,
              overlayColor: themeHelper.primaryColor.withValues(alpha: 0.2),
              trackHeight: 4.0,
              thumbShape: RoundSliderThumbShape(
                enabledThumbRadius: controller.isMobile.value ? 10.0 : 12.0,
              ),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: ((max - min) / (max > 50 ? 1 : 0.1)).round(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickerTool() {
    return Container(
      padding: EdgeInsets.all(controller.isMobile.value ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // FIX: Prevent unbounded height
        children: [
          Row(
            children: [
              const Text(
                'Stickers & Emojis',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(
                  controller.showStickerSearch.value
                      ? Icons.close
                      : Icons.search,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () {
                  controller.showStickerSearch.value =
                      !controller.showStickerSearch.value;
                  if (!controller.showStickerSearch.value) {
                    controller.stickerSearchController.clear();
                    controller.stickerSearchQuery.value = '';
                  }
                },
              ),
            ],
          ),
          Obx(
            () => controller.showStickerSearch.value
                ? Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: controller.stickerSearchController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search stickers, emojis...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.grey,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: themeHelper.primaryColor,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      onChanged: (value) =>
                          controller.stickerSearchQuery.value = value,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Flexible(
            fit: FlexFit.loose, // FIX: Allow flexible sizing
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: controller.isMobile.value
                    ? 400
                    : 500, // FIX: Set max height
              ),
              child: DefaultTabController(
                length: StickerCategory.values.length,
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min, // FIX: Prevent unbounded height
                  children: [
                    Container(
                      height: 35,
                      child: TabBar(
                        isScrollable: true,
                        indicatorColor: themeHelper.primaryColor,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.grey,
                        labelStyle: TextStyle(
                          fontSize: controller.isMobile.value ? 9 : 10,
                        ),
                        tabs: StickerCategory.values.map((category) {
                          return Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(_getCategoryIcon(category), size: 14),
                                const SizedBox(width: 4),
                                Text(_getCategoryName(category)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Flexible(
                      fit: FlexFit.loose, // FIX: Allow flexible sizing
                      child: TabBarView(
                        children: StickerCategory.values.map((category) {
                          return _buildEnhancedStickerGrid(category);
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedStickerGrid(StickerCategory category) {
    return Obx(() {
      final stickers = controller.getStickersByCategory(category);

      if (stickers.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off,
                color: Colors.grey,
                size: controller.isMobile.value ? 40 : 50,
              ),
              const SizedBox(height: 8),
              Text(
                controller.stickerSearchQuery.value.isNotEmpty
                    ? 'No stickers found for "${controller.stickerSearchQuery.value}"'
                    : 'No stickers in this category',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: controller.isMobile.value ? 12 : 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }

      return GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _getStickerGridColumns(),
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
          childAspectRatio: 1.0,
        ),
        itemCount: stickers.length,
        itemBuilder: (context, index) {
          final sticker = stickers[index];
          return _buildEnhancedStickerItem(sticker);
        },
      );
    });
  }

  Widget _buildEnhancedStickerItem(StickerItem sticker) {
    return GestureDetector(
      onTap: () => _addEnhancedSticker(sticker),
      onLongPress: () => _showStickerPreview(sticker),
      child: Container(
        decoration: BoxDecoration(
          color: themeHelper.primaryColor.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.grey.withValues(alpha: 0.3),
            width: 0.5,
          ),
        ),
        child: Stack(
          children: [
            Center(child: _buildStickerContent(sticker)),
            if (sticker.isPremium)
              Positioned(
                top: 2,
                right: 2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: themeHelper.primaryColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.star, color: Colors.white, size: 8),
                ),
              ),
            if (sticker.isAnimated)
              Positioned(
                bottom: 2,
                left: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'GIF',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: controller.isMobile.value ? 6 : 7,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _addEnhancedSticker(StickerItem sticker) {
    try {
      controller.addStickerToCanvas(sticker);

      // if (controller.isMobile.value) {
      //   HapticFeedback.lightImpact();
      // }
    } catch (e) {
      print('Error adding enhanced sticker: $e');
      controller.showErrorMessage('Failed to add ${sticker.name}');
    }
  }

  void _showStickerPreview(StickerItem sticker) {
    Get.dialog(
      AlertDialog(
        backgroundColor: themeHelper.primaryColor.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            _buildStickerContent(sticker),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sticker.name,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  if (sticker.tags.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      children: sticker.tags
                          .take(3)
                          .map(
                            (tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFFF6B35,
                                ).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '#$tag',
                                style: TextStyle(
                                  color: themeHelper.primaryColor,
                                  fontSize: 8,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sticker.isPremium)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: themeHelper.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.star, color: themeHelper.primaryColor, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Premium Sticker',
                      style: TextStyle(
                        color: themeHelper.primaryColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'Category: ${_getCategoryName(sticker.category)}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _addEnhancedSticker(sticker);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: themeHelper.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add to Canvas'),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(StickerCategory category) {
    switch (category) {
      case StickerCategory.emojis:
        return Icons.emoji_emotions;

      case StickerCategory.quotes:
        return Icons.format_quote;

      case StickerCategory.reactions:
        return Icons.sentiment_very_satisfied;

      case StickerCategory.memes:
        return Icons
            .sticky_note_2; // Placeholder icon, replace with actual meme icon if available

      case StickerCategory.motivation:
        return Icons.lightbulb;
    }
  }

  String _getCategoryName(StickerCategory category) {
    switch (category) {
      case StickerCategory.emojis:
        return 'Emojis';

      case StickerCategory.quotes:
        return 'Quotes';

      case StickerCategory.reactions:
        return 'Reactions';

      case StickerCategory.memes:
        return 'Memes';

      case StickerCategory.motivation:
        return 'Motivation';
    }
  }

  int _getStickerGridColumns() {
    if (controller.isMobile.value) {
      return controller.showStickerSearch.value ? 4 : 5;
    } else {
      return controller.showStickerSearch.value ? 6 : 8;
    }
  }

  Widget _buildEnhancedFilterTool() {
    return Container(
      padding: EdgeInsets.only(top: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilterFeatureBar(),
          _buildFilterIntensitySlider(),
          Expanded(child: _buildFilterList()),
        ],
      ),
    );
  }

  Widget _buildFilterFeatureBar() {
    final features = [
      'Feature',
      'Lunar',
      'Moss',
      'Barn',
      'Skin',
      'Moody',
      'Cream',
      'Amber',
      'Duo',
      'Fresh',
      'Film',
      'Plum',
      'Spot',
      'Cosy',
      'Neon',
      'Cinema',
    ];

    return Container(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: features.length,
        itemBuilder: (context, index) {
          final feature = features[index];

          return Obx(() {
            final isSelected =
                controller.selectedFilterFeature.value == feature;

            return GestureDetector(
              onTap: () {
                controller.selectFilterFeature(feature);

                controller.filterIntensityValue.value = 100.0;
              },
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? themeHelper.primaryColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? themeHelper.primaryColor
                        : themeHelper.primaryColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  feature,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildFilterIntensitySlider() {
    return Obx(() {
      final isGlobalMode = controller.selectedPhotoIndex.value < 0;
      final currentFilter = isGlobalMode
          ? controller.globalFilter.value
          : controller.getPhotoFilter(controller.selectedPhotoIndex.value);

      if (currentFilter == 'None' || currentFilter == 'ORIGINAL') {
        return const SizedBox(height: 20); // Placeholder space
      }

      final currentIntensity = isGlobalMode
          ? controller.globalFilterIntensity.value * 100
          : controller.getPhotoFilterIntensity(
                controller.selectedPhotoIndex.value,
              ) *
              100;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Text(
              '${currentIntensity.round()}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(Get.context!).copyWith(
                  activeTrackColor: themeHelper.primaryColor,
                  inactiveTrackColor: Colors.white.withOpacity(0.3),
                  thumbColor: themeHelper.primaryColor,
                  overlayColor: Colors.white.withOpacity(0.2),
                  trackHeight: 2.0,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 8.0,
                  ),
                ),
                child: Slider(
                  value: controller.filterIntensityValue.value,
                  min: 0.0,
                  max: 200.0,
                  onChanged: (value) {
                    controller.updateFilterIntensity(value);
                  },
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFilterList() {
    return Obx(() {
      final selectedFeature = controller.selectedFilterFeature.value;
      final filters = controller.filterFeatures[selectedFeature] ?? [];

      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: filters.length,
              itemBuilder: (context, index) {
                final filterName = filters[index];

                return _buildFilterThumbnail(filterName);
              },
            ),
          ),
          const SizedBox(height: 8),
          _buildFilterProgressIndicator(filters.length),
        ],
      );
    });
  }

  Widget _buildFilterThumbnail(String filterName) {
    return Obx(() {
      final isGlobalMode = controller.selectedPhotoIndex.value < 0;
      final currentFilter = isGlobalMode
          ? controller.globalFilter.value
          : controller.getPhotoFilter(controller.selectedPhotoIndex.value);
      final isSelected = currentFilter == filterName ||
          (filterName == 'ORIGINAL' &&
              (currentFilter == 'None' || currentFilter == 'ORIGINAL'));

      return GestureDetector(
        onTap: () {
          print('🎨 Filter tapped: $filterName');

          final actualFilterName =
              filterName == 'ORIGINAL' ? 'None' : filterName;
          controller.applyEnhancedFilter(actualFilterName);

          if (filterName != 'ORIGINAL') {
            controller.filterIntensityValue.value = 100.0;
          }
        },
        child: Container(
          width: 90,
          margin: const EdgeInsets.only(right: 12),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.transparent,
                      width: 3,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildFilterPreview(filterName, isGlobalMode),
                      if (filterName == 'ORIGINAL')
                        Container(
                          color: Colors.black.withOpacity(0.3),
                          child: const Center(
                            child: Icon(
                              Icons.block,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        ),
                      if (isSelected)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.black,
                              size: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                filterName,
                style: TextStyle(
                  color: isSelected ? themeHelper.primaryColor : Colors.grey,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildFilterPreview(String filterName, bool isGlobalMode) {
    if (controller.photos.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          gradient: controller.getFilterGradient(filterName),
        ),
        child: Icon(
          controller.getFilterIcon(filterName),
          color: Colors.white.withOpacity(0.7),
          size: 30,
        ),
      );
    }

    final imageBytes = isGlobalMode
        ? controller.photos.first.originalImageBytes
        : controller
            .photos[controller.selectedPhotoIndex.value >= 0
                ? controller.selectedPhotoIndex.value
                : 0]
            .originalImageBytes;

    if (filterName == 'ORIGINAL') {
      return Image.memory(imageBytes, fit: BoxFit.cover);
    }

    return ColorFiltered(
      colorFilter: ColorFilter.matrix(
        controller.getEnhancedFilterMatrix(filterName, 1.0),
      ),
      child: Image.memory(imageBytes, fit: BoxFit.cover),
    );
  }

  Widget _buildFilterProgressIndicator(int totalFilters) {
    return Container(
      height: 4,
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: 0.7, // This could be dynamic based on scroll position
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTool() {
    return _buildEnhancedFilterTool();
  }

  Widget buildAutoPositioningControls() {
    return Obx(() {
      final controller = Get.find<NyotaGridController>();

      return Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF2a2a2a), const Color(0xFF1a1a1a)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFFF6B35).withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6B35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.center_focus_strong,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Auto-Positioning',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Switch(
                  value: controller.autoPositionEnabled.value,
                  onChanged: (value) {
                    controller.toggleAutoPositioning(value);
                  },
                  activeColor: const Color(0xFFFF6B35),
                  activeTrackColor: const Color(0xFFFF6B35).withOpacity(0.3),
                  inactiveThumbColor: Colors.grey,
                  inactiveTrackColor: Colors.grey.withOpacity(0.3),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Automatically positions the most attractive photo in the center of your collage using advanced AI analysis.',
              style: TextStyle(
                color: Colors.grey[300],
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            if (controller.mostAttractivePhotoIndex.value != -1) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFF6B35).withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.analytics,
                          color: Color(0xFFFF6B35),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Analysis Results',
                          style: TextStyle(
                            color: Color(0xFFFF6B35),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      controller.getEnhancedAttractivenessAnalysis(),
                      style: TextStyle(color: Colors.grey[300], fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: controller.photos.isEmpty
                        ? null
                        : () => controller.manuallyTriggerAutoPositioning(),
                    icon: const Icon(Icons.search, size: 16),
                    label: const Text('Analyze Now'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B35),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      disabledBackgroundColor: Colors.grey[700],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                if (kDebugMode) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: controller.photos.isEmpty
                          ? null
                          : () => controller.testAutoPositioningAlgorithms(),
                      icon: const Icon(Icons.bug_report, size: 16),
                      label: const Text('Test'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (controller.autoPositionEnabled.value &&
                controller.mostAttractivePhotoIndex.value != -1) ...[
              const SizedBox(height: 16),
              _buildAnalysisMetrics(controller),
            ],
            if (controller.autoPositionEnabled.value) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2a2a2a),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.lightbulb,
                          color: Colors.yellow,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Tips for Better Results',
                          style: TextStyle(
                            color: Colors.yellow,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Works best with odd numbers of photos (3, 5, 7, 9)\n'
                      '• Prefers photos with faces or people\n'
                      '• Favors well-lit, colorful images\n'
                      '• Considers composition and image quality',
                      style: TextStyle(
                        color: Colors.grey[300],
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildAnalysisMetrics(NyotaGridController controller) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart, color: Color(0xFFFF6B35), size: 16),
              const SizedBox(width: 8),
              const Text(
                'Analysis Breakdown',
                style: TextStyle(
                  color: Color(0xFFFF6B35),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildScoreBar('Face Detection', 0.85, Icons.face),
          _buildScoreBar('Color Vibrancy', 0.72, Icons.palette),
          _buildScoreBar('Composition', 0.68, Icons.photo_camera),
          _buildScoreBar('Brightness', 0.91, Icons.brightness_6),
          _buildScoreBar('Contrast', 0.76, Icons.contrast),
          _buildScoreBar('Sharpness', 0.83, Icons.tune),
        ],
      ),
    );
  }

  Widget _buildScoreBar(String label, double score, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey[400]),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[300], fontSize: 11),
            ),
          ),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(3),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: score,
                child: Container(
                  decoration: BoxDecoration(
                    color: _getScoreColor(score),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${(score * 100).round()}%',
            style: TextStyle(
              color: _getScoreColor(score),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 0.8) return Colors.green;
    if (score >= 0.6) return const Color(0xFFFF6B35);
    if (score >= 0.4) return Colors.yellow;
    return Colors.red;
  }

  Widget buildPhotoAnalysisOverlay(int photoIndex) {
    return Obx(() {
      final controller = Get.find<NyotaGridController>();

      if (!controller.autoPositionEnabled.value ||
          photoIndex >= controller.photos.length) {
        return const SizedBox.shrink();
      }

      final isSelected =
          controller.mostAttractivePhotoIndex.value == photoIndex;

      return Positioned(
        top: 4,
        right: 4,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFFF6B35)
                : Colors.black.withOpacity(0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.white : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? Icons.star : Icons.analytics,
                size: 12,
                color: Colors.white,
              ),
              const SizedBox(width: 4),
              Text(
                isSelected ? 'CENTER' : '${photoIndex + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget buildLayoutToolsWithAutoPositioning() {
    return Column(
      children: [
        buildLayoutSelector(),
        const SizedBox(height: 16),
        buildAutoPositioningControls(),
        const SizedBox(height: 16),
        buildOtherLayoutTools(),
      ],
    );
  }

  Widget buildLayoutSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: const Text(
        'Layout Selection',
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget buildOtherLayoutTools() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: const Text(
        'Other Layout Tools',
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildSmartPositioningSidebarCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            themeHelper.primaryColor,
            themeHelper.getLighterShade(themeHelper.primaryColor),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: themeHelper.primaryColor.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_fix_high, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'SMART AI CENTERING',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              Obx(
                () => Switch(
                  value: controller.autoPositionEnabled.value,
                  onChanged: controller.toggleAutoPositioning,
                  activeColor: Colors.white,
                  activeTrackColor: Colors.white30,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'AI automatically analyzes and centers your most attractive photo in every layout',
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 12),
          Obx(
            () => controller.mostAttractivePhotoIndex.value != -1
                ? Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.analytics,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            controller.getAttractivenessAnalysis(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: controller.manuallyPositionMostAttractivePhoto,
              icon: const Icon(Icons.center_focus_strong, size: 16),
              label: const Text(
                'Center Best Photo',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: themeHelper.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool get isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.linux);

  bool get isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool get isTablet => !kIsWeb && _isTabletDevice();

  bool _isTabletDevice() {
    final data = MediaQuery.of(context);
    return data.size.shortestSide > 600;
  }

  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  bool get isSmallScreen => screenWidth < 600;
  bool get isMediumScreen => screenWidth >= 600 && screenWidth < 1200;
  bool get isLargeScreen => screenWidth >= 1200;
}
