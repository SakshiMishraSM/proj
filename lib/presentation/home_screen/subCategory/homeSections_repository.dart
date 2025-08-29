// lib/data/repositories/home_section_repository.dart
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';

import '../../../core/utils/pref_utils.dart';
import '../../../data/apiClient/base_api.dart';
import 'HomeScreenSectionsModel.dart';

class HomeSectionRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();
  String token = PrefUtils.getString(AppConstants.accessToken);

  Future<HomeSectionResponse> getHomeSections() async {
    try {
      final hasConnection = await _isConnected();

      if (hasConnection) {
        return await _fetchAndCacheSections();
      }

      // Use cached data if offline
      return _getCachedSections() ?? HomeSectionResponse(sections: {});
    } catch (e) {
      debugPrint('Error in getHomeSections: $e');
      return _getCachedSections() ?? HomeSectionResponse(sections: {});
    }
  }

  Future<HomeSectionResponse> _fetchAndCacheSections() async {
    String token = PrefUtils.getString(AppConstants.accessToken);
    debugPrint('Fetching home sections with token: $token');
    final response = await _apiServices.getApi(AppUrl.homeSectionUrl, token: token);

    if (response != null) {
      final homeSectionResponse = HomeSectionResponse.fromJson(response);
      await _cacheSections(response);

      // Also cache individual sections for separate use
      await _cacheIndividualSections(homeSectionResponse.sections);

      return homeSectionResponse;
    }
    return HomeSectionResponse(sections: {});
  }

  HomeSectionResponse? _getCachedSections() {
    try {
      // Generate a main cache key for the entire response
      final mainCacheKey = _generateCacheKey("home_sections_main");
      final cachedString = PrefUtils.getString(mainCacheKey);
      final cacheTimeStr = PrefUtils.getString('${mainCacheKey}_time');

      if (cachedString.isNotEmpty && cacheTimeStr.isNotEmpty) {
        final cacheTime = int.tryParse(cacheTimeStr);
        if (cacheTime != null) {
          final now = DateTime.now().millisecondsSinceEpoch;
          if (now - cacheTime < const Duration(hours: 24).inMilliseconds) {
            final Map<String, dynamic> cached = jsonDecode(cachedString);
            return HomeSectionResponse.fromJson(cached);
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('Cache reading error: $e');
      return null;
    }
  }

  Future<void> _cacheSections(Map<String, dynamic> data) async {
    try {
      // Generate a main cache key for the entire response
      final mainCacheKey = _generateCacheKey("home_sections_main");
      await PrefUtils.setString(mainCacheKey, jsonEncode(data));
      await PrefUtils.setString(
          '${mainCacheKey}_time', DateTime.now().millisecondsSinceEpoch.toString());
    } catch (e) {
      debugPrint('Cache writing error: $e');
    }
  }

  // Cache individual sections for separate retrieval
  Future<void> _cacheIndividualSections(Map<String, HomeSection> sections) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch.toString();

      for (var entry in sections.entries) {
        final sectionName = entry.key;
        final section = entry.value;

        // Generate a cache key from the section name
        final sectionCacheKey = _generateCacheKey(sectionName);

        // Cache section data
        final sectionData = {
          'section_id': section.sectionId,
          'data': section.data.map((item) => {
            'id': item.id,
            'name': item.name,
            'description': item.description,
            'preview_image': item.previewImage,
            'sub_category': {
              'id': item.subCategory.id,
              'name': item.subCategory.name,
            },
            'category': {
              'id': item.category.id,
              'name': item.category.name,
            },
            'average_rating': item.averageRating,
            'likes_count': item.likesCount,
          }).toList(),
        };

        await PrefUtils.setString(sectionCacheKey, jsonEncode(sectionData));
        await PrefUtils.setString('${sectionCacheKey}_time', now);
      }
    } catch (e) {
      debugPrint('Error caching individual sections: $e');
    }
  }

  // Generate a consistent cache key from a string
  String _generateCacheKey(String text) {
    // Sanitize the text for use as a key
    return 'section_${text.toLowerCase().replaceAll(' ', '_').replaceAll(RegExp(r'[^\w\s_]'), '')}';
  }

  Future<bool> _isConnected() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }
}