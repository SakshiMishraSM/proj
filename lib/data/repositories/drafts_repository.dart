import '../../core/app_constant.dart';
import '../../core/errors/failures.dart';
import '../../core/services/api_response_handler.dart';
import '../../core/utils/logger_service.dart';
import '../../core/utils/pref_utils.dart';
import '../apiClient/app_url.dart';
import '../apiClient/base_api.dart';
import '../models/DraftModel.dart';

/// Repository for handling draft-related data operations
/// Implements clean architecture separation of concerns
class DraftsRepository {
  final ApiResponseHandler _responseHandler = ApiResponseHandler();
  final LoggerService _logger = LoggerService();
  final NetworkApiServices _apiServices = NetworkApiServices();

  /// Fetch all drafts for the current user
  Future<DraftsResponse> fetchDrafts() async {
    return _responseHandler.handleApiCall<DraftsResponse>(
      apiCall: () => _fetchDraftsFromApi(),
      onSuccess: (response) {
        final draftsResponse = DraftsResponse.fromJson(response);
        _logger.d('Successfully fetched ${draftsResponse.results.length} drafts');
        return draftsResponse;
      },
      context: 'Fetch Drafts',
    );
  }

  /// Fetch paginated drafts for the current user
  Future<DraftsResponse> fetchDraftsPage({int page = 1, int pageSize = 20}) async {
    return _responseHandler.handleApiCall<DraftsResponse>(
      apiCall: () => _fetchDraftsPageFromApi(page, pageSize),
      onSuccess: (response) {
        final draftsResponse = DraftsResponse.fromJson(response);
        _logger.d('Successfully fetched ${draftsResponse.results.length} drafts (page $page)');
        return draftsResponse;
      },
      context: 'Fetch Drafts Page',
    );
  }

  /// Fetch a specific draft by ID
  Future<String> fetchSpecificDraft(int draftId) async {
    return _responseHandler.handleApiCall<String>(
      apiCall: () => _fetchSpecificDraftFromApi(draftId),
      onSuccess: (response) {
        final backgroundImage = response['background_image'] as String;
        _logger.d('Successfully fetched draft $draftId with background: $backgroundImage');
        return backgroundImage;
      },
      context: 'Fetch Specific Draft',
    );
  }

  /// Fetch complete draft data by ID
  Future<Map<String, dynamic>> fetchFullDraftData(int draftId) async {
    return _responseHandler.handleApiCall<Map<String, dynamic>>(
      apiCall: () => _fetchSpecificDraftFromApi(draftId),
      onSuccess: (response) {
        _logger.d('Successfully fetched full draft data for $draftId');
        return response as Map<String, dynamic>;
      },
      context: 'Fetch Full Draft Data',
    );
  }

  /// Delete a draft by ID
  Future<bool> deleteDraft(int draftId) async {
    return _responseHandler.handleApiCall<bool>(
      apiCall: () => _deleteDraftFromApi(draftId),
      onSuccess: (response) {
        _logger.d('Successfully deleted draft $draftId');
        return true;
      },
      context: 'Delete Draft',
    );
  }

  /// Save a new draft
  Future<bool> saveDraft(Map<String, dynamic> draftData) async {
    return _responseHandler.handleApiCall<bool>(
      apiCall: () => _saveDraftToApi(draftData),
      onSuccess: (response) {
        _logger.d('Successfully saved draft');
        return true;
      },
      context: 'Save Draft',
    );
  }

  /// Private method to make the actual API call for fetching drafts
  Future<dynamic> _fetchDraftsFromApi() async {
    final token = _getAuthToken();
    final url = '${AppUrl.baseUrl}/design/?page_size=20';
    
    return await _apiServices.getApi(url, token: token);
  }

  /// Private method to fetch paginated drafts
  Future<dynamic> _fetchDraftsPageFromApi(int page, int pageSize) async {
    final token = _getAuthToken();
    final url = '${AppUrl.baseUrl}/design/?page=$page&page_size=$pageSize';
    
    return await _apiServices.getApi(url, token: token);
  }

  /// Private method to fetch specific draft
  Future<dynamic> _fetchSpecificDraftFromApi(int draftId) async {
    final token = _getAuthToken();
    final url = '${AppUrl.baseUrl}/design/$draftId';
    
    return await _apiServices.getApi(url, token: token);
  }

  /// Private method to delete draft
  Future<dynamic> _deleteDraftFromApi(int draftId) async {
    final token = _getAuthToken();
    final url = '${AppUrl.baseUrl}/design/$draftId';
    
    return await _apiServices.deleteApi(url, token);
  }

  /// Private method to save draft to API
  Future<dynamic> _saveDraftToApi(Map<String, dynamic> draftData) async {
    final token = _getAuthToken();
    final url = '${AppUrl.baseUrl}/design/';
    
    return await _apiServices.postApi(draftData, url, token);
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

}