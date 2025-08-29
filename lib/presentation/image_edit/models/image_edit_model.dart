import 'dart:io';
import 'package:get/get.dart';
import 'package:pro_image_editor/pro_image_editor.dart';

/// Model class containing all reactive state for image editing functionality
class ImageEditModel {
  // Basic image and template data
  final RxString imageUrl = ''.obs;
  final RxString templateName = ''.obs;
  final RxInt templateId = 0.obs;
  
  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isSharing = false.obs;
  final RxBool isTemplateFetching = false.obs;
  
  // Image files
  final Rx<File?> imageFile = Rx<File?>(null);
  final Rx<File?> editedImageFile = Rx<File?>(null);
  final RxBool isEdited = false.obs;
  
  // Template and state history
  final Rx<ImportStateHistory?> templateHistory = Rx<ImportStateHistory?>(null);
  
  // Draft management
  final RxString draftImageId = ''.obs;
  final RxBool isFromDraftScreen = false.obs;
  
  // File paths
  final RxString savedImagePath = ''.obs;
  
  /// Set loading state
  void setLoading(bool loading) {
    isLoading.value = loading;
  }
  
  /// Set saving state
  void setSaving(bool saving) {
    isSaving.value = saving;
  }
  
  /// Set sharing state
  void setSharing(bool sharing) {
    isSharing.value = sharing;
  }
  
  /// Reset all state to initial values
  void reset() {
    imageUrl.value = '';
    templateName.value = '';
    templateId.value = 0;
    isLoading.value = false;
    isSaving.value = false;
    isSharing.value = false;
    isTemplateFetching.value = false;
    imageFile.value = null;
    editedImageFile.value = null;
    isEdited.value = false;
    templateHistory.value = null;
    draftImageId.value = '';
    isFromDraftScreen.value = false;
    savedImagePath.value = '';
  }
  
  /// Disposes of all reactive variables to prevent memory leaks
  void dispose() {
    // Close all reactive streams to prevent memory leaks
    templateName.close();
    templateId.close();
    imageUrl.close();
    
    // Close loading states
    isLoading.close();
    isSaving.close();
    isSharing.close();
    isTemplateFetching.close();
    
    // Close file references
    imageFile.close();
    editedImageFile.close();
    isEdited.close();
    
    // Close template data
    templateHistory.close();
    
    // Close other reactive variables
    draftImageId.close();
    isFromDraftScreen.close();
    savedImagePath.close();
  }
}