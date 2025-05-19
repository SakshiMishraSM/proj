// editor_service.dart
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/image_constant.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/presentation/image_edit/ReorderWidget.dart';
import 'package:nyota_user/presentation/image_edit/image_edit_logic.dart';
import 'package:nyota_user/presentation/image_edit/services/background_removal_service.dart';
import 'package:nyota_user/presentation/image_edit/services/image_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/pro_image_editor.dart';

import 'customFonts.dart';

/// Service class for handling the Pro Image Editor operations
class EditorService {
  final Logger logger = Logger();
  final ImageService imageService;
  final BackgroundRemovalService backgroundRemovalService = BackgroundRemovalService();
  final ThemeHelper themeHelper = ThemeHelper();

  EditorService({required this.imageService});

  /// Opens the image editor with the specified file
  Future<File?> openImageEditor(
      File imageFile,
      ImportStateHistory? templateHistory,
      Function(Uint8List) onImageEditingComplete) async {
    try {
      // Create a completer to handle the result
      final completer = Completer<File?>();

      // Track whether the checkmark has been clicked
      bool hasCompletedEditing = false;

      // Store the editor state reference
      ProImageEditorState? editorRef;
      String? jsonString;

      await Get.to<void>(
            () => PopScope(
          canPop: true,
          onPopInvokedWithResult: (didPop, result) {
            // If editor is closed without clicking the checkmark, complete with null
            if (!hasCompletedEditing && !completer.isCompleted) {
              completer.complete(null);
            }
          },
          child: ProImageEditor.file(
            imageFile,
            configs: ProImageEditorConfigs(
              stateHistory: StateHistoryConfigs(
                // Use template history data if available
                initStateHistory: templateHistory,
              ),
              layerInteraction: const LayerInteractionConfigs(
                selectable: LayerInteractionSelectable.enabled,
                initialSelected: true,
                icons: LayerInteractionIcons(
                  remove: Icons.clear,
                  edit: Icons.edit_outlined,
                  rotateScale: Icons.sync,
                ),
                style: LayerInteractionStyle(
                  buttonRadius: 10,
                  strokeWidth: 1.2,
                  borderElementWidth: 7,
                  borderElementSpace: 5,
                  borderColor: Colors.blue,
                  removeCursor: SystemMouseCursors.click,
                  rotateScaleCursor: SystemMouseCursors.click,
                  editCursor: SystemMouseCursors.click,
                  hoverCursor: SystemMouseCursors.move,
                  borderStyle: LayerInteractionBorderStyle.solid,
                  showTooltips: true,
                ),
              ),
              i18n: const I18n(
                layerInteraction: I18nLayerInteraction(
                  remove: 'Remove',
                  edit: 'Edit',
                  rotateScale: 'Rotate and Scale',
                ),
              ),
              mainEditor: MainEditorConfigs(
                enableZoom: true,
                widgets: MainEditorWidgets(
                  appBar: (editor, rebuildStream) => ReactiveAppbar(
                    stream: rebuildStream,
                    builder: (_) {
                      // Store reference to the editor
                      editorRef = editor;

                      return AppBar(
                        backgroundColor: themeHelper.gradientStartColor,
                        leading: IconButton(
                          icon: Icon(Icons.arrow_back,
                              color: themeHelper.primaryColor),
                          onPressed: () => Get.back(),
                        ),
                        actions: [
                          // Undo Button
                          IconButton(
                            icon: Icon(Icons.undo,
                                color: editor.canUndo
                                    ? themeHelper.primaryColor
                                    : Colors.grey),
                            onPressed:
                            editor.canUndo ? editor.undoAction : null,
                          ),
                          // Redo Button
                          IconButton(
                            icon: Icon(Icons.redo,
                                color: editor.canRedo
                                    ? themeHelper.primaryColor
                                    : Colors.grey),
                            onPressed:
                            editor.canRedo ? editor.redoAction : null,
                          ),
                          // Save Button
                          IconButton(
                            icon: Icon(Icons.check,
                                color: themeHelper.primaryColor),
                            onPressed: () async {
                              hasCompletedEditing = true;

                              // Complete the editing to trigger the onImageEditingComplete callback
                              editor.doneEditing();

                              // Export the state history for JSON
                              final exportState =
                              await editor.exportStateHistory(
                                configs: const ExportEditorConfigs(
                                  historySpan: ExportHistorySpan.all,
                                  exportPaint: true,
                                  exportText: true,
                                  exportCropRotate: true,
                                  exportFilter: true,
                                  exportTuneAdjustments: true,
                                  exportEmoji: true,
                                  exportBlur: true,
                                  exportWidgets: true,
                                  enableMinify: true,
                                ),
                              );

                              // Convert the exported state to JSON
                              jsonString = await exportState.toJson();
                              logger.d("JSON String: $jsonString");

                              // Store the JSON string to a local file and get the file path
                              if (jsonString != null) {
                                final jsonPath = await imageService
                                    .saveJsonToLocalStorage(jsonString!);

                                // Try to save to drafts if we have a path
                                if (jsonPath.isNotEmpty) {
                                  try {
                                    final logicController =
                                    Get.find<ImageEditLogic>();
                                    await Future.delayed(
                                        const Duration(milliseconds: 1000));
                                    await logicController
                                        .saveToDrafts(jsonString!);
                                  } catch (e) {
                                    logger.e('Error saving to draft: $e');
                                  }
                                }
                              }

                              // Wait a moment for the onImageEditingComplete callback to complete
                              await Future.delayed(
                                  const Duration(milliseconds: 800));

                              // Return to previous screen
                              Get.back();
                            },
                          ),

                          // WhatsApp share button
                          IconButton(
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(),
                            icon: Image.asset(
                              ImageConstant.whatsappLogo,
                              width: 24,
                              height: 24,
                            ),
                            onPressed: () async {
                              // Export JSON state before closing
                              final exportState =
                              await editor.exportStateHistory(
                                configs: const ExportEditorConfigs(
                                  historySpan: ExportHistorySpan.all,
                                  exportPaint: true,
                                  exportText: true,
                                  exportCropRotate: true,
                                  exportFilter: true,
                                  exportTuneAdjustments: true,
                                  exportEmoji: true,
                                  exportBlur: true,
                                  exportWidgets: true,
                                  enableMinify: true,
                                ),
                              );
                              jsonString = await exportState.toJson();

                              // Complete editing to get the image
                              editor.doneEditing();

                              // Close editor after getting the image
                              await Future.delayed(
                                  const Duration(milliseconds: 800));
                              Get.back();

                              // Find controller and call share method
                              try {
                                final logicController =
                                Get.find<ImageEditLogic>();
                                await Future.delayed(
                                    const Duration(milliseconds: 300));
                                logicController
                                    .shareToSpecificPlatform('whatsapp');
                              } catch (e) {
                                logger.e('Error finding controller: $e');
                              }
                            },
                          ),

                          // Facebook share button
                          IconButton(
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(),
                            icon: Image.asset(
                              ImageConstant.facebookLogo,
                              width: 24,
                              height: 24,
                            ),
                            onPressed: () async {
                              // Export JSON state before closing
                              final exportState =
                              await editor.exportStateHistory(
                                configs: const ExportEditorConfigs(
                                  historySpan: ExportHistorySpan.all,
                                  exportPaint: true,
                                  exportText: true,
                                  exportCropRotate: true,
                                  exportFilter: true,
                                  exportTuneAdjustments: true,
                                  exportEmoji: true,
                                  exportBlur: true,
                                  exportWidgets: true,
                                  enableMinify: true,
                                ),
                              );
                              jsonString = await exportState.toJson();

                              // Complete editing to get the image
                              editor.doneEditing();

                              // Close editor after getting the image
                              await Future.delayed(
                                  const Duration(milliseconds: 800));
                              Get.back();

                              // Find controller and call share method
                              try {
                                final logicController =
                                Get.find<ImageEditLogic>();
                                await Future.delayed(
                                    const Duration(milliseconds: 300));
                                logicController
                                    .shareToSpecificPlatform('facebook');
                              } catch (e) {
                                logger.e('Error finding controller: $e');
                              }
                            },
                          ),

                          // General Share Icon
                          IconButton(
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(),
                            icon: Image.asset(
                              ImageConstant.shareLogo,
                              width: 24,
                              height: 24,
                            ),
                            onPressed: () async {
                              // Export JSON state before closing
                              final exportState =
                              await editor.exportStateHistory(
                                configs: const ExportEditorConfigs(
                                  historySpan: ExportHistorySpan.all,
                                  exportPaint: true,
                                  exportText: true,
                                  exportCropRotate: true,
                                  exportFilter: true,
                                  exportTuneAdjustments: true,
                                  exportEmoji: true,
                                  exportBlur: true,
                                  exportWidgets: true,
                                  enableMinify: true,
                                ),
                              );
                              jsonString = await exportState.toJson();

                              // Complete editing to get the image
                              editor.doneEditing();

                              // Close editor after getting the image
                              await Future.delayed(
                                  const Duration(milliseconds: 800));
                              Get.back();

                              // Find controller and call share method
                              try {
                                final logicController =
                                Get.find<ImageEditLogic>();
                                await Future.delayed(
                                    const Duration(milliseconds: 300));
                                logicController.shareImage();
                              } catch (e) {
                                logger.e('Error finding controller: $e');
                              }
                            },
                          ),

                          // Download Icon
                          IconButton(
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(),
                            icon: Image.asset(
                              ImageConstant.downloadLogo,
                              width: 24,
                              height: 24,
                            ),
                            onPressed: () async {
                              // Export JSON state before closing
                              final exportState =
                              await editor.exportStateHistory(
                                configs: const ExportEditorConfigs(
                                  historySpan: ExportHistorySpan.all,
                                  exportPaint: true,
                                  exportText: true,
                                  exportCropRotate: true,
                                  exportFilter: true,
                                  exportTuneAdjustments: true,
                                  exportEmoji: true,
                                  exportBlur: true,
                                  exportWidgets: true,
                                  enableMinify: true,
                                ),
                              );
                              jsonString = await exportState.toJson();

                              // Complete editing to get the image
                              editor.doneEditing();

                              // Close editor after getting the image
                              await Future.delayed(
                                  const Duration(milliseconds: 800));
                              Get.back();

                              // Find controller and call download method
                              try {
                                final logicController =
                                Get.find<ImageEditLogic>();
                                await Future.delayed(
                                    const Duration(milliseconds: 300));
                                logicController.downloadImage();
                              } catch (e) {
                                logger.e('Error finding controller: $e');
                              }
                            },
                          ),
                        ],
                      );
                    },
                  ),
                  bodyItems: (editor, rebuildStream) {
                    return [
                      ReactiveWidget(
                        stream: rebuildStream,
                        builder: (_) => editor.selectedLayerIndex >= 0 ||
                            editor.isSubEditorOpen
                            ? const SizedBox.shrink()
                            : Positioned(
                          top: 20,
                          left: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: themeHelper.primaryColor,
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(100),
                                bottomRight: Radius.circular(100),
                              ),
                            ),
                            child: IconButton(
                              onPressed: () {
                                showModalBottomSheet(
                                  context: Get.context!,
                                  builder: (context) {
                                    return ReorderLayerSheet(
                                      layers: editor.activeLayers,
                                      onReorder: (oldIndex, newIndex) {
                                        editor.moveLayerListPosition(
                                          oldIndex: oldIndex,
                                          newIndex: newIndex,
                                        );
                                        Navigator.pop(context);
                                      },
                                    );
                                  },
                                );
                              },
                              icon: const Icon(
                                Icons.reorder,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ];
                  },
                ),
                enableCloseButton: true,
                style: MainEditorStyle(
                  background: Colors.white,
                  bottomBarBackground: themeHelper.primaryColor,
                  appBarBackground: themeHelper.gradientStartColor,
                ),
              ),
              paintEditor: PaintEditorConfigs(
                  icons: PaintEditorIcons(bottomNavBar: Icons.design_services)),
              textEditor: TextEditorConfigs(
                  customTextStyles: customStyle,
                  showSelectFontStyleBottomBar: true,
                  initialBackgroundColorMode: LayerBackgroundMode.onlyColor,
                  icons:
                  TextEditorIcons(bottomNavBar: Icons.text_fields_sharp)),
              tuneEditor: TuneEditorConfigs(
                  icons: TuneEditorIcons(bottomNavBar: Icons.light_mode)),
              designMode: ImageEditorDesignMode.material,
              theme: themeHelper.themeData(),
              stickerEditor: StickerEditorConfigs(
                icons:
                StickerEditorIcons(bottomNavBar: Icons.camera_alt_rounded),
                enabled: true,
                buildStickers: (setLayer, scrollController) {
                  final Map<String, List<String>> stickerCategories = {
                    'Stickers': [ImageConstant.applogo],
                  };

                  return DefaultTabController(
                    length: stickerCategories.length + 2, // Added +1 for background removal tab
                    child: Column(
                      children: [
                        TabBar(
                          indicator: BoxDecoration(
                            color: themeHelper.primaryColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          isScrollable: true,
                          tabs: const [
                            Tab(icon: Icon(Icons.add)),
                            Tab(icon: Icon(Icons.sticky_note_2)),
                            Tab(icon: Icon(Icons.auto_fix_high)), // New tab for background removal
                          ],
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              // First tab - Add from gallery or camera
                              Center(
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.add),
                                  label:
                                  const Text("Activate Camera Or Gallery"),
                                  onPressed: () async {
                                    File? stickerImage =
                                    await imageService.showImagePickerSheet(
                                        Get.context!,
                                        themeHelper.primaryColor);
                                    if (stickerImage != null) {
                                      setLayer(Image.file(stickerImage,
                                          width: 100, height: 100));
                                    }
                                  },
                                ),
                              ),

                              // Second tab - Default stickers
                              ...stickerCategories.values.map((stickers) {
                                return GridView.builder(
                                  controller: scrollController,
                                  gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                  ),
                                  itemCount: stickers.length,
                                  itemBuilder: (context, index) {
                                    return GestureDetector(
                                      onTap: () {
                                        setLayer(
                                          Image.asset(
                                            stickers[index],
                                            width: 100,
                                            height: 100,
                                          ),
                                        );
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey.shade300),
                                          borderRadius:
                                          BorderRadius.circular(8),
                                        ),
                                        child: Image.asset(
                                          stickers[index],
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }),

                              // Third tab - Background Removal
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Remove Background",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontFamily: 'Quicksand',
                                        fontWeight: FontWeight.bold,
                                        color: themeHelper.primaryColor,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      "Select an image to remove its background",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'Quicksand',
                                        color: Colors.grey[600],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 24),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        // Camera Option
                                        InkWell(
                                          onTap: () async {
                                            await _handleBackgroundRemoval(
                                              context: Get.context!,
                                              source: ImageSource.camera,
                                              setLayer: setLayer,
                                            );
                                          },
                                          borderRadius: BorderRadius.circular(10),
                                          child: Container(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: themeHelper.getLighterShade(themeHelper.primaryColor),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.camera_alt,
                                                  size: 40,
                                                  color: themeHelper.primaryColor,
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  "Camera",
                                                  style: TextStyle(
                                                    color: themeHelper.primaryColor,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                        const SizedBox(width: 24),

                                        // Gallery Option
                                        InkWell(
                                          onTap: () async {
                                            await _handleBackgroundRemoval(
                                              context: Get.context!,
                                              source: ImageSource.gallery,
                                              setLayer: setLayer,
                                            );
                                          },
                                          borderRadius: BorderRadius.circular(10),
                                          child: Container(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: themeHelper.getLighterShade(themeHelper.primaryColor),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.photo_library,
                                                  size: 40,
                                                  color: themeHelper.primaryColor,
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  "Gallery",
                                                  style: TextStyle(
                                                    color: themeHelper.primaryColor,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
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
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            callbacks: ProImageEditorCallbacks(
              onImageEditingComplete: (bytes) async {
                // Call the provided callback
                await onImageEditingComplete(bytes);

                // Get the path to the edited image file
                final directory = Platform.isAndroid
                    ? await getExternalStorageDirectory() //FOR ANDROID
                    : await getApplicationSupportDirectory(); //FOR iOS
                final savedImagePath =
                    '${directory?.path}/edited_image_${DateTime.now().millisecondsSinceEpoch}.png';
                final savedFile = File(savedImagePath);
                await savedFile.writeAsBytes(bytes);

                // Complete with the new file
                if (!completer.isCompleted) {
                  completer.complete(savedFile);
                }
              },
            ),
          ),
        ),
      );

      // Return the result from the completer
      return await completer.future;
    } catch (e) {
      logger.e("Error in openImageEditor: $e");
      throw Exception('Failed to edit image: $e');
    }
  }

  /// Handles background removal processing
  Future<void> _handleBackgroundRemoval({
    required BuildContext context,
    required ImageSource source,
    required Function(Widget) setLayer,
  }) async {
    try {
      // 1. Pick image from camera or gallery
      final imagePicker = ImagePicker();
      final XFile? pickedFile = await imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile == null) {
        logger.d('No image selected');
        return;
      }

      // 2. Show loading dialog
      backgroundRemovalService.showLoadingDialog();

      // 3. Convert XFile to File
      final File imageFile = File(pickedFile.path);

      // 4. Get token for API request
      final String token = PrefUtils.getString(AppConstants.accessToken, '');

      // 5. Send to API
      final File? processedImage = await backgroundRemovalService.removeBackground(
        imageFile,
        token,
      );

      // 6. Hide loading dialog
      backgroundRemovalService.hideLoadingDialog();

      // 7. Process result
      if (processedImage != null) {
        // Add processed image as a layer
        setLayer(
          Image.file(
            processedImage,
            width: 250,
            height: 250,
            fit: BoxFit.contain,
          ),
        );

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Background removed successfully!',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // Hide loading dialog if error occurs
      backgroundRemovalService.hideLoadingDialog();

      logger.e('Error in background removal process: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to remove background: ${e.toString()}',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Shows information about using the save button
  void _showSaveButtonInfo({required BuildContext context}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Press the checkmark icon to save your image'),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'OK',
          onPressed: () {},
        ),
      ),
    );
  }

  /// Export state history from editor as JSON string
  Future<String> exportEditorStateAsJson(ProImageEditorState editor) async {
    try {
      final exportState = await editor.exportStateHistory(
        configs: const ExportEditorConfigs(
          historySpan: ExportHistorySpan.all,
          exportPaint: true,
          exportText: true,
          exportCropRotate: true,
          exportFilter: true,
          exportTuneAdjustments: true,
          exportEmoji: true,
          exportBlur: true,
          exportWidgets: true,
          enableMinify: true,
        ),
      );

      return await exportState.toJson();
    } catch (e) {
      logger.e('Error exporting editor state: $e');
      throw Exception('Failed to export editor state: $e');
    }
  }

  /// Shows a tooltip to help users understand how to reorder layers
  void showDragHintTooltip(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.white),
            SizedBox(width: 12),
            Text('Long press and drag to reorder layers'),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Got it',
          onPressed: () {},
        ),
      ),
    );
  }
}