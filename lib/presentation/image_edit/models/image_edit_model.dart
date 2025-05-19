import 'dart:io';
import 'package:get/get.dart';
import 'package:pro_image_editor/pro_image_editor.dart';

/// Model class for image editing data
class ImageEditModel {
  // Current template image URL
  final RxString imageUrl = ''.obs;

  // Template details
  final RxString templateName = ''.obs;
  final RxInt templateId = 0.obs;

  // Editing state
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isSharing = false.obs;
  final Rx<File?> imageFile = Rx<File?>(null);
  final Rx<File?> editedImageFile = Rx<File?>(null);
  final RxBool isEdited = false.obs;

  // Draft details
  final RxString draftImageId = ''.obs;
  final RxBool isFromDraftScreen = false.obs;

  // Template data
  final Rx<ImportStateHistory?> templateHistory = Rx<ImportStateHistory?>(null);
  final RxBool isTemplateFetching = false.obs;

  // File path for downloaded/saved image
  final RxString savedImagePath = ''.obs;
}
