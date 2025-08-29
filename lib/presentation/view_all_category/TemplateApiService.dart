// lib/data/services/template_service.dart

import 'package:nyota_user/core/errors/failures.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'package:nyota_user/data/apiClient/app_url.dart';
import 'Template_model.dart';
import 'package:dartz/dartz.dart';

/// Service class for template-related API calls
class TemplateService {
  final BaseApiServices _apiServices;

  TemplateService(this._apiServices);

  /// Fetches template data for a specific category
  Future<Either<Failure, HomeTemplateResponse>> getTemplatesByCategory(
      int categoryId) async {
    try {
      // Build the URL with query parameters
      final url = '${AppUrl.homeSectionUrl}?category_id=$categoryId';

      // Make API call (no token needed for this endpoint)
      final response = await _apiServices.getApi(url,token:  '');

      // Convert response to model
      final templateResponse = HomeTemplateResponse.fromJson(response);
      return Right(templateResponse);
    } catch (e) {
      // Convert exception to failure using existing handler
      return Left(FailureHandler.handleException(e));
    }
  }
}