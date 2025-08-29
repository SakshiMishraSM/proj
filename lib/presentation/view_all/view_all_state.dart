// lib/presentation/view_all/view_all_state.dart
import 'package:get/get.dart';

import '../home_screen/subCategory/HomeScreenSectionsModel.dart';

class View_allState {
  // Section information
  final RxInt sectionId = 0.obs;
  final RxString sectionName = ''.obs;

  // Template data
  final RxList<TemplateItem> templates = <TemplateItem>[].obs;

  // Pagination
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 0.obs;
  final RxBool hasMoreTemplates = true.obs;

  // Loading and error states
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString error = ''.obs;
  final RxBool isConnected = true.obs;

  // Filter states
  final RxnInt categoryId = RxnInt();
  final RxnInt subCategoryId = RxnInt();

  // Favorites tracking
  final RxSet favoriteIds = <dynamic>{}.obs;

  View_allState() {
    // Initialize with data from navigation arguments if available
    final args = Get.arguments;
    if (args != null) {
      if (args['sectionId'] != null) sectionId.value = args['sectionId'];
      if (args['sectionName'] != null) sectionName.value = args['sectionName'];
    }
  }
}