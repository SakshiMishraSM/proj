import 'package:get/get.dart';

class ImageEditState {
  // Current template image URL
  final RxString imageUrl = ''.obs;

  // Template details
  final RxString templateName = ''.obs;
  final RxInt templateId = 0.obs;

  // Editing state
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
}