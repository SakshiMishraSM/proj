// lib/presentation/view_all_subcategory/view_all_subcategory_controller.dart

import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/presentation/view_all_subcategory/subcategory_template_model.dart';
import 'package:nyota_user/presentation/view_all_subcategory/subcategory_template_repository.dart';

class ViewAllSubCategoryController extends GetxController {
  // Logger for debugging
  final logger = Logger();

  // Repository for fetching templates
  final SubCategoryTemplateRepository _repository =
      SubCategoryTemplateRepository();

  // Observable state variables
  final RxList<SubCategoryTemplateItem> templates =
      <SubCategoryTemplateItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  // Pagination variables
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxBool hasMorePages = false.obs;
  final RxBool isLoadingMore = false.obs;

  // Subcategory information
  final RxInt subCategoryId = 0.obs;
  final RxString subCategoryName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadArgumentsAndData();
  }

  /// Loads arguments from navigation and fetches initial data
  void _loadArgumentsAndData() {
    final args = Get.arguments;
    if (args != null) {
      // Extract subcategory information from arguments
      subCategoryId.value = args['subCategoryId'] ?? 0;
      subCategoryName.value = args['subCategoryName'] ?? 'Templates';

      // Log what we're loading
      logger.d(
          'Loading templates for subcategory ID: ${subCategoryId.value}, name: ${subCategoryName.value}');

      // Load templates for this subcategory
      loadTemplates();
    } else {
      // Handle case where no arguments were provided
      hasError.value = true;
      errorMessage.value = 'No subcategory information provided';
      logger.e('No arguments provided to ViewAllSubCategoryController');
    }
  }

  /// Loads templates for the subcategory
  Future<void> loadTemplates() async {
    if (isLoading.value) return; // Prevent multiple simultaneous calls

    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';

      if (subCategoryId.value <= 0) {
        throw Exception('Invalid subcategory ID: ${subCategoryId.value}');
      }

      // Reset pagination to first page
      currentPage.value = 1;

      // Fetch templates from repository
      final response = await _repository.getTemplatesBySubCategory(
        subCategoryId.value,
        page: currentPage.value,
      );

      // Update state with fetched data
      templates.clear();
      templates.addAll(response.results);

      // Calculate total pages
      final totalItems = response.count;
      totalPages.value = (totalItems / 10).ceil(); // 10 items per page
      hasMorePages.value = currentPage.value < totalPages.value;

      logger.d(
          'Loaded ${templates.length} templates for subcategory ${subCategoryId.value}');
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to load templates: ${e.toString()}';
      logger.e('Error loading templates: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Loads the next page of templates
  Future<void> loadMoreTemplates() async {
    if (isLoadingMore.value || !hasMorePages.value) return;

    try {
      isLoadingMore.value = true;

      // Increment page number
      currentPage.value++;

      // Fetch next page of templates
      final response = await _repository.getTemplatesBySubCategory(
        subCategoryId.value,
        page: currentPage.value,
      );

      // Add new templates to the list
      templates.addAll(response.results);

      // Update pagination status
      hasMorePages.value = currentPage.value < totalPages.value;

      logger.d('Loaded more templates, total now: ${templates.length}');
    } catch (e) {
      logger.e('Error loading more templates: $e');
      // Revert page number on error
      currentPage.value--;
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Refreshes the templates
  Future<void> refreshTemplates() async {
    try {
      // Don't set loading to true during refresh to avoid UI flicker
      hasError.value = false;
      errorMessage.value = '';

      await loadTemplates();
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to refresh templates';
      logger.e('Error refreshing templates: $e');
    }
  }

  /// Handles template item tap
  void onTemplateTap(SubCategoryTemplateItem template) {
    logger.d('Tapped on template: ${template.id} - ${template.name}');

    // Navigate to image edit screen with template data
    Get.toNamed('/image-edit', arguments: {
      'templateId': template.id,
      'imageUrl': template.backgroundImage,
      'templateName': template.name,
      'subCategoryId': template.subCategory.id,
      'subCategoryName': template.subCategory.name,
      'categoryId': template.category.id,
      'categoryName': template.category.name,
    });
  }
}
