import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image/image.dart' as img;

/// Service class for handling image operations like loading, saving, sharing, etc.
class ImageService {
  final Logger logger = Logger();

  /// Loads a local image file
  Future<File?> loadLocalImage(String localImagePath) async {
    try {
      final file = File(localImagePath);
      if (await file.exists()) {
        return file;
      } else {
        logger.e('Local image file not found');
        throw Exception('Local image file not found');
      }
    } catch (e) {
      logger.e('Error loading local image: $e');
      throw Exception('Failed to load local image: $e');
    }
  }

  /// Loads image from URL and creates a local file
  Future<File?> loadImageFromUrl(String imageUrl) async {
    if (imageUrl.isEmpty) {
      throw Exception('Image URL is empty');
    }

    try {
      // Load image from URL with memory optimization
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        final Uint8List bytes = response.bodyBytes;
        
        // MEMORY OPTIMIZATION: Check file size before processing
        final fileSizeKB = bytes.length / 1024;
        final fileSizeMB = fileSizeKB / 1024;
        
        if (fileSizeMB > 50) { // Limit to 50MB
          throw Exception('Image too large: ${fileSizeMB.toStringAsFixed(1)}MB. Maximum allowed: 50MB');
        }
        
        // MEMORY OPTIMIZATION: Compress large images
        Uint8List processedBytes = bytes;
        if (fileSizeMB > 5) { // Compress images larger than 5MB
          processedBytes = await _compressImageBytes(bytes);
          logger.d('Compressed image from ${fileSizeMB.toStringAsFixed(1)}MB to ${(processedBytes.length / 1024 / 1024).toStringAsFixed(1)}MB');
        }

        // Create a temporary file for the image
        final tempDir = await getTemporaryDirectory();
        final tempFile = File(
            '${tempDir.path}/temp_image_${DateTime.now().millisecondsSinceEpoch}.png');
        await tempFile.writeAsBytes(processedBytes);
        
        logger.d('Downloaded and processed image: ${(processedBytes.length / 1024).toStringAsFixed(1)}KB');
        return tempFile;
      } else {
        throw Exception('Failed to load image: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error loading image from URL: $e');
      throw Exception('Failed to load image: $e');
    }
  }

  /// Process the edited image to fix any orientation issues
  Future<Uint8List> processEditedImage(Uint8List bytes) async {
    try {
      // Decode the image
      final decodedImage = img.decodeImage(bytes);
      if (decodedImage == null) return bytes;

      // Create a copy of the image without any transformations
      final processedImage = img.copyResize(decodedImage,
          width: decodedImage.width,
          height: decodedImage.height,
          interpolation: img.Interpolation.linear);

      // Encode back to PNG format
      return Uint8List.fromList(img.encodePng(processedImage));
    } catch (e) {
      logger.e('Error processing image: $e');
      // Return original bytes if there's an error
      return bytes;
    }
  }

  /// Save JSON data to local storage in com.kpro.nyota directory
  Future<String> saveJsonToLocalStorage(String jsonString) async {
    try {
      // Get the external storage directory (Android only)
      final externalDir = Platform.isAndroid
          ? await getExternalStorageDirectory() //FOR ANDROID
          : await getApplicationSupportDirectory(); //FOR iOS

      if (externalDir == null) {
        return "";
        throw Exception('External storage not available');
      }


      // Create app-specific directory path
      final appDir = Directory('${externalDir.path}/files');

      // Create directory if it doesn't exist
      if (!await appDir.exists()) {
        await appDir.create(recursive: true);
      }

      // Create a file path for the JSON file
      final filePath =
          '${appDir.path}/image_edit_data_${DateTime.now().millisecondsSinceEpoch}.json';

      // Create the file and write the JSON string to it
      final file = File(filePath);
      await file.writeAsString(jsonString);

      // Log success message
      logger.d('JSON data saved to: $filePath');

      // Return the file path
      return filePath;
    } catch (e) {
      logger.e('Error saving JSON data: $e');
      return '';
    }
  }


  /// Downloads the image to device gallery
  Future<String> downloadImage(File fileToDownload) async {
    try {
      // Create a safer path for the image
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final imagePath = '${directory.path}/nyota_$timestamp.png';

      // Log file details to help debug
      logger.d('Source file exists: ${fileToDownload.existsSync()}');
      logger.d('Source file size: ${await fileToDownload.length()} bytes');

      // Create a direct copy of the file without any processing
      try {
        // Simple file copy operation
        final bytes = await fileToDownload.readAsBytes();
        final newFile = File(imagePath);
        await newFile.writeAsBytes(bytes);

        logger.d('File successfully copied to: $imagePath');
        logger.d('Destination file exists: ${newFile.existsSync()}');
        logger.d('Destination file size: ${await newFile.length()} bytes');

        // Save to gallery using image_gallery_saver
        final result = await ImageGallerySaverPlus.saveFile(imagePath);
        logger.d('Save result: $result');

        if (result != null && result['isSuccess'] == true) {
          return imagePath;
        } else {
          throw Exception('Failed to save image to gallery');
        }
      } catch (e) {
        logger.e('Error during file copy or gallery save: $e');
        rethrow;
      }
    } catch (e) {
      logger.e('Error downloading image: $e');
      throw Exception('Failed to download image: $e');
    }
  }

  ///data/data/com.kpro.nyota
  /// Shares the image to social media or other apps
  Future<ShareResult> shareImage(File fileToShare) async {
    try {
      // Create a temporary shareable file
      final directory = await getTemporaryDirectory();
      final sharePath =
          '${directory.path}/share_nyota_${DateTime.now().millisecondsSinceEpoch}.png';

      // Copy the file to the share path
      await fileToShare.copy(sharePath);

      // Use share_plus to share the image
      return await Share.shareXFiles([XFile(sharePath)]);
    } catch (e) {
      logger.e('Error sharing image: $e');
      throw Exception('Failed to share image: $e');
    }
  }

  /// Share image to specific platforms like WhatsApp, Facebook, etc.
  Future<ShareResult> shareToSpecificPlatform(
      String platform, File fileToShare) async {
    try {
      // Create a temporary shareable file
      final directory = await getTemporaryDirectory();
      final sharePath =
          '${directory.path}/share_nyota_${DateTime.now().millisecondsSinceEpoch}.png';

      // Copy the file to the share path
      await fileToShare.copy(sharePath);

      // Custom text for different platforms
      // String shareText = '';
      // switch (platform.toLowerCase()) {
      //   case 'whatsapp':
      //     shareText = 'Check out this image I edited with Nyota! 🎨';
      //     break;
      //   case 'instagram':
      //     shareText = 'Edited with Nyota App #design #creativity';
      //     break;
      //   case 'facebook':
      //     shareText = 'I just created this with Nyota App!';
      //     break;
      //   default:
      //     shareText = 'Check out this image I edited with Nyota!';
      // }

      // Use share_plus to share the image
      return await Share.shareXFiles([XFile(sharePath)]);
    } catch (e) {
      logger.e('Error sharing image to $platform: $e');
      throw Exception('Failed to share image: $e');
    }
  }

  /// Shows a bottom sheet to pick an image from camera or gallery
  Future<File?> showImagePickerSheet(
      BuildContext context, Color primaryColor) async {
    final picker = ImagePicker();
    final XFile? pickedFile = await showModalBottomSheet<XFile?>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: 180,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const Text("Choose an option",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _pickerButton(context, "Camera", Icons.camera_alt,
                      ImageSource.camera, picker, primaryColor),
                  _pickerButton(context, "Gallery", Icons.photo_library,
                      ImageSource.gallery, picker, primaryColor),
                ],
              ),
            ],
          ),
        );
      },
    );
    return pickedFile != null ? File(pickedFile.path) : null;
  }

  /// Helper widget for image picker buttons
  Widget _pickerButton(BuildContext context, String label, IconData icon,
      ImageSource source, ImagePicker picker, Color primaryColor) {
    return GestureDetector(
      onTap: () async {
        final pickedFile = await picker.pickImage(source: source);
        Navigator.pop(context, pickedFile);
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: primaryColor,
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
  
  /// Compresses image bytes to reduce memory usage
  Future<Uint8List> _compressImageBytes(Uint8List bytes) async {
    try {
      // Decode the image
      final originalImage = img.decodeImage(bytes);
      if (originalImage == null) {
        logger.w('Failed to decode image for compression, returning original');
        return bytes;
      }
      
      final originalWidth = originalImage.width;
      final originalHeight = originalImage.height;
      
      // Calculate new dimensions (max 2048px on longest side)
      const maxDimension = 2048;
      int newWidth = originalWidth;
      int newHeight = originalHeight;
      
      if (originalWidth > maxDimension || originalHeight > maxDimension) {
        if (originalWidth > originalHeight) {
          newWidth = maxDimension;
          newHeight = (originalHeight * maxDimension / originalWidth).round();
        } else {
          newHeight = maxDimension;
          newWidth = (originalWidth * maxDimension / originalHeight).round();
        }
        
        logger.d('Resizing image from ${originalWidth}x${originalHeight} to ${newWidth}x${newHeight}');
      }
      
      // Resize if needed
      img.Image resizedImage = originalImage;
      if (newWidth != originalWidth || newHeight != originalHeight) {
        resizedImage = img.copyResize(originalImage, width: newWidth, height: newHeight);
      }
      
      // Encode with compression (quality 85 for good balance)
      final compressedBytes = img.encodePng(resizedImage, level: 6);
      
      logger.d('Image compression: ${bytes.length} -> ${compressedBytes.length} bytes');
      return Uint8List.fromList(compressedBytes);
    } catch (e) {
      logger.e('Error compressing image: $e');
      return bytes; // Return original if compression fails
    }
  }
}