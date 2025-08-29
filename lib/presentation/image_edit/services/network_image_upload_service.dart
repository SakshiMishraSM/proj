import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';

/// Model class for upload response
class UploadResponse {
  final bool success;
  final String message;
  final String? networkUrl;
  final List<String>? networkUrls;
  final String? error;

  UploadResponse({
    required this.success,
    required this.message,
    this.networkUrl,
    this.networkUrls,
    this.error,
  });

  factory UploadResponse.fromJson(Map<String, dynamic> json, {bool isMultiple = false}) {
    try {
      if (json['success'] == true && json['images'] != null && json['images'].isNotEmpty) {
        if (isMultiple) {
          // Handle multiple images response
          final images = json['images'] as List;
          final networkUrls = images
              .map((image) => image['image_url'] ?? image['image'])
              .where((url) => url != null)
              .cast<String>()
              .toList();
          
          return UploadResponse(
            success: true,
            message: json['message'] ?? 'Upload successful',
            networkUrls: networkUrls,
          );
        } else {
          // Handle single image response
          final firstImage = json['images'][0];
          final networkUrl = firstImage['image_url'] ?? firstImage['image'];
          
          return UploadResponse(
            success: true,
            message: json['message'] ?? 'Upload successful',
            networkUrl: networkUrl,
          );
        }
      } else {
        return UploadResponse(
          success: false,
          message: json['message'] ?? 'Upload failed',
          error: json['error']?.toString(),
        );
      }
    } catch (e) {
      return UploadResponse(
        success: false,
        message: 'Failed to parse response',
        error: e.toString(),
      );
    }
  }
}

/// Service class for handling network image uploads to backend API
class NetworkImageUploadService {
  final Logger logger = Logger();
  
  /// The backend API endpoint for image uploads
  // static const String _uploadEndpoint =
      // 'http://nyota-backend-env.eba-z6aivmhx.ap-south-1.elasticbeanstalk.com/api/masters/upload/';
static const String _uploadEndpoint = '${AppUrl.baseUrl}/masters/upload/';
  /// Uploads an image file to the backend and returns the network URL
  /// 
  /// [imageFile] - The image file to upload
  /// Returns [UploadResponse] containing success status and network URL
  Future<UploadResponse> uploadImage(File imageFile) async {
    try {
      logger.d('Starting image upload to: $_uploadEndpoint');
      logger.d('Image file path: ${imageFile.path}');
      logger.d('Image file size: ${await imageFile.length()} bytes');

      // Validate file exists
      if (!await imageFile.exists()) {
        throw Exception('Image file does not exist');
      }

      // Create multipart request
      var request = http.MultipartRequest('POST', Uri.parse(_uploadEndpoint));
      
      // Add headers (based on the curl example provided)
      request.headers.addAll({
        'accept': 'application/json',
        'Content-Type': 'multipart/form-data',});

      // Optional: Add authorization token if available
      final token = PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
        logger.d('Added authorization token');
      }

      // Add the image file to the request
      String fileName = imageFile.path.split('/').last;
      var multipartFile = await http.MultipartFile.fromPath(
        'images', // Field name as per API requirement
        imageFile.path,
        filename: fileName,
      );
      
      request.files.add(multipartFile);
      
      logger.d('Sending upload request...');
      
      // Send the request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      logger.d('Upload response status code: ${response.statusCode}');
      logger.d('Upload response body: ${response.body}');
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Parse the successful response
        final jsonResponse = json.decode(response.body);
        final uploadResponse = UploadResponse.fromJson(jsonResponse, isMultiple: false);
        
        if (uploadResponse.success && uploadResponse.networkUrl != null) {
          logger.i('Image uploaded successfully. Network URL: ${uploadResponse.networkUrl}');
          return uploadResponse;
        } else {
          throw Exception('Upload succeeded but no valid network URL received');
        }
      } else {
        // Handle error responses
        String errorMessage = 'Upload failed with status: ${response.statusCode}';
        try {
          final errorJson = json.decode(response.body);
          errorMessage = errorJson['message'] ?? errorMessage;
        } catch (e) {
          // If response body is not JSON, use the raw body
          errorMessage = response.body.isNotEmpty ? response.body : errorMessage;
        }
        
        logger.e('Upload failed: $errorMessage');
        return UploadResponse(
          success: false,
          message: errorMessage,
          error: 'HTTP ${response.statusCode}',
        );
      }
      
    } catch (e) {
      logger.e('Exception during image upload: $e');
      return UploadResponse(
        success: false,
        message: 'Upload failed: ${e.toString()}',
        error: e.toString(),
      );
    }
  }

  /// Uploads multiple image files to the backend and returns the network URLs
  /// 
  /// [imageFiles] - The list of image files to upload
  /// Returns [UploadResponse] containing success status and list of network URLs
  Future<UploadResponse> uploadMultipleImages(List<File> imageFiles) async {
    try {
      logger.d('Starting multiple image upload to: $_uploadEndpoint');
      logger.d('Number of images to upload: ${imageFiles.length}');

      // Validate all files exist
      for (int i = 0; i < imageFiles.length; i++) {
        if (!await imageFiles[i].exists()) {
          throw Exception('Image file ${i + 1} does not exist');
        }
        logger.d('Image ${i + 1} file path: ${imageFiles[i].path}');
        logger.d('Image ${i + 1} file size: ${await imageFiles[i].length()} bytes');
      }

      // Create multipart request
      var request = http.MultipartRequest('POST', Uri.parse(_uploadEndpoint));
      
      // Add headers
      request.headers.addAll({
        'accept': 'application/json',
        'Content-Type': 'multipart/form-data',
      });

      // Optional: Add authorization token if available
      final token = PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
        logger.d('Added authorization token');
      }

      // Add all image files to the request
      for (int i = 0; i < imageFiles.length; i++) {
        String fileName = imageFiles[i].path.split('/').last;
        var multipartFile = await http.MultipartFile.fromPath(
          'images', // Field name as per API requirement - same field name for multiple files
          imageFiles[i].path,
          filename: fileName,
        );
        
        request.files.add(multipartFile);
        logger.d('Added image ${i + 1} to request: $fileName');
      }
      
      logger.d('Sending multiple image upload request...');
      
      // Send the request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      logger.d('Multiple upload response status code: ${response.statusCode}');
      logger.d('Multiple upload response body: ${response.body}');
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Parse the successful response
        final jsonResponse = json.decode(response.body);
        final uploadResponse = UploadResponse.fromJson(jsonResponse, isMultiple: true);
        
        if (uploadResponse.success && uploadResponse.networkUrls != null && uploadResponse.networkUrls!.isNotEmpty) {
          logger.i('${uploadResponse.networkUrls!.length} images uploaded successfully');
          for (int i = 0; i < uploadResponse.networkUrls!.length; i++) {
            logger.i('Network URL ${i + 1}: ${uploadResponse.networkUrls![i]}');
          }
          return uploadResponse;
        } else {
          throw Exception('Upload succeeded but no valid network URLs received');
        }
      } else {
        // Handle error responses
        String errorMessage = 'Multiple upload failed with status: ${response.statusCode}';
        try {
          final errorJson = json.decode(response.body);
          errorMessage = errorJson['message'] ?? errorMessage;
        } catch (e) {
          // If response body is not JSON, use the raw body
          errorMessage = response.body.isNotEmpty ? response.body : errorMessage;
        }
        
        logger.e('Multiple upload failed: $errorMessage');
        return UploadResponse(
          success: false,
          message: errorMessage,
          error: 'HTTP ${response.statusCode}',
        );
      }
      
    } catch (e) {
      logger.e('Exception during multiple image upload: $e');
      return UploadResponse(
        success: false,
        message: 'Multiple upload failed: ${e.toString()}',
        error: e.toString(),
      );
    }
  }

  /// Validates if a network URL is accessible
  /// 
  /// [networkUrl] - The URL to validate
  /// Returns [bool] indicating if the URL is accessible
  Future<bool> validateNetworkUrl(String networkUrl) async {
    try {
      logger.d('Validating network URL: $networkUrl');
      
      final response = await http.head(Uri.parse(networkUrl));
      final isValid = response.statusCode == 200;
      
      logger.d('URL validation result: $isValid (status: ${response.statusCode})');
      return isValid;
      
    } catch (e) {
      logger.e('Error validating network URL: $e');
      return false;
    }
  }

  /// Precaches a network image to ensure it loads smoothly in the editor
  /// 
  /// [networkUrl] - The network URL to precache
  /// Returns [bool] indicating if precaching was successful
  Future<bool> precacheNetworkImage(String networkUrl) async {
    try {
      logger.d('Precaching network image: $networkUrl');
      
      // Download the image to verify it exists and can be loaded
      final response = await http.get(Uri.parse(networkUrl));
      
      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        logger.d('Network image precached successfully');
        return true;
      } else {
        logger.w('Failed to precache network image: ${response.statusCode}');
        return false;
      }
      
    } catch (e) {
      logger.e('Error precaching network image: $e');
      return false;
    }
  }
}