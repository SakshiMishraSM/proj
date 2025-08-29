import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:flutter/material.dart';
import 'package:nyota_user/core/utils/session_handler.dart';

/// Service class for handling API interactions related to image editing
class ImageEditApiService {
  final Logger logger = Logger();

  /// Loads draft data from API using draft ID
  Future<Map<String, dynamic>> loadDraftData(String draftId,
      {BuildContext? context}) async {
    try {
      logger.d('Fetching draft data for ID: $draftId');

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found, cannot fetch draft data');
        throw Exception('Authentication token not found');
      }

      // Make API request to get draft data
      final response = await http.get(
        Uri.parse('${AppUrl.baseUrl}/design/$draftId'),
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        logger.d('Draft data received');
        return jsonData;
      } else if (response.statusCode == 401) {
        // Show session expiration dialog if context is available
        if (context != null) {
          SessionHandler.handleSessionExpired(context);
        }
        throw Exception('Authentication failed. Please login again.');
      } else {
        logger.e('Failed to fetch draft data: ${response.statusCode}');
        throw Exception('Failed to load draft data: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error loading draft data: $e');
      throw Exception('Error loading draft data: $e');
    }
  }

  /// Fetches template data from the API
  Future<Map<String, dynamic>> fetchTemplateFromApi(int id) async {
    if (id <= 0) {
      throw Exception('Invalid template ID');
    }

    try {
      logger.d('Fetching template data for ID: $id');

      final response = await http.get(
        Uri.parse('${AppUrl.baseUrl}/template/$id'),
        headers: {'accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        logger.d('Template data received: ${jsonData['name']}');
        return jsonData;
      } else {
        logger.e('Failed to fetch template: ${response.statusCode}');
        throw Exception('Failed to fetch template: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error fetching template data: $e');
      throw Exception('Error fetching template data: $e');
    }
  }

  /// Uploads the current image to drafts API
  Future<String> uploadToDrafts(File backgroundimg, File? fileToUpload,
      String templateName, int templateId, ImportStateHistory? templateHistory,
      {String? jsonString, BuildContext? context}) async {
    debugPrint(jsonString);
    debugPrint(templateHistory?.stateHistory.length.toString());
    debugPrint(templateHistory?.stateHistory[0].toString());
    debugPrint(templateId.toString());
    try {
      logger.d('Uploading image to drafts API');

      if (fileToUpload == null) {
        logger.e('No image available to upload to drafts');
        throw Exception('No image available to upload to drafts');
      }

      // Only use the exact export history JSON - no dummy JSON allowed
      if (jsonString == null || jsonString.isEmpty) {
        logger.e('No export history JSON provided - cannot save draft without state history');
        throw Exception('Export history JSON is required for saving drafts');
      }

      // Use the provided export history JSON exactly as-is
      final finalJsonString = jsonString;
      logger.d('Using exact export history JSON for draft');

      // Save JSON to a temporary file
      final directory = await getTemporaryDirectory();
      final jsonFilePath =
          '${directory.path}/image_edit_data_${DateTime.now().millisecondsSinceEpoch}.json';
      final jsonFile = File(jsonFilePath);
      await jsonFile.writeAsString(finalJsonString);

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        logger.e('Authentication token not found, skipping draft upload');
        // Instead of throwing an exception, return a special value or handle differently
        return 'no_auth'; // Or throw a specific exception that can be caught upstream
      }

      // Prepare multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppUrl.baseUrl}/design/'),
      );

      // Add headers
      request.headers.addAll({
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Add the JSON file
      request.files.add(
        await http.MultipartFile.fromPath(
          'design_json_file',
          jsonFile.path,
          contentType: MediaType('application', 'json'),
        ),
      );

      // Add the image file (same file for both preview and background)
      request.files.add(
        await http.MultipartFile.fromPath(
          'preview_image',
          fileToUpload.path,
          contentType: MediaType('image', 'png'),
        ),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'background_image',
          backgroundimg.path,
          contentType: MediaType('image', 'png'),
        ),
      );

      // Send the request
      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      logger.d('Draft API response status: ${response.statusCode}');
      logger.d('Draft API response: $responseData');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Parse the response to get the image ID
        final jsonResponse = jsonDecode(responseData);
        if (jsonResponse['id'] != null) {
          String draftId = jsonResponse['id'].toString();
          logger.d('Image saved to drafts with ID: $draftId');
          return draftId;
        }
        return '';
      } else if (response.statusCode == 401) {
        // Show session expiration dialog if context is available
        if (context != null) {
          SessionHandler.handleSessionExpired(context);
        }
        throw Exception('Authentication failed. Please login again.');
      } else {
        logger.e('Failed to upload to drafts API: ${response.statusCode}');
        throw Exception(
            'Failed to upload to drafts API: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error uploading to drafts API: $e');
      throw Exception('Error uploading to drafts API: $e');
    }
  }

  /// Updates an existing draft design with the edited image and template data
  Future<bool> updateDraftDesign(String draftId, String jsonString,
      File backgroundImage, File previewImage) async {
    try {
      logger.d('Updating draft design with ID: $draftId');

      if (draftId.isEmpty) {
        logger.e('No draft ID available for update');
        return false;
      }

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found, skipping draft update');
        return false;
      }

      // Create temporary file for the JSON template data
      final directory = await getTemporaryDirectory();
      final jsonFilePath =
          '${directory.path}/image_edit_data_${DateTime.now().millisecondsSinceEpoch}.json';
      final jsonFile = File(jsonFilePath);
      await jsonFile.writeAsString(jsonString);

      // Prepare multipart request
      var request = http.MultipartRequest(
        'PATCH',
        Uri.parse('${AppUrl.baseUrl}/design/$draftId'),
      );

      // Add headers
      request.headers.addAll({
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Add the JSON file
      request.files.add(
        await http.MultipartFile.fromPath(
          'design_json_file',
          jsonFile.path,
          contentType: MediaType('application', 'json'),
        ),
      );

      // Add the preview image (edited image)
      request.files.add(
        await http.MultipartFile.fromPath(
          'preview_image',
          previewImage.path,
          contentType: MediaType('image', 'png'),
        ),
      );

      // // Add the background image (original image)
      // request.files.add(
      //   await http.MultipartFile.fromPath(
      //     'background_image',
      //     backgroundImage.path,
      //     contentType: MediaType('image', 'png'),
      //   ),
      // );

      // Send the request
      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      logger.d('Update draft API response status: ${response.statusCode}');
      logger.d('Update draft API response: $responseData');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        logger.d('Successfully updated draft with ID: $draftId');
        return true;
      } else {
        logger.e('Failed to update draft: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      logger.e('Error updating draft: $e');
      return false;
    }
  }
}