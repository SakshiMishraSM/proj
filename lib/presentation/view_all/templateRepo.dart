// lib/data/repositories/template_repository.dart
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import '../../core/utils/pref_utils.dart';
import '../../data/apiClient/base_api.dart';
import '../home_screen/subCategory/HomeScreenSectionsModel.dart';

class TemplateRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  /// Fetch templates by section_id with pagination
  Future<Map<String, dynamic>> getTemplatesBySection(
      int sectionId, {
        int page = 1,
        int pageSize = 10,
      }) async {
    try {
      final hasConnection = await _isConnected();
      final cacheKey = _generateCacheKey('section_${sectionId}_page_$page');

      if (hasConnection) {
        return await _fetchAndCacheTemplates(sectionId, page, pageSize, cacheKey);
      }

      // Use cached data if offline
      final cachedData = _getCachedTemplates(cacheKey);
      return cachedData ?? {'templates': [], 'total_pages': 0, 'current_page': page};
    } catch (e) {
      debugPrint('Error fetching templates: $e');
      final cachedData = _getCachedTemplates(_generateCacheKey('section_${sectionId}_page_$page'));
      return cachedData ?? {'templates': [], 'total_pages': 0, 'current_page': page};
    }
  }

  Future<Map<String, dynamic>> _fetchAndCacheTemplates(
      int sectionId,
      int page,
      int pageSize,
      String cacheKey
      ) async {
    final url = '${AppUrl.viewAllUrl}?section_id=$sectionId&page=$page';
    final token = PrefUtils.getString(AppConstants.accessToken, '');
    final response = await _apiServices.getApi(url,token: token);

    if (response != null) {
      final count = response['count'] ?? 0;
      final results = response['results'] as List? ?? [];
      final totalPages = (count / pageSize).ceil();

      if (results.isNotEmpty) {
        final templates = results.map((json) => TemplateItem.fromJson(json)).toList();
        await _cacheTemplates(cacheKey, templates);
        return {
          'templates': templates,
          'total_pages': totalPages,
          'current_page': page,
          'total_count': count
        };
      }
    }
    return {'templates': [], 'total_pages': 0, 'current_page': page, 'total_count': 0};
  }

  Map<String, dynamic>? _getCachedTemplates(String cacheKey) {
    try {
      final cachedString = PrefUtils.getString('${cacheKey}_data');
      final cacheTimeStr = PrefUtils.getString('${cacheKey}_time');
      final cachePageStr = PrefUtils.getString('${cacheKey}_page');
      final cacheTotalPagesStr = PrefUtils.getString('${cacheKey}_total_pages');

      if (cachedString.isNotEmpty && cacheTimeStr.isNotEmpty) {
        final cacheTime = int.tryParse(cacheTimeStr);
        if (cacheTime != null) {
          final now = DateTime.now().millisecondsSinceEpoch;
          if (now - cacheTime < const Duration(hours: 24).inMilliseconds) {
            final List cached = jsonDecode(cachedString);
            final templates = cached.map((json) => TemplateItem.fromJson(json)).toList();

            return {
              'templates': templates,
              'total_pages': int.tryParse(cacheTotalPagesStr ?? '0') ?? 0,
              'current_page': int.tryParse(cachePageStr ?? '1') ?? 1,
            };
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('Cache reading error: $e');
      return null;
    }
  }

  Future _cacheTemplates(String cacheKey, List templates) async {
    try {
      final templatesJson = templates.map((template) => {
        'id': template.id,
        'name': template.name,
        'description': template.description,
        'preview_image': template.previewImage,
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
      }).toList();

      await PrefUtils.setString('${cacheKey}_data', jsonEncode(templatesJson));
      await PrefUtils.setString(
          '${cacheKey}_time', DateTime.now().millisecondsSinceEpoch.toString());
      // Store current page and total pages for pagination
      await PrefUtils.setString('${cacheKey}_page',
          (templatesJson.isNotEmpty ? '1' : '0'));
      await PrefUtils.setString('${cacheKey}_total_pages',
          (templatesJson.isNotEmpty ? (templatesJson.length ~/ 10 + 1).toString() : '0'));
    } catch (e) {
      debugPrint('Cache writing error: $e');
    }
  }

  String _generateCacheKey(String text) {
    return text.toLowerCase().replaceAll(' ', '_').replaceAll(RegExp(r'[^\w\s_]'), '');
  }

  Future<bool> _isConnected() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Compatibility method for view_all_logic.dart
  Future<List<TemplateItem>> fetchTemplates({
    int? sectionId,
    int? categoryId,
    int? subCategoryId,
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      // Use sectionId first, then fallback to others
      final effectiveSectionId = sectionId ?? categoryId ?? subCategoryId ?? 1;
      final result = await getTemplatesBySection(effectiveSectionId, page: page, pageSize: pageSize);
      
      final templates = result['templates'] as List<TemplateItem>? ?? [];
      return templates;
    } catch (e) {
      debugPrint('Error in fetchTemplates: $e');
      return [];
    }
  }
}