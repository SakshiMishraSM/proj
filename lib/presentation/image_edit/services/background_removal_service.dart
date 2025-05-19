// background_removal_service.dart
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:path_provider/path_provider.dart';
import 'package:nyota_user/core/errors/failures.dart';

/// Service to handle background removal operations
class BackgroundRemovalService {
  final Logger _logger = Logger();
  final String baseUrl = 'http://nyota-backend-env.eba-z6a1vmhx.ap-south-1.elasticbeanstalk.com/api';

  /// Removes the background from an image and returns the processed image
  Future<File?> removeBackground(File imageFile, String token) async {
    try {
      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(AppUrl.removeBackground),
      );

      // Add headers
      request.headers.addAll({
        'accept': 'application/json',
        'Content-Type': 'multipart/form-data',
      });

      // Add the image file to the request
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          filename: 'image.jpg',
        ),
      );

      _logger.d('Sending request to remove background: $request');

      // Send the request
      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 60), // Longer timeout for image processing
        onTimeout: () {
          throw TimeoutException('Request timed out. The server is taking too long to respond.');
        },
      );

      // Get the response
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        _logger.i('Background removed successfully');

        // Save the image to a temporary file
        final directory = await getTemporaryDirectory();
        final savedImagePath = '${directory.path}/bg_removed_${DateTime.now().millisecondsSinceEpoch}.png';
        final savedFile = File(savedImagePath);

        // Write the response body (image bytes) to the file
        await savedFile.writeAsBytes(response.bodyBytes);

        return savedFile;
      } else {
        _logger.e('Failed to remove background. Status code: ${response.statusCode}');
        _logger.e('Response body: ${response.body}');

        throw ApiFailure(
          message: 'Failed to remove background. Status code: ${response.statusCode}',
          statusCode: response.statusCode,
          error: response.body,
        );
      }
    } catch (e) {
      _logger.e('Error removing background: $e');

      // Show error message to user
      Get.snackbar(
        'Error',
        'Failed to remove background: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );

      return null;
    }
  }

  /// Creates a loading dialog while the background is being removed
  void showLoadingDialog() {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text(
                'Removing background...',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              const Text(
                'This may take a few moments',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  /// Dismisses the loading dialog
  void hideLoadingDialog() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }
}