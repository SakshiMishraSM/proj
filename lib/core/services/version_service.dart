import 'package:flutter/foundation.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'package:package_info_plus/package_info_plus.dart';

class VersionService {
  final NetworkApiServices _apiServices = NetworkApiServices();

  /// Gets the platform-specific API URL for version checking
  static String _getApiUrl(String platform) {
    return '${AppUrl.baseUrl}/masters/android-app-version/';
  }

  /// Fetches the latest version from backend for the specified platform
  Future<Map<String, dynamic>?> fetchLatestVersion(
      String platform, String token) async {
    try {
      final apiUrl = _getApiUrl(platform);
      
      debugPrint('Fetching version for platform: $platform');
      debugPrint('API URL: $apiUrl');
      
      final data = await _apiServices.getApi(apiUrl);
      
      debugPrint('Version API response: $data');
      if (data['results'] is List && (data['results'] as List).isNotEmpty) {
        // Find the result that matches the requested platform
        final results = data['results'] as List;
        
        for (final result in results) {
          if (result['platform'] == platform) {
            debugPrint('Found version for $platform: ${result['version']}');
            return result;
          }
        }
        
        debugPrint('No version data found for platform: $platform');
      } else {
        debugPrint('No results found in API response for platform: $platform');
      }
    } catch (e) {
      debugPrint('Error fetching latest version for $platform: $e');
    }
    return null;
  }

  /// Gets the current app version from package info
  Future<String> getCurrentVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }
}
