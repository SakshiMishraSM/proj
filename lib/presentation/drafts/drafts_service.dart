import 'package:logger/logger.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'package:nyota_user/data/models/DraftModel.dart';
import 'package:flutter/material.dart';

/// Service class for handling draft-related API requests
class DraftsService {
  final logger = Logger();
  final NetworkApiServices _apiServices = NetworkApiServices();

  /// Fetches all drafts for the current user
  Future<DraftsResponse> fetchDrafts({BuildContext? context}) async {
    try {
      logger.d('Fetching drafts from API');

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found');
        throw Exception('Authentication token not found, please login again');
      }

      // Use base API service instead of direct HTTP
      final url = '${AppUrl.baseUrl}/design/?page_size=20';
      final responseData = await _apiServices.getApi(url, token: token, context: context);
      
      final draftsResponse = DraftsResponse.fromJson(responseData);
      logger.d('Successfully fetched ${draftsResponse.results.length} drafts');
      return draftsResponse;
    } catch (e) {
      logger.e('Error fetching drafts: $e');
      throw Exception('Error fetching drafts: $e');
    }
  }

  /// Fetches paginated drafts for the current user
  Future<DraftsResponse> fetchDraftsPage({int page = 1, int pageSize = 20, BuildContext? context}) async {
    try {
      logger.d('Fetching drafts page $page from API');

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found');
        throw Exception('Authentication token not found, please login again');
      }

      // Use base API service with pagination
      final url = '${AppUrl.baseUrl}/design/?page=$page&page_size=$pageSize';
      final responseData = await _apiServices.getApi(url, token: token, context: context);
      
      final draftsResponse = DraftsResponse.fromJson(responseData);
      logger.d('Successfully fetched ${draftsResponse.results.length} drafts (page $page)');
      return draftsResponse;
    } catch (e) {
      logger.e('Error fetching drafts page: $e');
      throw Exception('Error fetching drafts page: $e');
    }
  }

  Future<String> fetchSpecificDraft(int draftId) async {
    try {
      logger.d('Fetching specific draft $draftId from API');

      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      if (token.isEmpty) {
        logger.e('Authentication token not found');
        throw Exception('Authentication token not found, please login again');
      }

      // Use base API service
      final url = '${AppUrl.baseUrl}/design/$draftId';
      final responseData = await _apiServices.getApi(url, token: token);
      
      String backgroundImage = responseData['background_image'];
      return backgroundImage;
    } catch (e) {
      logger.e('Error fetching specific draft: $e');
      throw Exception('Error fetching specific draft: $e');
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

      // Use base API service
      final url = '${AppUrl.baseUrl}/design/$draftId';
      await _apiServices.deleteApi(url, token);
      
      logger.d('Successfully deleted draft with ID: $draftId');
      return true;
    } catch (e) {
      logger.e('Error deleting draft: $e');
      throw Exception('Error deleting draft: $e');
    }
  }
}
