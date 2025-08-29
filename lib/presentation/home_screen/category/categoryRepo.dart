import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import '../../../core/errors/failures.dart';
import '../../../core/utils/pref_utils.dart';
import '../../../data/apiClient/app_url.dart';
import 'categoryModel.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class CategoryRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();
  static const String _cacheKey = 'categories_cache';
  static const String _cacheTimeKey = 'categories_cache_time';
  static const Duration _cacheDuration = Duration(hours: 24);

  Future<List<Category>> getCategories() async {
    try {
      final hasConnection = await _isConnected();
      if (hasConnection) {
        return await _fetchAndCacheCategories();
      }

      // Use cached data if offline
      final cachedData = _getCachedCategories();
      if (cachedData != null) {
        return cachedData;
      }

      throw const ServerFailure(
          message: 'No Internet and no cached data available');
    } catch (e) {
      final cachedData = _getCachedCategories();
      if (cachedData != null) {
        return cachedData;
      }
      if (e is Failure) rethrow;
      throw FailureHandler.handleException(e);
    }
  }

  Future<List<Category>> _fetchAndCacheCategories() async {
    String token = PrefUtils.getString(AppConstants.accessToken);
    final response = await _apiServices.getApi(AppUrl.categoryUrl, token: token);
    if (response != null) {
      clearCache();
      final categoryResponse = CategoryResponse.fromJson(response);
      await _cacheCategories(categoryResponse.results);
      return categoryResponse.results;
    } else {
      throw const ServerFailure(message: 'Failed to fetch categories');
    }
  }

  List<Category>? _getCachedCategories() {
    try {
      final cachedString = PrefUtils.getString(_cacheKey);
      final cacheTimeStr = PrefUtils.getString(_cacheTimeKey);

      if (cachedString.isNotEmpty && cacheTimeStr.isNotEmpty) {
        final cacheTime = int.tryParse(cacheTimeStr);
        if (cacheTime != null) {
          final now = DateTime.now().millisecondsSinceEpoch;
          if (now - cacheTime < _cacheDuration.inMilliseconds) {
            final List<dynamic> cached = jsonDecode(cachedString);
            return cached.map((item) => Category.fromJson(item)).toList();
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('Cache reading error: $e');
      return null;
    }
  }

  Future<void> _cacheCategories(List<Category> categories) async {
    try {
      final categoryJson = categories.map((cat) => cat.toJson()).toList();
      await PrefUtils.setString(_cacheKey, jsonEncode(categoryJson));
      await PrefUtils.setString(
          _cacheTimeKey, DateTime.now().millisecondsSinceEpoch.toString());
    } catch (e) {
      debugPrint('Cache writing error: $e');
    }
  }

  Future<bool> _isConnected() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Clear cache method (useful for testing or forced refresh)
  Future<void> clearCache() async {
    await PrefUtils.setString(_cacheKey, '');
    await PrefUtils.setString(_cacheTimeKey, '');
  }
}
