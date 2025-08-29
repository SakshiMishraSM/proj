import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'network_image_upload_service.dart';

/// Helper class for managing network image workflow in the sticker editor
class NetworkImageHelper {
  static final Logger _logger = Logger();
  static final NetworkImageUploadService _uploadService = NetworkImageUploadService();

  /// Shows a loading dialog with custom message
  static void _showLoadingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 16,
                  fontFamily: 'Quicksand',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Hides the loading dialog
  static void _hideLoadingDialog(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  /// Shows an error dialog with retry option
  static void _showErrorDialog(
    BuildContext context, 
    String message, 
    VoidCallback? onRetry,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Upload Error',
          style: TextStyle(
            fontFamily: 'Quicksand',
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Quicksand',
            fontSize: 16,
          ),
        ),
        actions: [
          if (onRetry != null)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                onRetry();
              },
              child: const Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Quicksand',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Shows success dialog
  static void _showSuccessDialog(BuildContext context, String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green[100],
      colorText: Colors.green[800],
      duration: const Duration(seconds: 2),
      icon: const Icon(Icons.check_circle, color: Colors.green),
    );
  }

  /// Handles the complete workflow: image selection → upload → add to editor
  /// 
  /// [context] - Build context for showing dialogs
  /// [setLayer] - Function to add the network image as a layer
  /// [primaryColor] - App primary color for theming
  static Future<void> handleNetworkImageWorkflow(
    BuildContext context,
    Function(Widget widget, {WidgetLayerExportConfigs? exportConfigs}) setLayer,
    Color primaryColor,
  ) async {
    try {
      // Step 1: Show choice dialog for single vs multiple images
      final choice = await _showImageChoiceDialog(context, primaryColor);
      
      if (choice == null) {
        _logger.d('No choice made by user');
        return;
      }

      if (choice == 'multiple') {
        await handleMultipleNetworkImageWorkflow(context, setLayer, primaryColor);
      } else {
        await _handleSingleNetworkImageWorkflow(context, setLayer, primaryColor);
      }

    } catch (e) {
      _logger.e('Error in network image workflow: $e');
      
      // Make sure loading dialog is hidden
      if (Navigator.canPop(context)) {
        _hideLoadingDialog(context);
      }

      // Show error dialog with retry option
      _showErrorDialog(
        context,
        'Failed to add image: ${e.toString()}',
        () => handleNetworkImageWorkflow(context, setLayer, primaryColor),
      );
    }
  }

  /// Handles single image workflow
  static Future<void> _handleSingleNetworkImageWorkflow(
    BuildContext context,
    Function(Widget widget, {WidgetLayerExportConfigs? exportConfigs}) setLayer,
    Color primaryColor,
  ) async {
    File? selectedImage;
    String? networkUrl;

    try {
      // Step 1: Show image picker sheet
      _logger.d('Step 1: Opening single image picker sheet');
      selectedImage = await _showImagePickerSheet(context, primaryColor);
      
      if (selectedImage == null) {
        _logger.d('No image selected by user');
        return;
      }

      _logger.d('Image selected: ${selectedImage.path}');

      // Step 2: Show upload loading dialog
      _showLoadingDialog(context, 'Uploading image to server...');

      // Step 3: Upload image to backend
      _logger.d('Step 2: Uploading image to backend');
      final uploadResponse = await _uploadService.uploadImage(selectedImage);

      // Hide loading dialog
      _hideLoadingDialog(context);

      if (!uploadResponse.success || uploadResponse.networkUrl == null) {
        throw Exception(uploadResponse.message);
      }

      networkUrl = uploadResponse.networkUrl!;
      _logger.i('Step 3: Image uploaded successfully. Network URL: $networkUrl');

      // Step 4: Show loading for image precaching
      _showLoadingDialog(context, 'Loading image...');

      // Step 5: Precache the network image
      _logger.d('Step 4: Precaching network image');
      await precacheImage(NetworkImage(networkUrl), context);

      // Hide loading dialog
      _hideLoadingDialog(context);

      // Step 6: Add network image to editor with proper export configs
      _logger.d('Step 5: Adding network image to editor');
      await _addNetworkImageToEditor(context, setLayer, networkUrl);

      // Step 7: Show success message
      _showSuccessDialog(context, 'Image added successfully!');

    } catch (e) {
      _logger.e('Error in single network image workflow: $e');
      rethrow;
    }
  }

  /// Handles multiple images workflow
  static Future<void> handleMultipleNetworkImageWorkflow(
    BuildContext context,
    Function(Widget widget, {WidgetLayerExportConfigs? exportConfigs}) setLayer,
    Color primaryColor,
  ) async {
    List<File>? selectedImages;
    List<String> networkUrls = [];

    try {
      // Step 1: Show multiple image picker sheet
      _logger.d('Step 1: Opening multiple image picker sheet');
      selectedImages = await _showMultipleImagePickerSheet(context, primaryColor);
      
      if (selectedImages == null || selectedImages.isEmpty) {
        _logger.d('No images selected by user');
        return;
      }

      _logger.d('${selectedImages.length} images selected');

      // Step 2: Show upload loading dialog
      _showLoadingDialog(context, 'Uploading ${selectedImages.length} images to server...');

      // Step 3: Upload images to backend
      _logger.d('Step 2: Uploading ${selectedImages.length} images to backend');
      final uploadResponse = await _uploadService.uploadMultipleImages(selectedImages);

      // Hide loading dialog
      _hideLoadingDialog(context);

      if (!uploadResponse.success || uploadResponse.networkUrls == null || uploadResponse.networkUrls!.isEmpty) {
        throw Exception(uploadResponse.message);
      }

      networkUrls = uploadResponse.networkUrls!;
      _logger.i('Step 3: ${networkUrls.length} images uploaded successfully');

      // Step 4: Show loading for image precaching
      _showLoadingDialog(context, 'Loading images...');

      // Step 5: Precache all network images
      _logger.d('Step 4: Precaching ${networkUrls.length} network images');
      await precacheMultipleNetworkImages(context, networkUrls);

      // Hide loading dialog
      _hideLoadingDialog(context);

      // Step 6: Add all network images to editor with proper export configs
      _logger.d('Step 5: Adding ${networkUrls.length} network images to editor');
      for (int i = 0; i < networkUrls.length; i++) {
        await _addNetworkImageToEditor(context, setLayer, networkUrls[i]);
        // Small delay between adding images to prevent UI issues
        if (i < networkUrls.length - 1) {
          await Future.delayed(const Duration(milliseconds: 100));
        }
      }

      // Step 7: Show success message
      _showSuccessDialog(context, '${networkUrls.length} images added successfully!');

    } catch (e) {
      _logger.e('Error in multiple network image workflow: $e');
      rethrow;
    }
  }

  /// Shows choice dialog for single vs multiple images
  static Future<String?> _showImageChoiceDialog(
    BuildContext context,
    Color primaryColor,
  ) async {
    return await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Select Images',
            style: TextStyle(
              fontFamily: 'Quicksand',
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose how many images you want to add:',
                style: TextStyle(
                  fontFamily: 'Quicksand',
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context, 'single'),
                    icon: Icon(Icons.photo),
                    label: Text('Single'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context, 'multiple'),
                    icon: Icon(Icons.photo_library),
                    label: Text('Multi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Shows image picker bottom sheet
  static Future<File?> _showImagePickerSheet(
    BuildContext context,
    Color primaryColor,
  ) async {
    final picker = ImagePicker();
    
    final XFile? pickedFile = await showModalBottomSheet<XFile?>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 260,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Text(
                "Select Image Source",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Quicksand',
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPickerButton(
                    context,
                    "Camera",
                    Icons.camera_alt,
                    ImageSource.camera,
                    picker,
                    primaryColor,
                    false, // single image
                  ),
                  _buildPickerButton(
                    context,
                    "Gallery",
                    Icons.photo_library,
                    ImageSource.gallery,
                    picker,
                    primaryColor,
                    false, // single image
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Divider(color: Colors.grey.shade300),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildMultiplePickerButton(
                    context,
                    "Multiple Gallery",
                    Icons.photo_library_outlined,
                    picker,
                    primaryColor,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    
    return pickedFile != null ? File(pickedFile.path) : null;
  }

  /// Shows multiple image picker bottom sheet
  static Future<List<File>?> _showMultipleImagePickerSheet(
    BuildContext context,
    Color primaryColor,
  ) async {
    final picker = ImagePicker();
    
    final List<XFile>? pickedFiles = await showModalBottomSheet<List<XFile>?>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 260,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Text(
                "Select Images",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Quicksand',
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPickerButton(
                    context,
                    "Single Image",
                    Icons.photo_library,
                    ImageSource.gallery,
                    picker,
                    primaryColor,
                    false, // single image
                  ),
                  _buildMultiplePickerButton(
                    context,
                    "Multiple Images",
                    Icons.photo_library_outlined,
                    picker,
                    primaryColor,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                "Select multiple images to upload all at once",
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Quicksand',
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
    
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      return pickedFiles.map((xfile) => File(xfile.path)).toList();
    }
    return null;
  }

  /// Builds individual picker button
  static Widget _buildPickerButton(
    BuildContext context,
    String label,
    IconData icon,
    ImageSource source,
    ImagePicker picker,
    Color primaryColor,
    bool isMultiple,
  ) {
    return GestureDetector(
      onTap: () async {
        try {
          if (isMultiple) {
            final pickedFiles = await picker.pickMultiImage(
              imageQuality: 85, // Optimize for upload
            );
            Navigator.pop(context, pickedFiles);
          } else {
            final pickedFile = await picker.pickImage(
              source: source,
              imageQuality: 85, // Optimize for upload
            );
            Navigator.pop(context, pickedFile);
          }
        } catch (e) {
          _logger.e('Error picking image: $e');
          Navigator.pop(context, null);
        }
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: primaryColor,
            child: Icon(icon, color: Colors.white, size: 35),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontFamily: 'Quicksand',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds multiple picker button
  static Widget _buildMultiplePickerButton(
    BuildContext context,
    String label,
    IconData icon,
    ImagePicker picker,
    Color primaryColor,
  ) {
    return GestureDetector(
      onTap: () async {
        try {
          final pickedFiles = await picker.pickMultiImage(
            imageQuality: 85, // Optimize for upload
          );
          Navigator.pop(context, pickedFiles);
        } catch (e) {
          _logger.e('Error picking multiple images: $e');
          Navigator.pop(context, null);
        }
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: primaryColor,
            child: Stack(
              children: [
                Icon(icon, color: Colors.white, size: 35),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      "×",
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontFamily: 'Quicksand',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Adds network image to editor with proper export configurations
  static Future<void> _addNetworkImageToEditor(
    BuildContext context,
    Function(Widget widget, {WidgetLayerExportConfigs? exportConfigs}) setLayer,
    String networkUrl,
  ) async {
    try {
      // Create the network image widget with error handling
      final networkImageWidget = Image.network(
        networkUrl,
        width: 200,
        height: 200,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          _logger.e('Network image load error: $error');
          return Container(
            width: 200,
            height: 200,
            color: Colors.grey.shade300,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, color: Colors.red, size: 40),
                const SizedBox(height: 8),
                const Text(
                  'Image Load Error',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontFamily: 'Quicksand',
                  ),
                ),
              ],
            ),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          
          return SizedBox(
            width: 200,
            height: 200,
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
      );

      // Add the network image to editor with export configs to preserve network URL
      // This is CRITICAL - the exportConfigs with networkUrl ensures the JSON export
      // contains the network URL instead of Uint8List data
      setLayer(
        networkImageWidget,
        exportConfigs: WidgetLayerExportConfigs(networkUrl: networkUrl),
      );

      _logger.i('Network image added to editor with export configs (networkUrl: $networkUrl)');
      
    } catch (e) {
      _logger.e('Error adding network image to editor: $e');
      throw Exception('Failed to add image to editor: $e');
    }
  }

  /// Validates if a network URL is still accessible
  static Future<bool> validateNetworkUrl(String networkUrl) async {
    return await _uploadService.validateNetworkUrl(networkUrl);
  }

  /// Precaches multiple network URLs
  static Future<void> precacheMultipleNetworkImages(
    BuildContext context,
    List<String> networkUrls,
  ) async {
    for (String url in networkUrls) {
      try {
        await precacheImage(NetworkImage(url), context);
        _logger.d('Precached network image: $url');
      } catch (e) {
        _logger.w('Failed to precache network image $url: $e');
      }
    }
  }
}