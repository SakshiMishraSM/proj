import 'package:flutter/foundation.dart';

import '../../../core/app_constant.dart';
import '../../../data/apiClient/base_api.dart';
import '../../../data/apiClient/app_url.dart';
import '../../../core/errors/failures.dart';
import '../../../core/utils/pref_utils.dart';
import 'dart:convert';
import 'servicesModel.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ServiceRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();
  static const String _cacheKey = 'services_cache';
  static const String _cacheTimeKey = 'services_cache_time';
  static const Duration _cacheDuration = Duration(hours: 24);

  Future<List<Service>> getServices() async {
    try {
      final hasConnection = await _isConnected();
      if (hasConnection) {
        return await _fetchAndCacheServices();
      }

      // Use cached data if offline
      final cachedData = _getCachedServices();
      if (cachedData != null) {
        return cachedData;
      }

      throw const ServerFailure(
          message: 'No Internet and no cached data available');
    } catch (e) {
      final cachedData = _getCachedServices();
      if (cachedData != null) {
        return cachedData;
      }
      if (e is Failure) rethrow;
      throw FailureHandler.handleException(e);
    }
  }

  Future<List<Service>> _fetchAndCacheServices() async {
    String token = PrefUtils.getString(AppConstants.accessToken);
    final response = await _apiServices.getApi(AppUrl.serviceUrl, token: token);
    if (response != null) {
      final serviceResponse = ServiceResponse.fromJson(response);
      await _cacheServices(serviceResponse.results);
      return serviceResponse.results;
    } else {
      throw const ServerFailure(message: 'Failed to fetch services');
    }
  }

  List<Service>? _getCachedServices() {
    try {
      final cachedString = PrefUtils.getString(_cacheKey);
      final cacheTimeStr = PrefUtils.getString(_cacheTimeKey);

      if (cachedString.isNotEmpty && cacheTimeStr.isNotEmpty) {
        final cacheTime = int.tryParse(cacheTimeStr);
        if (cacheTime != null) {
          final now = DateTime.now().millisecondsSinceEpoch;
          if (now - cacheTime < _cacheDuration.inMilliseconds) {
            final List<dynamic> cached = jsonDecode(cachedString);
            return cached.map((item) => Service.fromJson(item)).toList();
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('Cache reading error: $e');
      return null;
    }
  }

  Future<void> _cacheServices(List<Service> services) async {
    try {
      final servicesJson = services.map((service) => service.toJson()).toList();
      await PrefUtils.setString(_cacheKey, jsonEncode(servicesJson));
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
}
