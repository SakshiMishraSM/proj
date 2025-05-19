import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/presentation/image_edit/models/image_edit_model.dart';
import 'package:nyota_user/presentation/image_edit/services/api_service.dart';
import 'package:nyota_user/presentation/image_edit/services/editor_service.dart';
import 'package:nyota_user/presentation/image_edit/services/image_service.dart';

/// Controller class for image editing functionality
/// Handles loading, editing, saving, and sharing images
class ImageEditLogic extends GetxController {
  // Model holding all reactive state
  final ImageEditModel model = ImageEditModel();

  // Services for handling different aspects of functionality
  final ImageEditApiService apiService = ImageEditApiService();
  final ImageService imageService = ImageService();
  late final EditorService editorService;

  // Logger for debugging
  final logger = Logger();

  @override
  void onInit() {
    super.onInit();
    // Initialize editor service with image service
    editorService = EditorService(imageService: imageService);
    // Load template data from navigation arguments
    _loadTemplateData();
  }

  /// Loads template data from navigation arguments
  void _loadTemplateData() {
    // Get arguments passed from previous screen
    final args = Get.arguments;
    if (args != null) {
      model.templateId.value = args['templateId'] ?? 0;
      model.imageUrl.value = args['imageUrl'] ?? '';
      model.templateName.value = args['templateName'] ?? 'Template';

      // Check if we're coming from the drafts screen
      if (args['draftId'] != null) {
        model.draftImageId.value = args['draftId'].toString();
        model.isFromDraftScreen.value = true;
        logger.d(
            'Coming from drafts screen with draft ID: ${model.draftImageId.value}');

        // Load draft data from API
        loadDraftData(model.draftImageId.value);
      } else {
        // Fetch template data from API if templateId is provided
        if (model.templateId.value > 0) {
          _fetchTemplateFromApi(model.templateId.value);
        }

        // Check if we have a local image path instead of URL
        final localImagePath = args['localImagePath'];
        if (localImagePath != null && localImagePath.isNotEmpty) {
          _loadLocalImage(localImagePath);
        } else if (model.imageUrl.value.isNotEmpty) {
          _loadImageFromUrl();
        }
      }
    }
  }

  /// Load draft data from API using draft ID
  Future<void> loadDraftData(String draftId) async {
    try {
      model.isLoading.value = true;

      final jsonData = await apiService.loadDraftData(draftId);

      // Update draft details
      if (jsonData['name'] != null && jsonData['name'].toString().isNotEmpty) {
        model.templateName.value = jsonData['name'];
      }

      // Set image URLs
      if (jsonData['background_image'] != null &&
          jsonData['background_image'].toString().isNotEmpty) {
        model.imageUrl.value = jsonData['background_image'];
      }
      // else if (jsonData['background_image'] != null &&
      //     jsonData['background_image'].toString().isNotEmpty) {
      //   model.imageUrl.value = jsonData['background_image'];
      // }

      // Load JSON template data if available
      if (jsonData['design_data'] != null) {
        try {
          // Create ImportStateHistory from design data
          model.templateHistory.value = ImportStateHistory.fromMap(
            jsonData['design_data'],
            configs: ImportEditorConfigs(
              recalculateSizeAndPosition: true,
              widgetLoader: (String id, {Map<String, dynamic>? meta}) {
                // Add widget loader logic if needed
                throw ArgumentError('No widget found for the given id: $id');
              },
            ),
          );

          logger.d('Draft state history loaded successfully');
        } catch (e) {
          logger.e('Error parsing design JSON data: $e');
        }
      }

      // Load the image
      if (model.imageUrl.value.isNotEmpty) {
        await _loadImageFromUrl();
      }
    } catch (e) {
      logger.e('Error loading draft data: $e');
      _showErrorSnackbar('Error loading draft: ${e.toString()}');
    } finally {
      model.isLoading.value = false;
    }
  }

  /// Upload the current image to drafts API
  Future<void> uploadToDrafts({String? jsonString}) async {
    // Skip uploading if coming from drafts screen
    if (model.isFromDraftScreen.value) {
      logger.d('Skipping upload to drafts as we are coming from drafts screen');
      return;
    }

    try {
      logger.d('Uploading image to drafts API');

      // Get the file to upload - use edited image if available, otherwise original image
      File? fileToUpload =
          model.isEdited.value && model.editedImageFile.value != null
              ? model.editedImageFile.value
              : model.imageFile.value;

      if (fileToUpload == null) {
        logger.e('No image available to upload to drafts');
        return;
      }

      // Upload to API
      final draftId = await apiService.uploadToDrafts(
          model.imageFile.value?? model.editedImageFile.value!,
          fileToUpload,
          model.templateName.value,
          model.templateId.value,
          model.templateHistory.value,
          jsonString: jsonString);

      if (draftId.isNotEmpty) {
        model.draftImageId.value = draftId;
        logger.d('Image saved to drafts with ID: ${model.draftImageId.value}');
      }
    } catch (e) {
      logger.e('Error uploading to drafts API: $e');
    }
  }

  /// Fetches template data from the API
  Future<void> _fetchTemplateFromApi(int id) async {
    if (id <= 0) return;

    try {
      model.isTemplateFetching.value = true;
      logger.d('Fetching template data for ID: $id');

      final jsonData = await apiService.fetchTemplateFromApi(id);

      // Check if template_data exists and is valid
      if (jsonData['template_data'] != null) {
        // Create ImportStateHistory from template_data
        model.templateHistory.value = ImportStateHistory.fromMap(
          jsonData['template_data'],
          configs: ImportEditorConfigs(
            recalculateSizeAndPosition: true,
            widgetLoader: (String id, {Map<String, dynamic>? meta}) {
              // Add widget loader logic if needed
              throw ArgumentError('No widget found for the given id: $id');
            },
          ),
        );

        // Update template name if available
        if (jsonData['name'] != null &&
            jsonData['name'].toString().isNotEmpty) {
          model.templateName.value = jsonData['name'];
        }

        // If background image URL is provided and no current image, use it
        if (jsonData['background_image'] != null &&
            jsonData['background_image'].toString().isNotEmpty &&
            model.imageUrl.isEmpty) {
          model.imageUrl.value = jsonData['background_image'];
          // Load the background image
          await _loadImageFromUrl();
        }

        logger.d('Template history loaded successfully');
      }
    } catch (e) {
      logger.e('Error fetching template data: $e');
    } finally {
      model.isTemplateFetching.value = false;
    }
  }

  /// Loads a local image file
  Future<void> _loadLocalImage(String localImagePath) async {
    try {
      model.isLoading.value = true;

      model.imageFile.value = await imageService.loadLocalImage(localImagePath);
      if (model.imageFile.value != null && !model.isFromDraftScreen.value) {
        // await uploadToDrafts();
      }
      await openImageEditorOnLoad(); // Open editor after image is loaded and draft is created
    } catch (e) {
      logger.e('Error loading local image: $e');
      _showErrorSnackbar('Failed to load local image: ${e.toString()}');
    } finally {
      model.isLoading.value = false;
    }
  }

  /// Loads image from URL and creates a local file
  Future<void> _loadImageFromUrl() async {
    if (model.imageUrl.value.isEmpty) return;

    try {
      model.isLoading.value = true;

      model.imageFile.value =
          await imageService.loadImageFromUrl(model.imageUrl.value);
      if (model.imageFile.value != null && !model.isFromDraftScreen.value) {
        // await uploadToDrafts();
      }
      await openImageEditorOnLoad(); // Open editor after image is loaded and draft is created
    } catch (e) {
      logger.e('Error loading image from URL: $e');
      _showErrorSnackbar('Failed to load image: ${e.toString()}');
    } finally {
      model.isLoading.value = false;
    }
  }

  /// Opens the image editor immediately after loading an image
  Future<void> openImageEditorOnLoad() async {
    if (model.imageFile.value != null) {
      await Future.delayed(const Duration(milliseconds: 1));
      model.isLoading.value = true; // Set loading state
      await editImage();
      model.isLoading.value = false; // Reset loading state
    }
  }

  /// Opens the image editor with the current image
  Future<void> editImage() async {
    try {
      if (model.isEdited.value && model.editedImageFile.value != null) {
        // If already edited, use the edited file
        await openImageEditor(model.editedImageFile.value!);
      } else if (model.imageFile.value != null) {
        // Otherwise use the original file
        await openImageEditor(model.imageFile.value!);
      } else {
        _showErrorSnackbar('No image available to edit');
      }
    } catch (e) {
      logger.e('Error preparing image for editing: $e');
      _showErrorSnackbar(
          'Failed to prepare image for editing: ${e.toString()}');
    }
  }

  /// Launches the ProImageEditor with the specified file
  Future<void> openImageEditor(File imageFile) async {
    try {
      final result = await editorService.openImageEditor(
          imageFile, model.templateHistory.value, _onImageEditingComplete);

      if (result != null) {
        // Store the edited image
        model.editedImageFile.value = result;
        model.isEdited.value = true;

        // Show a success message

        // _showSuccessSnackbar('Image edited successfully');
      }
      else
        Get.back();
    } catch (e) {
      logger.e("Error in openImageEditor: $e");
      _showErrorSnackbar('Failed to edit image: ${e.toString()}');
    }
  }

  /// Callback for when image editing completes
  Future<void> _onImageEditingComplete(Uint8List editedBytes) async {
    logger.d("Image editing completed.");

    try {
      // Process the image to fix orientation issues
      final processedBytes = await imageService.processEditedImage(editedBytes);

      // Save the processed image to a temporary file
      final directory = Platform.isAndroid
          ? await getExternalStorageDirectory() //FOR ANDROID
          : await getApplicationSupportDirectory(); //FOR iOS
      final savedImagePath =
          '${directory?.path}/edited_image_${DateTime.now().millisecondsSinceEpoch}.png';
      final savedFile = File(savedImagePath);
      await savedFile.writeAsBytes(processedBytes);

      // Update the edited image file
      model.editedImageFile.value = savedFile;
      model.isEdited.value = true;

      // Show a success message
      // _showSuccessSnackbar('Image edited successfully');

      // If we have a draft ID, create or update the draft with the new image
      if (model.isFromDraftScreen.value &&
          model.draftImageId.value.isNotEmpty) {
        logger.d('Auto-updating existing draft after editing');
        // Generate simple JSON data to pass
        final Map<String, dynamic> editorData = {
          'name': model.templateName.value,
          'template_id': model.templateId.value,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'edited': true,
        };

        final jsonString = jsonEncode(editorData);

        try {
          await apiService.updateDraftDesign(model.draftImageId.value,
              jsonString, model.imageFile.value!, savedFile);
          logger.d('Draft auto-updated successfully');
        } catch (e) {
          logger.e('Error auto-updating draft: $e');
          // Don't show error to user as this is automatic background update
        }
      }
    } catch (e) {
      logger.e('Error processing edited image: $e');
      _showErrorSnackbar('Error saving edited image: ${e.toString()}');
    }
  }

  /// Share image to WhatsApp
  Future<void> shareToWhatsApp() async {
    await shareToSpecificPlatform('whatsapp');
  }

  /// Share image to Facebook
  Future<void> shareToFacebook() async {
    await shareToSpecificPlatform('facebook');
  }

  /// Share image to Instagram
  Future<void> shareToInstagram() async {
    await shareToSpecificPlatform('instagram');
  }

  /// Downloads the current image to device storage
  Future<void> downloadImage() async {
    try {
      model.isSaving.value = true;

      final File? fileToDownload =
          model.isEdited.value && model.editedImageFile.value != null
              ? model.editedImageFile.value
              : model.imageFile.value;

      if (fileToDownload == null) {
        _showErrorSnackbar('No image available to download');
        return;
      }

      // Download the image using the image service
      final imagePath = await imageService.downloadImage(fileToDownload);
      model.savedImagePath.value = imagePath;

      _showSuccessSnackbar('Image saved to gallery successfully');
    } catch (e) {
      logger.e('Error downloading image: $e');
      _showErrorSnackbar('Failed to download image: ${e.toString()}');
    } finally {
      model.isSaving.value = false;
    }
  }

  /// Shares the current image to social media or other apps
  Future<void> shareImage() async {
    try {
      model.isSharing.value = true;

      // Get the file to share
      File? fileToShare =
          model.isEdited.value && model.editedImageFile.value != null
              ? model.editedImageFile.value
              : model.imageFile.value;

      if (fileToShare == null) {
        _showErrorSnackbar('No image available to share');
        return;
      }

      // If we haven't already saved the image, save it first
      if (model.savedImagePath.value.isEmpty) {
        final directory = await getTemporaryDirectory();
        final sharePath =
            '${directory.path}/share_nyota_${DateTime.now().millisecondsSinceEpoch}.png';

        // Copy the file to the share path
        await fileToShare.copy(sharePath);

        // Update the file path
        model.savedImagePath.value = sharePath;
        fileToShare = File(sharePath);
      }

      // Share the image
      final result = await imageService.shareImage(fileToShare);

      // Log share result for analytics (optional)
      logger.d('Share result: ${result.status}');
    } catch (e) {
      logger.e('Error sharing image: $e');
      _showErrorSnackbar('Failed to share image: ${e.toString()}');
    } finally {
      model.isSharing.value = false;
    }
  }

  /// Share image to specific platforms
  Future<void> shareToSpecificPlatform(String platform) async {
    try {
      model.isSharing.value = true;

      // Get the file to share
      File? fileToShare =
          model.isEdited.value && model.editedImageFile.value != null
              ? model.editedImageFile.value
              : model.imageFile.value;

      if (fileToShare == null) {
        _showErrorSnackbar('No image available to share');
        return;
      }

      // Share the image to the specific platform
      await imageService.shareToSpecificPlatform(platform, fileToShare);
    } catch (e) {
      logger.e('Error sharing image to $platform: $e');
      _showErrorSnackbar('Failed to share image: ${e.toString()}');
    } finally {
      model.isSharing.value = false;
    }
  }

  /// Saves the current state of the editor as a draft
  /// Updates existing draft if draftId is available, otherwise creates a new draft
  Future<bool> saveToDrafts(String jsonString) async {
    try {
      // Make sure we have an edited image
      // if (model.editedImageFile.value == null) {
      //   logger.e('No edited image available to save');
      //   _showErrorSnackbar('Please make some edits before saving');
      //   return false;
      // }

      // Make sure we have the original image file
      if (model.imageFile.value == null) {
        logger.e('Original image file not available');
        _showErrorSnackbar('Original image not found, cannot save draft');
        return false;
      }

      bool success = false;

      // If we have a draft ID, update the existing draft
      if (model.draftImageId.value.isNotEmpty) {
        logger
            .d('Updating existing draft with ID: ${model.draftImageId.value}');

        try {
          // Pass the draft ID, JSON string, original image, and edited image to the API service
          success = await apiService.updateDraftDesign(model.draftImageId.value,
              jsonString, model.imageFile.value!, model.editedImageFile.value!);

          if (success) {
            _showSuccessSnackbar('Design updated successfully');
          } else {
            _showErrorSnackbar('Failed to update design');
          }
        } catch (e) {
          logger.e('Error updating draft: $e');
          _showErrorSnackbar('Error updating draft: ${e.toString()}');
          return false;
        }
      } else {
        // Otherwise create a new draft with the complete JSON data
        logger.d('Creating new draft with complete JSON data');

        try {
          await uploadToDrafts(jsonString: jsonString);
          success = model.draftImageId.value.isNotEmpty;

          if (success) {
            _showSuccessSnackbar('Design saved as draft');
          } else {
            _showErrorSnackbar('Failed to save design as draft');
          }
        } catch (e) {
          logger.e('Error creating new draft: $e');
          _showErrorSnackbar('Error saving as draft: ${e.toString()}');
          return false;
        }
      }
      return success;
    } catch (e) {
      logger.e('Error saving draft: $e');
      _showErrorSnackbar('Error saving draft: ${e.toString()}');
      return false;
    }
  }

  // Helper methods for showing snackbars
  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red[100],
      colorText: Colors.red[800],
      duration: const Duration(seconds: 3),
    );
  }

  void _showSuccessSnackbar(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green[100],
      colorText: Colors.green[800],
      duration: const Duration(seconds: 2),
    );
  }
}
