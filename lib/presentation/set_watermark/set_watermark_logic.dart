import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:logger/logger.dart';
import '../../core/utils/pref_utils.dart';
import '../../core/services/analytics_service.dart';
import '../../core/analytics_constants.dart';
import '../image_edit/services/background_removal_service.dart';
import 'set_watermark_state.dart';

class SetWatermarkLogic extends GetxController {
  final SetWatermarkState state = SetWatermarkState();
  final GlobalKey repaintBoundaryKey = GlobalKey();
  final BackgroundRemovalService backgroundRemovalService = BackgroundRemovalService();
  final Logger logger = Logger();
  
  // SharedPreferences keys for watermark settings
  static const String _watermarkSettingsKey = 'watermark_settings';
  static const String _watermarkImagePathKey = 'watermark_image_path';

  @override
  void onInit() {
    super.onInit();
    _initializeImage();
    _loadWatermarkSettings();
  }

  @override
  void onClose() {
    state.textController.dispose();
    super.onClose();
  }

  void _initializeImage() {
    final args = Get.arguments;
    if (args != null && args['imageFile'] != null) {
      state.imageFile.value = args['imageFile'] as File;
      _getImageDimensions();
    }
  }

  Future<void> _getImageDimensions() async {
    if (state.imageFile.value != null) {
      final image = await _loadImageFromFile(state.imageFile.value!);
      state.imageWidth.value = image.width.toDouble();
      state.imageHeight.value = image.height.toDouble();
    }
  }

  Future<ui.Image> _loadImageFromFile(File file) async {
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  void updateWatermarkText(String text) {
    state.watermarkText.value = text;
    // Auto-save settings when text changes
    _saveWatermarkSettings();
  }

  void updateTextPosition(double x, double y, {double? containerWidth, double? containerHeight}) {
    // Ensure position is within image bounds considering text size
    if (containerWidth != null && containerHeight != null) {
      // Calculate text bounds based on font size
      final textWidth = _calculateTextWidth(state.watermarkText.value, state.fontSize.value);
      final textHeight = state.fontSize.value;
      
      // Calculate max positions to keep text within bounds
      final maxX = (containerWidth - textWidth) / containerWidth;
      final maxY = (containerHeight - textHeight) / containerHeight;
      
      state.textPositionX.value = x.clamp(0.0, maxX.clamp(0.0, 1.0));
      state.textPositionY.value = y.clamp(0.0, maxY.clamp(0.0, 1.0));
    } else {
      state.textPositionX.value = x.clamp(0.0, 1.0);
      state.textPositionY.value = y.clamp(0.0, 1.0);
    }
  }

  void updateImagePosition(double x, double y, {double? containerWidth, double? containerHeight}) {
    // Ensure position is within image bounds considering watermark image size
    if (containerWidth != null && containerHeight != null) {
      // Calculate watermark image dimensions
      final watermarkWidth = containerWidth * state.imageScale.value;
      final watermarkHeight = containerHeight * state.imageScale.value;
      
      // Calculate max positions to keep watermark within bounds
      final maxX = (containerWidth - watermarkWidth) / containerWidth;
      final maxY = (containerHeight - watermarkHeight) / containerHeight;
      
      state.imagePositionX.value = x.clamp(0.0, maxX.clamp(0.0, 1.0));
      state.imagePositionY.value = y.clamp(0.0, maxY.clamp(0.0, 1.0));
    } else {
      state.imagePositionX.value = x.clamp(0.0, 1.0);
      state.imagePositionY.value = y.clamp(0.0, 1.0);
    }
  }

  double _calculateTextWidth(String text, double fontSize) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    return textPainter.width;
  }

  void updateFontSize(double size) {
    state.fontSize.value = size.clamp(
      SetWatermarkState.minFontSize,
      SetWatermarkState.maxFontSize,
    );
    // Auto-save settings when font size changes
    _saveWatermarkSettings();
  }

  void updateTextColor(Color color) {
    state.textColor.value = color;
    // Auto-save settings when color changes
    _saveWatermarkSettings();
  }

  void updateImageScale(double scale) {
    state.imageScale.value = scale.clamp(
      SetWatermarkState.minImageScale,
      SetWatermarkState.maxImageScale,
    );
    // Auto-save settings when image scale changes
    _saveWatermarkSettings();
  }

  void toggleTextFieldVisibility() {
    state.isTextFieldVisible.value = !state.isTextFieldVisible.value;
  }

  void switchToTab(int tabIndex) {
    state.selectedTab.value = tabIndex;
    // Deselect when switching tabs
    state.isTextSelected.value = false;
    state.isImageSelected.value = false;
    // Auto-save settings when tab changes
    _saveWatermarkSettings();
  }

  void selectText() {
    state.isTextSelected.value = true;
    state.isImageSelected.value = false;
  }

  void selectImage() {
    state.isImageSelected.value = true;
    state.isTextSelected.value = false;
  }

  void deselectAll() {
    state.isTextSelected.value = false;
    state.isImageSelected.value = false;
  }

  void startDrag() {
    state.isDragging.value = true;
  }

  void endDrag() {
    state.isDragging.value = false;
  }

  void showAddTextDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Add Watermark Text'),
        content: TextField(
          controller: state.textController,
          decoration: const InputDecoration(
            hintText: 'Enter watermark text',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              updateWatermarkText(state.textController.text);
              Get.back();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> pickWatermarkImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      
      if (pickedFile != null) {
        state.watermarkImageFile.value = File(pickedFile.path);
        // Auto-save settings when image is selected
        _saveWatermarkSettings();
        Get.snackbar(
          'Success',
          'Watermark image added successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void removeWatermarkImage() {
    state.watermarkImageFile.value = null;
    // Auto-save settings when image is removed
    _saveWatermarkSettings();
  }

  /// Convert Color to storable format (hex string)
  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0')}';
  }

  /// Convert hex string back to Color
  Color _hexToColor(String hex) {
    try {
      if (hex.startsWith('#')) {
        hex = hex.substring(1);
      }
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      return Colors.white; // Default color if parsing fails
    }
  }

  /// Helper method to determine watermark type for analytics
  String _getWatermarkType() {
    final hasText = state.watermarkText.value.isNotEmpty;
    final hasImage = state.watermarkImageFile.value != null;
    
    if (hasText && hasImage) {
      return 'text_and_image';
    } else if (hasText) {
      return 'text_only';
    } else if (hasImage) {
      return 'image_only';
    } else {
      return 'none';
    }
  }

  /// Save watermark settings to SharedPreferences
  Future<void> _saveWatermarkSettings() async {
    try {
      final settings = {
        // Text watermark settings
        'watermarkText': state.watermarkText.value,
        'fontSize': state.fontSize.value,
        'textColor': _colorToHex(state.textColor.value),
        'textPositionX': state.textPositionX.value,
        'textPositionY': state.textPositionY.value,
        
        // Image watermark settings
        'imagePositionX': state.imagePositionX.value,
        'imagePositionY': state.imagePositionY.value,
        'imageScale': state.imageScale.value,
        
        // UI settings
        'selectedTab': state.selectedTab.value,
        
        // Metadata
        'lastSaved': DateTime.now().toIso8601String(),
      };

      // Save settings as JSON
      final settingsJson = jsonEncode(settings);
      await PrefUtils.setString(_watermarkSettingsKey, settingsJson);

      // Save watermark image path separately if exists
      if (state.watermarkImageFile.value != null) {
        await PrefUtils.setString(_watermarkImagePathKey, state.watermarkImageFile.value!.path);
      } else {
        await PrefUtils.setString(_watermarkImagePathKey, '');
      }

      debugPrint('Watermark settings saved successfully');
    } catch (e) {
      debugPrint('Error saving watermark settings: $e');
      Get.snackbar(
        'Error',
        'Failed to save watermark settings: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Load watermark settings from SharedPreferences
  Future<void> _loadWatermarkSettings() async {
    try {
      final settingsJson = PrefUtils.getString(_watermarkSettingsKey, '');
      
      if (settingsJson.isNotEmpty) {
        final settings = jsonDecode(settingsJson) as Map<String, dynamic>;
        
        // Load text watermark settings
        if (settings['watermarkText'] != null) {
          state.watermarkText.value = settings['watermarkText'] as String;
          state.textController.text = state.watermarkText.value;
        }
        
        if (settings['fontSize'] != null) {
          state.fontSize.value = (settings['fontSize'] as num).toDouble();
        }
        
        if (settings['textColor'] != null) {
          state.textColor.value = _hexToColor(settings['textColor'] as String);
        }
        
        if (settings['textPositionX'] != null) {
          state.textPositionX.value = (settings['textPositionX'] as num).toDouble();
        }
        
        if (settings['textPositionY'] != null) {
          state.textPositionY.value = (settings['textPositionY'] as num).toDouble();
        }
        
        // Load image watermark settings
        if (settings['imagePositionX'] != null) {
          state.imagePositionX.value = (settings['imagePositionX'] as num).toDouble();
        }
        
        if (settings['imagePositionY'] != null) {
          state.imagePositionY.value = (settings['imagePositionY'] as num).toDouble();
        }
        
        if (settings['imageScale'] != null) {
          state.imageScale.value = (settings['imageScale'] as num).toDouble();
        }
        
        // Load UI settings
        if (settings['selectedTab'] != null) {
          state.selectedTab.value = settings['selectedTab'] as int;
        }
        
        debugPrint('Watermark settings loaded successfully');
      }

      // Load watermark image if path exists
      final imagePath = PrefUtils.getString(_watermarkImagePathKey, '');
      if (imagePath.isNotEmpty) {
        final imageFile = File(imagePath);
        if (await imageFile.exists()) {
          state.watermarkImageFile.value = imageFile;
          debugPrint('Watermark image loaded from: $imagePath');
        } else {
          // Clear invalid path
          await PrefUtils.setString(_watermarkImagePathKey, '');
          debugPrint('Watermark image file not found, cleared path');
        }
      }

    } catch (e) {
      debugPrint('Error loading watermark settings: $e');
      // Don't show error to user for loading, just log it
    }
  }

  /// Save current watermark configuration for reuse
  Future<void> saveWatermarkConfiguration() async {
    await _saveWatermarkSettings();
    Get.snackbar(
      'Success',
      'Watermark configuration saved successfully!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> saveWatermarkedImage() async {
    if (state.imageFile.value == null || 
        (state.watermarkText.value.isEmpty && state.watermarkImageFile.value == null)) {
      Get.snackbar(
        'Error',
        'Please add text or image watermark before saving',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    state.isLoading.value = true;

    // Save watermark settings before saving the image
    await _saveWatermarkSettings();

    try {
      // Request storage permission
      final permission = await Permission.storage.request();
      if (permission != PermissionStatus.granted) {
        throw Exception('Storage permission denied');
      }

      // Try to capture from RepaintBoundary first, if that fails, create programmatically
      Uint8List? pngBytes;
      
      try {
        final boundary = repaintBoundaryKey.currentContext?.findRenderObject() 
            as RenderRepaintBoundary?;
        
        if (boundary != null) {
          final image = await boundary.toImage(pixelRatio: 3.0);
          final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
          pngBytes = byteData!.buffer.asUint8List();
        } else {
          throw Exception('RepaintBoundary not available');
        }
      } catch (e) {
        debugPrint('RepaintBoundary capture failed, creating programmatically: $e');
        // Fallback: create watermarked image programmatically
        final programmaticFile = await _createWatermarkedImageFile(state.imageFile.value!);
        if (programmaticFile != null) {
          pngBytes = await programmaticFile.readAsBytes();
        } else {
          throw Exception('Failed to create watermarked image');
        }
      }

      // Check if image generation was successful
      if (pngBytes.isEmpty) {
        throw Exception('Failed to generate watermarked image bytes');
      }

      // Save to gallery
      final result = await ImageGallerySaverPlus.saveImage(
        pngBytes,
        quality: 100,
        name: 'watermarked_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (result['isSuccess'] == true) {
        // Also save to temporary file for returning to image edit screen
        final tempDir = await getTemporaryDirectory();
        final tempFile = File('${tempDir.path}/watermarked_${DateTime.now().millisecondsSinceEpoch}.png');
        await tempFile.writeAsBytes(pngBytes);

        Get.snackbar(
          'Success',
          'Watermarked image saved to gallery',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Track watermark save analytics
        AnalyticsService.to.trackScreenView('watermark_image_saved', parameters: {
          'has_text_watermark': state.watermarkText.value.isNotEmpty,
          'has_image_watermark': state.watermarkImageFile.value != null,
          'watermark_type': _getWatermarkType(),
          'source': 'set_watermark_screen',
        });

        // Return the watermarked image file to image edit screen
        Get.back(result: tempFile);
      } else {
        throw Exception('Failed to save image to gallery');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      state.isLoading.value = false;
    }
  }

  void goBack() {
    Get.back();
  }

  /// Share the watermarked image
  Future<void> shareImage() async {
    if (state.imageFile.value == null) {
      Get.snackbar(
        'Error',
        'No image available to share',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (state.watermarkText.value.isEmpty && state.watermarkImageFile.value == null) {
      Get.snackbar(
        'Error',
        'Please add text or image watermark before sharing',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    state.isLoading.value = true;

    try {
      // Create watermarked image
      final watermarkedFile = await _createWatermarkedImageFile(state.imageFile.value!);
      
      if (watermarkedFile != null) {
        // Share the watermarked image
        await Share.shareXFiles([XFile(watermarkedFile.path)]);
        
        // Track watermark share analytics
        AnalyticsService.to.trackScreenView('watermark_image_shared', parameters: {
          'has_text_watermark': state.watermarkText.value.isNotEmpty,
          'has_image_watermark': state.watermarkImageFile.value != null,
          'watermark_type': _getWatermarkType(),
          'platform': AnalyticsConstants.platformGeneral,
          'source': 'set_watermark_screen',
        });
      } else {
        throw Exception('Failed to create watermarked image');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to share image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      state.isLoading.value = false;
    }
  }

  /// Share to specific platform
  Future<void> shareToSpecificPlatform(String platform) async {
    if (state.imageFile.value == null) {
      Get.snackbar(
        'Error',
        'No image available to share',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (state.watermarkText.value.isEmpty && state.watermarkImageFile.value == null) {
      Get.snackbar(
        'Error',
        'Please add text or image watermark before sharing',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    state.isLoading.value = true;

    try {
      // Create watermarked image
      final watermarkedFile = await _createWatermarkedImageFile(state.imageFile.value!);
      
      if (watermarkedFile != null) {
        // Custom text for different platforms
        String shareText = '';
        switch (platform.toLowerCase()) {
          case 'whatsapp':
            shareText = 'Check out this watermarked image! 💧';
            break;
          case 'facebook':
            shareText = 'I just added a watermark to this image!';
            break;
          default:
            shareText = 'Check out this watermarked image!';
        }

        // Share the watermarked image
        await Share.shareXFiles([XFile(watermarkedFile.path)], text: shareText);
        
        // Track watermark platform-specific share analytics
        String analyticsPlatform;
        switch (platform.toLowerCase()) {
          case 'whatsapp':
            analyticsPlatform = AnalyticsConstants.platformWhatsApp;
            break;
          case 'facebook':
            analyticsPlatform = AnalyticsConstants.platformFacebook;
            break;
          case 'instagram':
            analyticsPlatform = AnalyticsConstants.platformInstagram;
            break;
          default:
            analyticsPlatform = AnalyticsConstants.platformGeneral;
        }
        
        AnalyticsService.to.trackScreenView('watermark_image_shared', parameters: {
          'has_text_watermark': state.watermarkText.value.isNotEmpty,
          'has_image_watermark': state.watermarkImageFile.value != null,
          'watermark_type': _getWatermarkType(),
          'platform': analyticsPlatform,
          'source': 'set_watermark_screen',
        });
      } else {
        throw Exception('Failed to create watermarked image');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to share image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      state.isLoading.value = false;
    }
  }

  /// Share to WhatsApp
  Future<void> shareToWhatsApp() async {
    await shareToSpecificPlatform('whatsapp');
  }

  /// Share to Facebook
  Future<void> shareToFacebook() async {
    await shareToSpecificPlatform('facebook');
  }

  /// Enhanced background removal with proper error handling
  Future<void> handleBackgroundRemoval(ImageSource source) async {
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
      final String token = ''; // Add token retrieval logic here if needed

      // 5. Send to API
      final processedImage = await backgroundRemovalService
          .removeBackground(imageFile, token, context: Get.context!);

      // 6. Hide loading dialog
      backgroundRemovalService.hideLoadingDialog();

      // 7. Process result
      if (processedImage.success) {
        // Set the processed image as watermark image
        state.watermarkImageFile.value = processedImage.processedImage;
        
        // Auto-save settings when image is selected
        _saveWatermarkSettings();
        
        // Show success message
        Get.snackbar(
          'Success',
          'Background removed successfully! Image added as watermark.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      // Hide loading dialog if error occurs
      backgroundRemovalService.hideLoadingDialog();

      logger.e('Error in background removal process: $e');
      Get.snackbar(
        'Error',
        'Failed to remove background: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Apply saved watermark settings to the provided image automatically
  Future<File?> applySavedWatermarkToImage(File imageFile) async {
    try {
      // Set the image file
      state.imageFile.value = imageFile;
      
      // Load saved settings
      await _loadWatermarkSettings();
      
      // Check if we have any watermark to apply
      if (state.watermarkText.value.isEmpty && state.watermarkImageFile.value == null) {
        Get.snackbar(
          'No Watermark Found',
          'No saved watermark configuration found. Please set a watermark first.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return null;
      }

      // Set loading state
      state.isLoading.value = true;

      // Wait a frame for UI to update
      await Future.delayed(const Duration(milliseconds: 100));

      // Trigger a rebuild to ensure RepaintBoundary has the latest content
      await Future.delayed(const Duration(milliseconds: 100));

      // Create a simulated RepaintBoundary with the watermarked image
      final watermarkedFile = await _createWatermarkedImageFile(imageFile);
      
      state.isLoading.value = false;
      
      if (watermarkedFile != null) {
        Get.snackbar(
          'Success',
          'Saved watermark applied successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
      
      return watermarkedFile;
    } catch (e) {
      state.isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to apply saved watermark: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return null;
    }
  }

  /// Create watermarked image file programmatically using saved settings
  Future<File?> _createWatermarkedImageFile(File originalImage) async {
    try {
      // For now, we'll create a simple watermarked image by copying the original
      // and applying the watermark programmatically using dart:ui
      
      final tempDir = await getTemporaryDirectory();
      final watermarkedFile = File('${tempDir.path}/auto_watermarked_${DateTime.now().millisecondsSinceEpoch}.png');
      
      // Read original image
      final originalBytes = await originalImage.readAsBytes();
      final codec = await ui.instantiateImageCodec(originalBytes);
      final frame = await codec.getNextFrame();
      final originalUiImage = frame.image;
      
      // Create a canvas to draw on
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      
      // Draw the original image
      canvas.drawImage(originalUiImage, Offset.zero, Paint());
      
      // Apply text watermark if exists
      if (state.watermarkText.value.isNotEmpty) {
        final textStyle = ui.TextStyle(
          color: state.textColor.value,
          fontSize: state.fontSize.value,
          fontWeight: FontWeight.bold,
        );
        final paragraphStyle = ui.ParagraphStyle(textDirection: TextDirection.ltr);
        final paragraphBuilder = ui.ParagraphBuilder(paragraphStyle);
        paragraphBuilder.pushStyle(textStyle);
        paragraphBuilder.addText(state.watermarkText.value);
        final paragraph = paragraphBuilder.build();
        paragraph.layout(ui.ParagraphConstraints(width: originalUiImage.width.toDouble()));
        
        // Calculate position
        final textX = state.textPositionX.value * originalUiImage.width.toDouble();
        final textY = state.textPositionY.value * originalUiImage.height.toDouble();
        
        // Draw background
        final backgroundPaint = Paint()..color = Colors.black.withValues(alpha: 0.3);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(textX - 8, textY - 4, paragraph.width + 16, paragraph.height + 8),
            const Radius.circular(4),
          ),
          backgroundPaint,
        );
        
        // Draw text
        canvas.drawParagraph(paragraph, Offset(textX, textY));
      }
      
      // Apply image watermark if exists
      if (state.watermarkImageFile.value != null) {
        try {
          final watermarkBytes = await state.watermarkImageFile.value!.readAsBytes();
          final watermarkCodec = await ui.instantiateImageCodec(watermarkBytes);
          final watermarkFrame = await watermarkCodec.getNextFrame();
          final watermarkUiImage = watermarkFrame.image;
          
          // Calculate size and position (make it circular)
          final watermarkSize = originalUiImage.width * state.imageScale.value;
          final watermarkX = state.imagePositionX.value * originalUiImage.width.toDouble();
          final watermarkY = state.imagePositionY.value * originalUiImage.height.toDouble();
          
          // Save the current canvas state
          canvas.save();
          
          // Create circular clipping path
          // final center = Offset(watermarkX + watermarkSize / 2, watermarkY + watermarkSize / 2);
          // final path = Path()..addOval(Rect.fromCircle(center: center, radius: watermarkSize / 2));
          // canvas.clipPath(path);
          
          // Draw watermark image
          canvas.drawImageRect(
            watermarkUiImage,
            Rect.fromLTWH(0, 0, watermarkUiImage.width.toDouble(), watermarkUiImage.height.toDouble()),
            Rect.fromLTWH(watermarkX, watermarkY, watermarkSize, watermarkSize),
            Paint(),
          );
          
          // Restore the canvas state
          canvas.restore();
        } catch (e) {
          debugPrint('Error applying image watermark: $e');
        }
      }
      
      // Convert to image
      final picture = recorder.endRecording();
      final finalImage = await picture.toImage(originalUiImage.width, originalUiImage.height);
      final byteData = await finalImage.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData!.buffer.asUint8List();
      
      // Save to file
      await watermarkedFile.writeAsBytes(pngBytes);
      
      return watermarkedFile;
    } catch (e) {
      debugPrint('Error creating watermarked image: $e');
      return null;
    }
  }
}