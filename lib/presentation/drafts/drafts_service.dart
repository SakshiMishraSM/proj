import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:nyota_user/data/models/DraftModel.dart';

/// Service class for handling draft-related API requests
class DraftsService {
  final logger = Logger();

  /// Fetches all drafts for the current user
  Future<DraftsResponse> fetchDrafts() async {
    try {
      logger.d('Fetching drafts from API');

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found');
        throw Exception('Authentication token not found, please login again');
      }

      // Prepare the API request
      final response = await http.get(
        Uri.parse('${AppUrl.baseUrl}/design/?page_size=210'),
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      logger.d('Drafts API response status: ${response.statusCode}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Parse the response data
        final responseData = jsonDecode(response.body);
        final draftsResponse = DraftsResponse.fromJson(responseData);

        logger
            .d('Successfully fetched ${draftsResponse.results.length} drafts');
        return draftsResponse;
      } else {
        // Handle error responses
        logger.e('Failed to fetch drafts: ${response.statusCode}');
        throw Exception('Failed to fetch drafts: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error fetching drafts: $e');
      throw Exception('Error fetching drafts: $e');
    }
  }


  Future<String> fetchSpecificDraft(int draftId)async {
    try {
      logger.d('Fetching drafts from API');

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found');
        throw Exception('Authentication token not found, please login again');
      }

      // Prepare the API request
      final response = await http.get(
        Uri.parse('${AppUrl.baseUrl}/design/${draftId}'),
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      logger.d('Drafts API response status: ${response.statusCode}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Parse the response data
        final responseData = jsonDecode(response.body);
        String backgroundImage = responseData['background_image'];

        return backgroundImage;
      } else {
        // Handle error responses
        logger.e('Failed to fetch drafts: ${response.statusCode}');
        throw Exception('Failed to fetch drafts: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error fetching drafts: $e');
      throw Exception('Error fetching drafts: $e');
    }
  }

  /// Deletes a draft by ID
  Future<bool> deleteDraft(int draftId) async {
    try {
      logger.d('Deleting draft with ID: $draftId');

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found');
        throw Exception('Authentication token not found, please login again');
      }

      // Prepare the API request
      final response = await http.delete(
        Uri.parse('${AppUrl.baseUrl}/design/$draftId'),
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      print(response.body);

      logger.d('Delete draft response status: ${response.statusCode}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        logger.d('Successfully deleted draft with ID: $draftId');
        return true;
      } else {
        // Handle error responses
        logger.e('Failed to delete draft: ${response.statusCode}');
        throw Exception('Failed to delete draft: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error deleting draft: $e');
      throw Exception('Error deleting draft: $e');
    }
  }
}
