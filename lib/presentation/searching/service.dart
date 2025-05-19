// lib/data/services/search_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/app_constant.dart';
import '../../core/utils/pref_utils.dart';
import '../../data/apiClient/app_url.dart';
import 'searchingModel.dart';

class SearchService {
  static const String baseUrl = 'http://nyota-backend-env.eba-z6aivmhx.ap-south-1.elasticbeanstalk.com/api/template/';

  // Method to search templates
  Future<TemplateResponse> searchTemplates({
    required String query,
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      // Get auth token from shared preferences
      final token = PrefUtils.getString(AppConstants.accessToken, '');

      // Build URL with query parameters
      final Uri uri = Uri.parse('${AppUrl.baseUrl}/template/').replace(
        queryParameters: {
          'search': query,
          'page': page.toString(),
          'page_size': pageSize.toString(),
        },
      );

      // Make API request
      final response = await http.get(
        uri,
        headers: {
          'accept': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );

      // Check if request was successful
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final Map<String, dynamic> data = json.decode(response.body);
        return TemplateResponse.fromJson(data);
      } else {
        throw Exception('Failed to search templates: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error searching templates: $e');
    }
  }
}