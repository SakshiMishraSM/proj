import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/app_constant.dart';
import '../../core/errors/failures.dart';
import '../../core/services/api_response_handler.dart';
import '../../core/utils/logger_service.dart';
import '../../core/utils/pref_utils.dart';
import '../apiClient/app_url.dart';
import '../apiClient/base_api.dart';
import '../models/notification_models.dart';

class NotificationsRepository {
  final ApiResponseHandler _responseHandler = ApiResponseHandler();
  final LoggerService _logger = LoggerService();
  final NetworkApiServices _apiServices = NetworkApiServices();

  static const String _cacheKey = 'notifications_cache';
  static const String _cacheTimeKey = 'notifications_cache_time';
  static const Duration _cacheDuration = Duration(hours: 1);

  Future<NotificationResponse> fetchNotifications() async {
    try {
      final cachedData = await _getCachedNotifications();
      if (cachedData != null && !(await _isCacheExpired())) {
        _logger.d('Using cached notifications data');
        return cachedData;
      }

      _logger.d('Fetching notifications from API');
      return _responseHandler.handleApiCall<NotificationResponse>(
        apiCall: () => _fetchNotificationsFromApi(),
        onSuccess: (response) {
          final notificationResponse = NotificationResponse.fromJson(response);
          _logger.d('Successfully fetched ${notificationResponse.results.length} notifications');
          
          _cacheNotifications(notificationResponse);
          return notificationResponse;
        },
        context: 'Fetch Notifications',
      );
    } catch (e) {
      _logger.e('Error in fetchNotifications: $e');
      
      final cachedData = await _getCachedNotifications();
      if (cachedData != null) {
        _logger.d('API failed, returning cached data');
        return cachedData;
      }
      
      rethrow;
    }
  }

  Future<NotificationResponse> refreshNotifications() async {
    _logger.d('Force refreshing notifications from API');
    await _clearCache();
    
    return _responseHandler.handleApiCall<NotificationResponse>(
      apiCall: () => _fetchNotificationsFromApi(),
      onSuccess: (response) {
        final notificationResponse = NotificationResponse.fromJson(response);
        _logger.d('Successfully refreshed ${notificationResponse.results.length} notifications');
        
        _cacheNotifications(notificationResponse);
        return notificationResponse;
      },
      context: 'Refresh Notifications',
    );
  }

  Future<dynamic> _fetchNotificationsFromApi() async {
    final url = AppUrl.notificationsUrl;
    _logger.d('Making API call to: $url');
    
    return await _apiServices.getApi(url);
  }

  Future<void> _cacheNotifications(NotificationResponse notifications) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = jsonEncode(notifications.toJson());
      await prefs.setString(_cacheKey, jsonData);
      await prefs.setInt(_cacheTimeKey, DateTime.now().millisecondsSinceEpoch);
      _logger.d('Notifications cached successfully');
    } catch (e) {
      _logger.w('Failed to cache notifications: $e');
    }
  }

  Future<NotificationResponse?> _getCachedNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = prefs.getString(_cacheKey);
      if (jsonData != null) {
        final decodedData = jsonDecode(jsonData);
        return NotificationResponse.fromJson(decodedData);
      }
    } catch (e) {
      _logger.w('Failed to get cached notifications: $e');
      await _clearCache();
    }
    return null;
  }

  Future<bool> _isCacheExpired() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheTime = prefs.getInt(_cacheTimeKey) ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      final timeDifference = now - cacheTime;
      final isExpired = timeDifference > _cacheDuration.inMilliseconds;
      
      if (isExpired) {
        _logger.d('Notifications cache expired');
      }
      
      return isExpired;
    } catch (e) {
      _logger.w('Error checking cache expiration: $e');
      return true;
    }
  }

  Future<void> _clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
      await prefs.remove(_cacheTimeKey);
      _logger.d('Notifications cache cleared');
    } catch (e) {
      _logger.w('Failed to clear cache: $e');
    }
  }

  Future<void> clearAllCache() async {
    await _clearCache();
  }
}