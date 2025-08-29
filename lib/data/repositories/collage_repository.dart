import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import '../../core/app_constant.dart';
import '../../core/errors/failures.dart';
import '../../core/services/api_response_handler.dart';
import '../../core/utils/logger_service.dart';
import '../../core/utils/pref_utils.dart';
import '../apiClient/app_url.dart';
import '../apiClient/base_api.dart';
import '../models/collage_api_models.dart';

/// Repository for handling collage-related data operations
/// Implements clean architecture separation of concerns
/// Follows the exact pattern established in CLAUDE.md
class CollageRepository {
  final ApiResponseHandler _responseHandler = ApiResponseHandler();
  final LoggerService _logger = LoggerService();
  final NetworkApiServices _apiServices = NetworkApiServices();

  // Cached data with TTL - following CLAUDE.md pattern
  static const String _templatesKey = 'collage_templates_cache';
  static const Duration _templatesCacheDuration = Duration(hours: 24);

  /// Create a new collage
  Future<CollageApiModel> createCollage({
    required String title,
    String? description,
    required int gridRows,
    required int gridColumns,
    int spacing = 15,
    String backgroundColor = '#FFFFFF',
    int outputWidth = 1920,
    int outputHeight = 1080,
  }) async {
    return _responseHandler.handleApiCall<CollageApiModel>(
      apiCall: () => _createCollageApi(
        title: title,
        description: description,
        gridRows: gridRows,
        gridColumns: gridColumns,
        spacing: spacing,
        backgroundColor: backgroundColor,
        outputWidth: outputWidth,
        outputHeight: outputHeight,
      ),
      onSuccess: (response) {
        final collage = CollageApiModel.fromJson(response);
        _logger.d('Successfully created collage: ${collage.uuid}');
        return collage;
      },
      context: 'Create Collage',
    );
  }

  /// Fetch user's collages with pagination
  Future<CollageListResponse> fetchCollages({
    int page = 1,
    int pageSize = 20,
    String? status,
    String? search,
  }) async {
    return _responseHandler.handleApiCall<CollageListResponse>(
      apiCall: () => _fetchCollagesFromApi(
        page: page,
        pageSize: pageSize,
        status: status,
        search: search,
      ),
      onSuccess: (response) {
        final collageResponse = CollageListResponse.fromJson(response);
        _logger.d('Successfully fetched ${collageResponse.results.length} collages (page $page)');
        return collageResponse;
      },
      context: 'Fetch Collages',
    );
  }

  /// Get specific collage by UUID
  Future<CollageApiModel> getCollage(String uuid) async {
    return _responseHandler.handleApiCall<CollageApiModel>(
      apiCall: () => _getCollageFromApi(uuid),
      onSuccess: (response) {
        final collage = CollageApiModel.fromJson(response);
        _logger.d('Successfully fetched collage: ${collage.uuid}');
        return collage;
      },
      context: 'Get Collage',
    );
  }

  /// Update collage details
  Future<CollageApiModel> updateCollage(
    String uuid,
    Map<String, dynamic> updates,
  ) async {
    return _responseHandler.handleApiCall<CollageApiModel>(
      apiCall: () => _updateCollageApi(uuid, updates),
      onSuccess: (response) {
        final collage = CollageApiModel.fromJson(response);
        _logger.d('Successfully updated collage: ${collage.uuid}');
        return collage;
      },
      context: 'Update Collage',
    );
  }

  /// Delete collage
  Future<bool> deleteCollage(String uuid) async {
    return _responseHandler.handleApiCall<bool>(
      apiCall: () => _deleteCollageApi(uuid),
      onSuccess: (response) {
        _logger.d('Successfully deleted collage: $uuid');
        return true;
      },
      context: 'Delete Collage',
    );
  }

  /// Upload multiple images to a collage
  Future<ImageUploadResponse> uploadImages(
    String collageUuid,
    List<File> imageFiles, {
    String gridLayout = 'auto',
  }) async {
    return _responseHandler.handleApiCall<ImageUploadResponse>(
      apiCall: () => _uploadImagesApi(collageUuid, imageFiles, gridLayout),
      onSuccess: (response) {
        final uploadResponse = ImageUploadResponse.fromJson(response);
        _logger.d('Successfully uploaded ${imageFiles.length} images to collage: $collageUuid');
        return uploadResponse;
      },
      context: 'Upload Images',
    );
  }

  /// Upload image from bytes (for current grid functionality integration)
  Future<CollageImageApiModel> uploadImageFromBytes(
    String collageUuid,
    Uint8List imageBytes,
    String filename, {
    int? gridRow,
    int? gridColumn,
    int? gridPosition,
  }) async {
    return _responseHandler.handleApiCall<CollageImageApiModel>(
      apiCall: () => _uploadImageBytesApi(
        collageUuid,
        imageBytes,
        filename,
        gridRow: gridRow,
        gridColumn: gridColumn,
        gridPosition: gridPosition,
      ),
      onSuccess: (response) {
        final image = CollageImageApiModel.fromJson(response);
        _logger.d('Successfully uploaded image bytes to collage: $collageUuid');
        return image;
      },
      context: 'Upload Image Bytes',
    );
  }

  /// Update image settings
  Future<CollageImageApiModel> updateImage(
    String collageUuid,
    String imageUuid,
    Map<String, dynamic> updates,
  ) async {
    return _responseHandler.handleApiCall<CollageImageApiModel>(
      apiCall: () => _updateImageApi(collageUuid, imageUuid, updates),
      onSuccess: (response) {
        final image = CollageImageApiModel.fromJson(response);
        _logger.d('Successfully updated image: $imageUuid');
        return image;
      },
      context: 'Update Image',
    );
  }

  /// Delete image from collage
  Future<bool> deleteImage(String collageUuid, String imageUuid) async {
    return _responseHandler.handleApiCall<bool>(
      apiCall: () => _deleteImageApi(collageUuid, imageUuid),
      onSuccess: (response) {
        _logger.d('Successfully deleted image: $imageUuid');
        return true;
      },
      context: 'Delete Image',
    );
  }

  /// Process collage to generate final image
  Future<ProcessingResponse> processCollage(
    String uuid, {
    String format = 'JPEG',
    int quality = 95,
    bool applyEffects = true,
  }) async {
    return _responseHandler.handleApiCall<ProcessingResponse>(
      apiCall: () => _processCollageApi(
        uuid,
        format: format,
        quality: quality,
        applyEffects: applyEffects,
      ),
      onSuccess: (response) {
        final processingResponse = ProcessingResponse.fromJson(response);
        _logger.d('Successfully processed collage: $uuid');
        return processingResponse;
      },
      context: 'Process Collage',
    );
  }

  /// Download final collage
  Future<DownloadResponse> downloadCollage(String uuid) async {
    return _responseHandler.handleApiCall<DownloadResponse>(
      apiCall: () => _downloadCollageApi(uuid),
      onSuccess: (response) {
        final downloadResponse = DownloadResponse.fromJson(response);
        _logger.d('Successfully prepared download for collage: $uuid');
        return downloadResponse;
      },
      context: 'Download Collage',
    );
  }

  /// Get collage templates with caching
  Future<TemplateListResponse> getTemplates({
    bool includePremium = true,
    String? gridType,
  }) async {
    // Check cache first - following CLAUDE.md pattern
    final cachedTemplates = await _getCachedTemplates();
    if (cachedTemplates != null && !_isTemplatesCacheExpired()) {
      return cachedTemplates;
    }

    // Fetch from API and cache
    final freshTemplates = await _responseHandler.handleApiCall<TemplateListResponse>(
      apiCall: () => _getTemplatesFromApi(
        includePremium: includePremium,
        gridType: gridType,
      ),
      onSuccess: (response) {
        final templates = TemplateListResponse.fromJson(response);
        _logger.d('Successfully fetched ${templates.results.length} templates');
        _cacheTemplates(templates); // Cache successful response
        return templates;
      },
      context: 'Get Templates',
    );

    return freshTemplates;
  }

  /// Create collage from template
  Future<CollageApiModel> createFromTemplate(
    int templateId, {
    String? title,
    String? description,
  }) async {
    return _responseHandler.handleApiCall<CollageApiModel>(
      apiCall: () => _createFromTemplateApi(
        templateId,
        title: title,
        description: description,
      ),
      onSuccess: (response) {
        final collage = CollageApiModel.fromJson(response);
        _logger.d('Successfully created collage from template: $templateId');
        return collage;
      },
      context: 'Create From Template',
    );
  }

  /// Get user preferences
  Future<CollagePreferencesApiModel> getUserPreferences() async {
    return _responseHandler.handleApiCall<CollagePreferencesApiModel>(
      apiCall: () => _getUserPreferencesApi(),
      onSuccess: (response) {
        final preferences = CollagePreferencesApiModel.fromJson(response);
        _logger.d('Successfully fetched user preferences');
        return preferences;
      },
      context: 'Get User Preferences',
    );
  }

  /// Update user preferences
  Future<CollagePreferencesApiModel> updateUserPreferences(
    Map<String, dynamic> preferences,
  ) async {
    return _responseHandler.handleApiCall<CollagePreferencesApiModel>(
      apiCall: () => _updateUserPreferencesApi(preferences),
      onSuccess: (response) {
        final updatedPreferences = CollagePreferencesApiModel.fromJson(response);
        _logger.d('Successfully updated user preferences');
        return updatedPreferences;
      },
      context: 'Update User Preferences',
    );
  }

  /// Duplicate collage
  Future<CollageApiModel> duplicateCollage(String uuid) async {
    return _responseHandler.handleApiCall<CollageApiModel>(
      apiCall: () => _duplicateCollageApi(uuid),
      onSuccess: (response) {
        final collage = CollageApiModel.fromJson(response);
        _logger.d('Successfully duplicated collage: $uuid -> ${collage.uuid}');
        return collage;
      },
      context: 'Duplicate Collage',
    );
  }

  // Private API call methods - following CLAUDE.md pattern

  Future<dynamic> _createCollageApi({
    required String title,
    String? description,
    required int gridRows,
    required int gridColumns,
    int spacing = 15,
    String backgroundColor = '#FFFFFF',
    int outputWidth = 1920,
    int outputHeight = 1080,
  }) async {
    final token = _getAuthToken();
    final data = {
      'title': title,
      'description': description,
      'grid_rows': gridRows,
      'grid_columns': gridColumns,
      'spacing': spacing,
      'background_color': backgroundColor,
      'output_width': outputWidth,
      'output_height': outputHeight,
    };
    
    return await _apiServices.postApi(data, AppUrl.collageUrl, token);
  }

  Future<dynamic> _fetchCollagesFromApi({
    int page = 1,
    int pageSize = 20,
    String? status,
    String? search,
  }) async {
    final token = _getAuthToken();
    var url = '${AppUrl.collageUrl}?page=$page&page_size=$pageSize';
    
    if (status != null) url += '&status=$status';
    if (search != null) url += '&search=$search';
    
    return await _apiServices.getApi(url, token: token);
  }

  Future<dynamic> _getCollageFromApi(String uuid) async {
    final token = _getAuthToken();
    return await _apiServices.getApi('${AppUrl.collageUrl}$uuid/', token: token);
  }

  Future<dynamic> _updateCollageApi(String uuid, Map<String, dynamic> updates) async {
    final token = _getAuthToken();
    return await _apiServices.putApi(updates, '${AppUrl.collageUrl}$uuid/', token);
  }

  Future<dynamic> _deleteCollageApi(String uuid) async {
    final token = _getAuthToken();
    return await _apiServices.deleteApi('${AppUrl.collageUrl}$uuid/', token);
  }

  Future<dynamic> _uploadImagesApi(
    String collageUuid,
    List<File> imageFiles,
    String gridLayout,
  ) async {
    final token = _getAuthToken();
    final data = <String, dynamic>{
      'grid_layout': gridLayout,
    };
    
    // Add image files to multipart data
    for (int i = 0; i < imageFiles.length; i++) {
      data['images_$i'] = imageFiles[i];
    }
    
    return await _apiServices.postApiMultipart(
      '${AppUrl.collageUrl}$collageUuid/images/upload/',
      data,
      token,
    );
  }

  Future<dynamic> _uploadImageBytesApi(
    String collageUuid,
    Uint8List imageBytes,
    String filename, {
    int? gridRow,
    int? gridColumn,
    int? gridPosition,
  }) async {
    final token = _getAuthToken();
    final data = <String, dynamic>{
      'image_bytes': imageBytes,
      'filename': filename,
      if (gridRow != null) 'grid_row': gridRow,
      if (gridColumn != null) 'grid_column': gridColumn,
      if (gridPosition != null) 'grid_position': gridPosition,
    };
    
    return await _apiServices.postApiMultipart(
      '${AppUrl.collageUrl}$collageUuid/images/',
      data,
      token,
    );
  }

  Future<dynamic> _updateImageApi(
    String collageUuid,
    String imageUuid,
    Map<String, dynamic> updates,
  ) async {
    final token = _getAuthToken();
    return await _apiServices.putApi(
      updates,
      '${AppUrl.collageUrl}$collageUuid/images/$imageUuid/',
      token,
    );
  }

  Future<dynamic> _deleteImageApi(String collageUuid, String imageUuid) async {
    final token = _getAuthToken();
    return await _apiServices.deleteApi(
      '${AppUrl.collageUrl}$collageUuid/images/$imageUuid/',
      token,
    );
  }

  Future<dynamic> _processCollageApi(
    String uuid, {
    required String format,
    required int quality,
    required bool applyEffects,
  }) async {
    final token = _getAuthToken();
    final data = {
      'format': format,
      'quality': quality,
      'apply_effects': applyEffects,
    };
    
    return await _apiServices.postApi(
      data,
      '${AppUrl.collageUrl}$uuid/process/',
      token,
    );
  }

  Future<dynamic> _downloadCollageApi(String uuid) async {
    final token = _getAuthToken();
    return await _apiServices.getApi(
      '${AppUrl.collageUrl}$uuid/download/',
      token: token,
    );
  }

  Future<dynamic> _getTemplatesFromApi({
    bool includePremium = true,
    String? gridType,
  }) async {
    final token = _getAuthToken();
    var url = '${AppUrl.collageTemplatesUrl}?include_premium=$includePremium';
    
    if (gridType != null) url += '&grid_type=$gridType';
    
    return await _apiServices.getApi(url, token: token);
  }

  Future<dynamic> _createFromTemplateApi(
    int templateId, {
    String? title,
    String? description,
  }) async {
    final token = _getAuthToken();
    final data = <String, dynamic>{
      if (title != null) 'title': title,
      if (description != null) 'description': description,
    };
    
    return await _apiServices.postApi(
      data,
      '${AppUrl.collageTemplatesUrl}$templateId/create/',
      token,
    );
  }

  Future<dynamic> _getUserPreferencesApi() async {
    final token = _getAuthToken();
    return await _apiServices.getApi(AppUrl.collagePreferencesUrl, token: token);
  }

  Future<dynamic> _updateUserPreferencesApi(Map<String, dynamic> preferences) async {
    final token = _getAuthToken();
    return await _apiServices.putApi(preferences, AppUrl.collagePreferencesUrl, token);
  }

  Future<dynamic> _duplicateCollageApi(String uuid) async {
    final token = _getAuthToken();
    return await _apiServices.postApi(
      {},
      '${AppUrl.collageUrl}$uuid/duplicate/',
      token,
    );
  }

  // Cache management methods - following CLAUDE.md pattern

  Future<TemplateListResponse?> _getCachedTemplates() async {
    try {
      final jsonString = PrefUtils.getString(_templatesKey, '');
      if (jsonString.isEmpty) return null;
      
      final Map<String, dynamic> cached = json.decode(jsonString);
      return TemplateListResponse.fromJson(cached);
    } catch (e) {
      _logger.w('Failed to get cached templates: $e');
      return null;
    }
  }

  bool _isTemplatesCacheExpired() {
    final cacheTime = PrefUtils.getInt('${_templatesKey}_time', 0);
    final now = DateTime.now().millisecondsSinceEpoch;
    return (now - cacheTime) > _templatesCacheDuration.inMilliseconds;
  }

  void _cacheTemplates(TemplateListResponse templates) {
    try {
      final jsonString = json.encode(templates.toJson());
      PrefUtils.setString(_templatesKey, jsonString);
      PrefUtils.setInt('${_templatesKey}_time', DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      _logger.w('Failed to cache templates: $e');
    }
  }

  // Auth token helper - following CLAUDE.md pattern
  String _getAuthToken() {
    final token = PrefUtils.getString(AppConstants.accessToken, '');
    if (token.isEmpty) {
      throw const AuthFailure(
        message: 'Authentication required. Please login again.',
        code: 'NO_TOKEN',
      );
    }
    return token;
  }
}