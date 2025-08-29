// background_removal_service.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:path_provider/path_provider.dart';
import 'package:nyota_user/core/utils/session_handler.dart';

/// Response model for background removal API
class BackgroundRemovalResponse {
  final bool success;
  final File processedImage;
  final String? errorMessage;
  final int statusCode;

  const BackgroundRemovalResponse({
    required this.success,
    required this.processedImage,
    this.errorMessage,
    required this.statusCode,
  });

  factory BackgroundRemovalResponse.success(File processedImage) {
    return BackgroundRemovalResponse(
      success: true,
      processedImage: processedImage,
      statusCode: 200,
    );
  }

  factory BackgroundRemovalResponse.failure(String error, int statusCode) {
    return BackgroundRemovalResponse(
      processedImage: File(''), // Placeholder, no image in failure case
      success: false,
      errorMessage: error,
      statusCode: statusCode,
    );
  }
}

/// Enhanced service to handle background removal operations with proper error handling
class BackgroundRemovalService {
  final Logger _logger = Logger();
  static const int _timeoutSeconds = 60;
  static const String _fileFieldName = 'image';
  static const String _defaultFileName = 'image.jpg';

  /// Removes the background from an image and returns the processed result
  Future<BackgroundRemovalResponse> removeBackground(
      File imageFile,
      String token, {
        BuildContext? context,
      }) async {
    try {
      _logger.i('Starting background removal process for: ${imageFile.path}');

      final request = await _buildRequest(imageFile);
      final response = await _executeRequest(request);

      return await _processResponse(response, context);
    } on TimeoutException catch (e) {
      _logger.e('Request timeout: $e');
      return BackgroundRemovalResponse.failure(
        'Request timed out. Please check your connection and try again.',
        408,
      );
    } catch (e) {
      _logger.e('Unexpected error in removeBackground: $e');
      return BackgroundRemovalResponse.failure(
        'An unexpected error occurred: ${e.toString()}',
        500,
      );
    }
  }

  /// Builds the multipart HTTP request
  Future<http.MultipartRequest> _buildRequest(File imageFile) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(AppUrl.removeBackground),
    );

    // Add headers with proper content type expectations
    request.headers.addAll({
      'accept': 'application/json, image/png, image/*',
      'Content-Type': 'multipart/form-data',
    });

    // Add the image file
    request.files.add(
      await http.MultipartFile.fromPath(
        _fileFieldName,
        imageFile.path,
        filename: _defaultFileName,
      ),
    );

    _logger.d('Request prepared for: ${request.url}');
    return request;
  }

  /// Executes the HTTP request with timeout
  Future<http.Response> _executeRequest(http.MultipartRequest request) async {
    final streamedResponse = await request.send().timeout(
      const Duration(seconds: _timeoutSeconds),
      onTimeout: () => throw TimeoutException(
        'Request timed out after $_timeoutSeconds seconds',
      ),
    );

    return await http.Response.fromStream(streamedResponse);
  }

  /// Processes the HTTP response and determines the response type
  Future<BackgroundRemovalResponse> _processResponse(
      http.Response response,
      BuildContext? context,
      ) async {
    _logger.d('Response status: ${response.statusCode}');
    _logger.d('Response headers: ${response.headers}');
    _logger.d('Response body length: ${response.bodyBytes.length}');

    switch (response.statusCode) {
      case 200:
        return await _handleSuccessResponse(response);
      case 401:
        return _handleAuthenticationError(context);
      case 400:
        return BackgroundRemovalResponse.failure(
          'Invalid request. Please check your image format.',
          400,
        );
      case 413:
        return BackgroundRemovalResponse.failure(
          'Image file is too large. Please use a smaller image.',
          413,
        );
      case 429:
        return BackgroundRemovalResponse.failure(
          'Too many requests. Please try again later.',
          429,
        );
      case 500:
        return BackgroundRemovalResponse.failure(
          'Server error. Please try again later.',
          500,
        );
      default:
        return BackgroundRemovalResponse.failure(
          'Failed to remove background. Status: ${response.statusCode}',
          response.statusCode,
        );
    }
  }

  /// Handles successful response (200 status code)
  Future<BackgroundRemovalResponse> _handleSuccessResponse(
      http.Response response,
      ) async {
    try {
      // Check if response is direct image data or JSON
      final contentType = response.headers['content-type'] ?? '';

      if (_isImageResponse(contentType, response.bodyBytes)) {
        // Direct image response
        _logger.i('Received direct image response');
        return await _saveImageFromBytes(response.bodyBytes);
      } else {
        // JSON response with image URL
        _logger.i('Received JSON response, extracting image URL');
        return await _handleJsonResponse(response.body);
      }
    } catch (e) {
      _logger.e('Error processing successful response: $e');
      return BackgroundRemovalResponse.failure(
        'Failed to process the response: ${e.toString()}',
        500,
      );
    }
  }

  /// Determines if the response contains image data
  bool _isImageResponse(String contentType, Uint8List bodyBytes) {
    // Check content type
    if (contentType.contains('image/')) {
      return true;
    }

    // Check if body starts with PNG signature
    if (bodyBytes.length >= 8) {
      final pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
      final headerBytes = bodyBytes.take(8).toList();
      if (_listEquals(headerBytes, pngSignature)) {
        return true;
      }
    }

    // Check if body starts with JPEG signature
    if (bodyBytes.length >= 2) {
      if (bodyBytes[0] == 0xFF && bodyBytes[1] == 0xD8) {
        return true;
      }
    }

    // Check if response body looks like "PNG" text (your current case)
    final bodyText = String.fromCharCodes(bodyBytes.take(10));
    if (bodyText.startsWith('PNG') || bodyText.startsWith('JPEG')) {
      _logger.w('Response contains image format identifier but not actual image data');
      return false;
    }

    return false;
  }

  /// Helper method to compare two lists
  bool _listEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Saves image from byte data
  Future<BackgroundRemovalResponse> _saveImageFromBytes(
      Uint8List imageBytes,
      ) async {
    try {
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final outputPath = '${directory.path}/bg_removed_$timestamp.png';
      final outputFile = File(outputPath);

      await outputFile.writeAsBytes(imageBytes);
      _logger.i('Image saved successfully: $outputPath');

      return BackgroundRemovalResponse.success(outputFile);
    } catch (e) {
      _logger.e('Error saving image: $e');
      return BackgroundRemovalResponse.failure(
        'Failed to save processed image: ${e.toString()}',
        500,
      );
    }
  }

  /// Handles JSON response containing image URL
  Future<BackgroundRemovalResponse> _handleJsonResponse(String responseBody) async {
    try {
      final responseData = jsonDecode(responseBody);

      if (responseData['image_url'] != null) {
        final imageUrl = responseData['image_url'] as String;
        return await _downloadImageFromUrl(imageUrl);
      } else {
        return BackgroundRemovalResponse.failure(
          'Invalid response format: missing image_url',
          500,
        );
      }
    } on FormatException catch (e) {
      _logger.e('JSON parsing error: $e');
      return BackgroundRemovalResponse.failure(
        'Invalid response format from server',
        500,
      );
    }
  }

  /// Downloads image from URL
  Future<BackgroundRemovalResponse> _downloadImageFromUrl(String imageUrl) async {
    try {
      _logger.d('Downloading image from URL: $imageUrl');
      final imageResponse = await http.get(Uri.parse(imageUrl)).timeout(
        const Duration(seconds: 30),
      );

      if (imageResponse.statusCode == 200) {
        return await _saveImageFromBytes(imageResponse.bodyBytes);
      } else {
        return BackgroundRemovalResponse.failure(
          'Failed to download processed image: ${imageResponse.statusCode}',
          imageResponse.statusCode,
        );
      }
    } catch (e) {
      _logger.e('Error downloading image: $e');
      return BackgroundRemovalResponse.failure(
        'Failed to download processed image: ${e.toString()}',
        500,
      );
    }
  }

  /// Handles authentication errors
  BackgroundRemovalResponse _handleAuthenticationError(BuildContext? context) {
    _logger.w('Authentication failed - session expired');

    if (context != null) {
      // Handle session expiration in UI thread
      WidgetsBinding.instance.addPostFrameCallback((_) {
        SessionHandler.handleSessionExpired(context);
      });
    }

    return BackgroundRemovalResponse.failure(
      'Authentication failed. Please login again.',
      401,
    );
  }

  /// Creates and shows a loading dialog
  void showLoadingDialog({String? message}) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                strokeWidth: 3,
              ),
              const SizedBox(height: 20),
              Text(
                message ?? 'Removing background...',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'This may take a few moments',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  /// Dismisses the loading dialog safely
  void hideLoadingDialog() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }

  /// Validates image file before processing
  bool validateImageFile(File imageFile) {
    if (!imageFile.existsSync()) {
      _logger.e('Image file does not exist: ${imageFile.path}');
      return false;
    }

    final fileSizeInBytes = imageFile.lengthSync();
    const maxSizeInBytes = 10 * 1024 * 1024; // 10MB limit

    if (fileSizeInBytes > maxSizeInBytes) {
      _logger.e('Image file too large: ${fileSizeInBytes / (1024 * 1024)} MB');
      return false;
    }

    final extension = imageFile.path.toLowerCase().split('.').last;
    const supportedFormats = ['jpg', 'jpeg', 'png', 'webp'];

    if (!supportedFormats.contains(extension)) {
      _logger.e('Unsupported image format: $extension');
      return false;
    }

    return true;
  }
}