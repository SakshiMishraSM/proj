import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/image_constant.dart';
import '../../../core/utils/global_exception_handler.dart';


class GridWatermarkUtility {

  /// Adds a watermark logo to the bottom-right corner of a grid image
  /// The grid image is fixed at 1317x1317 pixels
  static Future<Uint8List?> addWatermarkToImage(Uint8List imageBytes) async {
    try {
      // Decode the original image
      final ui.Codec codec = await ui.instantiateImageCodec(imageBytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image originalImage = frameInfo.image;

      // Load the watermark logo from assets
      final ByteData logoData = await rootBundle.load(ImageConstant.applogo);
      final Uint8List logoBytes = logoData.buffer.asUint8List();

      // Decode the logo image
      final ui.Codec logoCodec = await ui.instantiateImageCodec(logoBytes);
      final ui.FrameInfo logoFrameInfo = await logoCodec.getNextFrame();
      final ui.Image logoImage = logoFrameInfo.image;

      // Calculate watermark position for 1317x1317 grid image
      final double imageWidth = originalImage.width.toDouble();
      final double imageHeight = originalImage.height.toDouble();

      // Calculate logo size (proportional to image size)
      final double logoScale = _calculateLogoScale(imageWidth, imageHeight);
      final double logoWidth = logoImage.width * logoScale*4;
      final double logoHeight = logoImage.height * logoScale*4;

      // Position logo in bottom-right corner with padding
      final double padding = _calculatePadding(imageWidth);
      final double logoX = imageWidth - logoWidth - padding;
      final double logoY = imageHeight - logoHeight - padding;

      // Create a new canvas for the watermarked image
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);

      // Draw the original image
      canvas.drawImage(originalImage, Offset.zero, Paint());

      // Create a paint for the logo with some transparency
      final Paint logoPaint = Paint()
        ..colorFilter = const ColorFilter.mode(
          Colors.white,
          BlendMode.modulate,
        )
        ..color = Colors.white.withOpacity(0.8);

      // Draw the logo
      canvas.drawImageRect(
        logoImage,
        Rect.fromLTWH(0, 0, logoImage.width.toDouble(), logoImage.height.toDouble()),
        Rect.fromLTWH(logoX, logoY, logoWidth, logoHeight),
        logoPaint,
      );

      // Convert canvas to image
      final ui.Picture picture = recorder.endRecording();
      final ui.Image watermarkedImage = await picture.toImage(
        imageWidth.toInt(),
        imageHeight.toInt(),
      );

      // Convert to bytes
      final ByteData? byteData = await watermarkedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData != null) {
        logger.d('Watermark added successfully to ${imageWidth}x${imageHeight} image');
        return byteData.buffer.asUint8List();
      }

      logger.e('Failed to convert watermarked image to bytes');
      return null;
    } catch (e) {
      logger.e('Error adding watermark to image: $e');
      return null;
    }
  }

  /// Calculates the appropriate logo scale based on image dimensions
  static double _calculateLogoScale(double imageWidth, double imageHeight) {
    // For 1317x1317 images, use a scale that makes the logo visible but not too large
    // Base scale calculation on the smaller dimension
    final double minDimension = imageWidth < imageHeight ? imageWidth : imageHeight;

    // Scale factor ranges from 0.08 to 0.12 based on image size
    if (minDimension <= 1000) {
      return 0.08;
    } else if (minDimension <= 1500) {
      return 0.10;
    } else {
      return 0.12;
    }
  }

  /// Calculates padding from the edge based on image dimensions
  static double _calculatePadding(double imageWidth) {
    // For 1317x1317 images, use proportional padding
    // About 2-3% of the image width
    return imageWidth * 0.010;
  }

  /// Checks if the image is approximately square (1:1 ratio with tolerance)
  static bool _isSquareFormat(double width, double height) {
    final double aspectRatio = width / height;
    return (aspectRatio >= 0.9 && aspectRatio <= 1.1);
  }

  /// Applies watermark to canvas image data
  static Future<Uint8List?> applyWatermarkToCanvasImage(
    Uint8List canvasImageBytes,
    {double opacity = 0.8}
  ) async {
    try {
      logger.d('Applying watermark to canvas image');

      // Add watermark to the canvas captured image
      final Uint8List? watermarkedBytes = await addWatermarkToImage(canvasImageBytes);

      if (watermarkedBytes != null) {
        logger.d('Watermark applied successfully to canvas image');
        return watermarkedBytes;
      } else {
        logger.e('Failed to apply watermark to canvas image');
        return canvasImageBytes; // Return original if watermark fails
      }
    } catch (e) {
      logger.e('Error applying watermark to canvas image: $e');
      return canvasImageBytes; // Return original if watermark fails
    }
  }

  /// Shows success message when watermark is applied
  static void showWatermarkSuccess() {
    Get.snackbar(
      'Success',
      'Watermark applied and image saved successfully!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withOpacity(0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  /// Shows error message when watermark fails
  static void showWatermarkError(String error) {
    Get.snackbar(
      'Watermark Error',
      'Failed to apply watermark: $error',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withOpacity(0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
}