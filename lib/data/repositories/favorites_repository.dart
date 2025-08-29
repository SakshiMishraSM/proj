import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/app_constant.dart';
import '../../core/errors/failures.dart';
import '../../core/services/api_response_handler.dart';
import '../../core/utils/logger_service.dart';
import '../../core/utils/pref_utils.dart';
import '../apiClient/app_url.dart';
import '../../presentation/favorites/favorites_state.dart';

/// Repository for handling favorites-related data operations
/// Implements clean architecture separation of concerns
class FavoritesRepository {
  final ApiResponseHandler _responseHandler = ApiResponseHandler();
  final LoggerService _logger = LoggerService();

  /// Fetch all favorite templates for the current user
  Future<List<FavoriteTemplate>> fetchFavorites() async {
    return _responseHandler.handleApiCall<List<FavoriteTemplate>>(
      apiCall: () => _fetchFavoritesFromApi(),
      onSuccess: (response) {
        final results = response['results'] as List<dynamic>;
        final favorites = results
            .map((item) => FavoriteTemplate.fromJson(item))
            .toList();
        
        _logger.d('Successfully fetched ${favorites.length} favorites');
        return favorites;
      },
      context: 'Fetch Favorites',
    );
  }

  /// Remove a template from favorites
  Future<bool> removeFavorite(int templateId) async {
    return _responseHandler.handleApiCall<bool>(
      apiCall: () => _removeFavoriteFromApi(templateId),
      onSuccess: (response) {
        _logger.d('Successfully removed favorite $templateId');
        return true;
      },
      context: 'Remove Favorite',
    );
  }

  /// Add a template to favorites
  Future<bool> addFavorite(int templateId) async {
    return _responseHandler.handleApiCall<bool>(
      apiCall: () => _addFavoriteToApi(templateId),
      onSuccess: (response) {
        _logger.d('Successfully added favorite $templateId');
        return true;
      },
      context: 'Add Favorite',
    );
  }

  /// Batch remove multiple favorites
  Future<List<bool>> removeFavorites(List<int> templateIds) async {
    final List<Future<bool>> futures = templateIds
        .map((id) => removeFavorite(id).catchError((_) => false))
        .toList();
    
    return await Future.wait(futures);
  }

  /// Private method to fetch favorites from API
  Future<dynamic> _fetchFavoritesFromApi() async {
    final token = _getAuthToken();
    
    final response = await http.get(
      Uri.parse('${AppUrl.baseUrl}/template/favourite?page_size=1200'),
      headers: {
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    return _handleHttpResponse(response);
  }

  /// Private method to remove favorite from API
  Future<dynamic> _removeFavoriteFromApi(int templateId) async {
    final token = _getAuthToken();
    
    final response = await http.delete(
      Uri.parse('${AppUrl.baseUrl}/template/unfavourite/$templateId'),
      headers: {
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    return _handleHttpResponse(response);
  }

  /// Private method to add favorite to API
  Future<dynamic> _addFavoriteToApi(int templateId) async {
    final token = _getAuthToken();
    
    final response = await http.post(
      Uri.parse('${AppUrl.baseUrl}/template/favourite/$templateId'),
      headers: {
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    return _handleHttpResponse(response);
  }

  /// Get authentication token from preferences
  String _getAuthToken() {
    final token = PrefUtils.getString(AppConstants.accessToken, '');
    if (token.isEmpty) {
      _logger.e('Authentication token not found');
      throw AuthFailure(
        message: 'Authentication required. Please login again.',
        code: 'NO_TOKEN',
      );
    }
    return token;
  }

  /// Handle HTTP response and convert to appropriate exceptions
  dynamic _handleHttpResponse(http.Response response) {
    _logger.d('HTTP Response: ${response.statusCode}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      _logger.e('Authentication failed: ${response.statusCode}');
      throw AuthFailure(
        message: 'Authentication failed. Please login again.',
        code: '401',
        error: response.body,
      );
    } else if (response.statusCode >= 500) {
      _logger.e('Server error: ${response.statusCode}');
      throw ServerFailure(
        message: 'Server is currently down. Please try again later.',
        code: response.statusCode.toString(),
        error: response.body,
      );
    } else if (response.statusCode >= 400) {
      _logger.e('Client error: ${response.statusCode}');
      throw ApiFailure(
        message: 'Request failed. Please check your input and try again.',
        statusCode: response.statusCode,
        error: response.body,
      );
    } else {
      _logger.e('Unexpected status code: ${response.statusCode}');
      throw ServerFailure(
        message: 'An unexpected error occurred. Please try again.',
        code: response.statusCode.toString(),
        error: response.body,
      );
    }
  }
}