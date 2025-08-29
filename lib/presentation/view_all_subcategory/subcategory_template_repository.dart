// lib/presentation/view_all_subcategory/subcategory_template_repository.dart

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'subcategory_template_model.dart';

class SubCategoryTemplateRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  // Fetch templates by subcategory ID
  Future<SubCategoryTemplateResponse> getTemplatesBySubCategory(
    int subCategoryId, {
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final hasConnection = await _isConnected();
      final cacheKey =
          _generateCacheKey('subcategory_${subCategoryId}_page_$page');

      if (hasConnection) {
        return await _fetchAndCacheTemplates(
            subCategoryId, page, pageSize, cacheKey);
      }

      // Use cached data if offline
      final cachedData = _getCachedTemplates(cacheKey);
      return cachedData ?? SubCategoryTemplateResponse(count: 0, results: []);
    } catch (e) {
      debugPrint('Error fetching templates by subcategory: $e');
      final cachedData = _getCachedTemplates(
          _generateCacheKey('subcategory_${subCategoryId}_page_$page'));
      return cachedData ?? SubCategoryTemplateResponse(count: 0, results: []);
    }
  }

  Future<SubCategoryTemplateResponse> _fetchAndCacheTemplates(
      int subCategoryId, int page, int pageSize, String cacheKey) async {
    final url =
        '${AppUrl.baseUrl}/template/?sub_category=$subCategoryId&page=$page&page_size=$pageSize';
    final response = await _apiServices.getApi(url,token:  '');

    if (response != null) {
      final templateResponse = SubCategoryTemplateResponse.fromJson(response);
      if (templateResponse.results.isNotEmpty) {
        await _cacheTemplates(cacheKey, templateResponse);
      }
      return templateResponse;
    }
    return SubCategoryTemplateResponse(count: 0, results: []);
  }

  SubCategoryTemplateResponse? _getCachedTemplates(String cacheKey) {
    try {
      final cachedString = PrefUtils.getString('${cacheKey}_data');
      final cacheTimeStr = PrefUtils.getString('${cacheKey}_time');

      if (cachedString.isNotEmpty && cacheTimeStr.isNotEmpty) {
        final cacheTime = int.tryParse(cacheTimeStr);
        if (cacheTime != null) {
          final now = DateTime.now().millisecondsSinceEpoch;
          if (now - cacheTime < const Duration(hours: 6).inMilliseconds) {
            final Map<String, dynamic> cached = jsonDecode(cachedString);
            return SubCategoryTemplateResponse.fromJson(cached);
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('Cache reading error: $e');
      return null;
    }
  }

  Future<void> _cacheTemplates(
      String cacheKey, SubCategoryTemplateResponse templateResponse) async {
    try {
      final responseJson = {
        'count': templateResponse.count,
        'next': templateResponse.next,
        'previous': templateResponse.previous,
        'results': templateResponse.results
            .map((template) => {
                  'id': template.id,
                  'name': template.name,
                  'description': template.description,
                  'preview_image': template.previewImage,
                  'background_image': template.backgroundImage,
                  'sub_category': {
                    'id': template.subCategory.id,
                    'name': template.subCategory.name,
                  },
                  'category': {
                    'id': template.category.id,
                    'name': template.category.name,
                  },
                  'average_rating': template.averageRating,
                  'likes_count': template.likesCount,
                })
            .toList(),
      };

      await PrefUtils.setString('${cacheKey}_data', jsonEncode(responseJson));
      await PrefUtils.setString(
          '${cacheKey}_time', DateTime.now().millisecondsSinceEpoch.toString());
    } catch (e) {
      debugPrint('Cache writing error: $e');
    }
  }

  String _generateCacheKey(String text) {
    return text
        .toLowerCase()
        .replaceAll(' ', '_')
        .replaceAll(RegExp(r'[^\w\s_]'), '');
  }

  Future<bool> _isConnected() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }
}
