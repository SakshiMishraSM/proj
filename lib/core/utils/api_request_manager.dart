import 'dart:async';
import 'package:flutter/foundation.dart';

/// API Request Manager to prevent duplicate calls and implement intelligent caching
/// Solves the issue of multiple simultaneous API calls causing frame drops
class ApiRequestManager {
  static final ApiRequestManager _instance = ApiRequestManager._internal();
  factory ApiRequestManager() => _instance;
  ApiRequestManager._internal();

  // Active requests to prevent duplicates
  static final Map<String, Future> _activeRequests = {};
  
  // Simple in-memory cache with TTL
  static final Map<String, _CacheEntry> _cache = {};
  
  // Default cache TTL (Time To Live) in minutes
  static const int _defaultCacheTTL = 5;
  
  // Maximum cache size to prevent memory leaks
  static const int _maxCacheSize = 100;

  /// Deduplicates API requests by key and caches results
  /// If same request is in progress, returns the existing Future
  /// If cached data exists and is fresh, returns cached data
  static Future<T> deduplicate<T>(
    String requestKey,
    Future<T> Function() request, {
    int cacheTTLMinutes = _defaultCacheTTL,
    bool useCache = true,
  }) async {
    // Check cache first if enabled
    if (useCache && _cache.containsKey(requestKey)) {
      final cachedEntry = _cache[requestKey]!;
      if (!cachedEntry.isExpired) {
        debugPrint('📦 Cache HIT for: $requestKey');
        return cachedEntry.data as T;
      } else {
        // Remove expired cache entry
        _cache.remove(requestKey);
        debugPrint('🗑️ Cache EXPIRED for: $requestKey');
      }
    }

    // Check if request is already in progress
    if (_activeRequests.containsKey(requestKey)) {
      debugPrint('🔄 Request DEDUPED for: $requestKey');
      return _activeRequests[requestKey] as Future<T>;
    }

    debugPrint('🚀 New request for: $requestKey');

    // Create new request
    final future = request();
    _activeRequests[requestKey] = future;

    try {
      final result = await future;
      
      // Cache the result if caching is enabled
      if (useCache) {
        // Ensure cache doesn't exceed max size
        _ensureCacheSize();
        
        _cache[requestKey] = _CacheEntry(
          data: result,
          expiry: DateTime.now().add(Duration(minutes: cacheTTLMinutes)),
        );
        debugPrint('💾 Cached result for: $requestKey');
      }
      
      return result;
    } catch (e) {
      debugPrint('❌ Request failed for: $requestKey - $e');
      rethrow;
    } finally {
      // Always remove from active requests when done
      _activeRequests.remove(requestKey);
    }
  }

  /// Clears cache for specific key or all cache
  static void clearCache([String? key]) {
    if (key != null) {
      _cache.remove(key);
      debugPrint('🧹 Cleared cache for: $key');
    } else {
      _cache.clear();
      debugPrint('🧹 Cleared all cache');
    }
  }

  /// Gets cache statistics for debugging
  static Map<String, dynamic> getCacheStats() {
    final now = DateTime.now();
    final validEntries = _cache.values.where((entry) => !entry.isExpired).length;
    final expiredEntries = _cache.length - validEntries;
    
    return {
      'total_entries': _cache.length,
      'valid_entries': validEntries,
      'expired_entries': expiredEntries,
      'active_requests': _activeRequests.length,
    };
  }

  /// Cleanup expired cache entries
  static void cleanupExpiredCache() {
    final keysToRemove = <String>[];
    
    _cache.forEach((key, entry) {
      if (entry.isExpired) {
        keysToRemove.add(key);
      }
    });
    
    for (final key in keysToRemove) {
      _cache.remove(key);
    }
    
    if (keysToRemove.isNotEmpty) {
      debugPrint('🧹 Cleaned up ${keysToRemove.length} expired cache entries');
    }
  }

  /// Ensure cache size doesn't exceed maximum limit
  static void _ensureCacheSize() {
    if (_cache.length >= _maxCacheSize) {
      // First, remove expired entries
      cleanupExpiredCache();
      
      // If still over limit, remove oldest entries (LRU-like behavior)
      if (_cache.length >= _maxCacheSize) {
        final sortedEntries = _cache.entries.toList()
          ..sort((a, b) => a.value.expiry.compareTo(b.value.expiry));
        
        final entriesToRemove = _cache.length - _maxCacheSize + 10; // Remove extra for efficiency
        for (int i = 0; i < entriesToRemove && i < sortedEntries.length; i++) {
          _cache.remove(sortedEntries[i].key);
        }
        
        debugPrint('🧹 Cache size limit reached. Removed $entriesToRemove oldest entries');
      }
    }
  }
}

/// Internal cache entry with expiry time
class _CacheEntry {
  final dynamic data;
  final DateTime expiry;

  _CacheEntry({required this.data, required this.expiry});

  bool get isExpired => DateTime.now().isAfter(expiry);
}

/// Request key generators for common API endpoints
class RequestKeys {
  static const String categories = 'api_categories';
  static const String services = 'api_services';
  static const String homeSections = 'api_home_sections';
  static const String lastEdit = 'api_last_edit';
  static const String profile = 'api_profile';
  
  /// Generate key with parameters
  static String withParams(String baseKey, Map<String, dynamic>? params) {
    if (params == null || params.isEmpty) {
      return baseKey;
    }
    
    final sortedParams = Map.fromEntries(
      params.entries.toList()..sort((a, b) => a.key.compareTo(b.key))
    );
    
    final paramString = sortedParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
        
    return '${baseKey}_$paramString';
  }
}