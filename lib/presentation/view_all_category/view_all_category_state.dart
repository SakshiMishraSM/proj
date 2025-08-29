// lib/presentation/view_all_category/view_all_category_state.dart

import 'package:get/get.dart';

import 'Template_model.dart';

class View_all_categoryState {
  // Reactive variables
  RxBool isLoading = false.obs;
  RxBool hasError = false.obs;
  RxString errorMessage = ''.obs;

  // Data variables
  Rx<HomeTemplateResponse?> templateResponse = Rx<HomeTemplateResponse?>(null);
  RxInt selectedCategoryId = 0.obs;
  RxString selectedCategoryName = ''.obs;

  // For UI state
  RxBool showFavoriteOnly = false.obs;

  // Liked templates tracking
  final RxSet<int> likedTemplateIds = <int>{}.obs;

  View_all_categoryState() {
    ///Initialize variables
  }
}
