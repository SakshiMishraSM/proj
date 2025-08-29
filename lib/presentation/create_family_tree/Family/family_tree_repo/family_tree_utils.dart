import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';

class FamilyTreeUtils {
  // Create dialog common widgets
  static Widget buildOptionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final ThemeHelper themeHelper = ThemeHelper();
    final color = isDestructive ? Colors.red : themeHelper.primaryColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.quicksand(
                  color: color,
                  fontSize: themeHelper.bodyTextSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: color.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }

// Update the static buildDivider method
  static Widget buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Divider(
        color: Colors.grey[200],
        height: 1,
      ),
    );
  }

  // Show success and error messages
  static void showSuccessSnackbar(String title, String message) {
    Get.closeAllSnackbars();
    Get.snackbar(
      title,
      message,
      backgroundColor: Colors.white,
      colorText: Colors.green.shade800,
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
      isDismissible: true,
    );
  }

  // Add this method to your FamilyTreeUtils class
  static void showInfoSnackbar(String title, String message) {
    Get.closeAllSnackbars();
    Get.snackbar(
      title,
      message,
      backgroundColor: Colors.white,
      colorText: Colors.blue.shade800, // Using blue for information
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
      isDismissible: true,
    );
  }

  static void showErrorSnackbar(String title, String message) {
    Get.closeAllSnackbars();
    Get.snackbar(
      title,
      message,
      backgroundColor: Colors.white,
      colorText: Colors.red.shade800,
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
      isDismissible: true,
    );
  }

  static Future<String?> saveImage(Uint8List imageData) async {
    try {
      debugPrint('Starting image save process to gallery...');

      // Generate a filename with timestamp
      final now = DateTime.now();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(now);
      final fileName = 'family_tree_$timestamp.png';

      // Save to gallery using image_gallery_saver_plus
      final result = await ImageGallerySaverPlus.saveImage(
        imageData,
        name: fileName,
        quality: 100,
        isReturnImagePathOfIOS: true, // To get the path on iOS
      );

      debugPrint('Image save result: $result');

      // Handle the result
      if (result != null &&
          (result['isSuccess'] == true ||
              (Platform.isIOS && result['filePath'] != null))) {
        String? savedPath;

        if (Platform.isAndroid) {
          // On Android, the image is saved in the gallery and we get the URI
          savedPath =
              result['filePath']; // May be null on some Android versions
          showSuccessSnackbar('Success', 'Image saved to gallery');
        } else if (Platform.isIOS) {
          // On iOS, we get the path where it was saved in the Photos app
          savedPath = result['filePath'];
          showSuccessSnackbar('Success', 'Image saved to Photos');
        }

        debugPrint('Image saved at: $savedPath');
        return savedPath;
      } else {
        throw Exception('Failed to save image to gallery. Result: $result');
      }
    } on PlatformException catch (e) {
      debugPrint('Platform error saving image: $e');
      showErrorSnackbar('Error', 'Failed to save image: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('Error saving image: $e');
      showErrorSnackbar('Error', 'Failed to save image: $e');
      return null;
    }
  }

  // Format date (YYYY-MM-DD)
  static String formatDate(String day, String month, String year) {
    if (day.isEmpty || month.isEmpty || year.isEmpty) return '';
    return '$year-${month.padLeft(2, '0')}-${day.padLeft(2, '0')}';
  }

  // Parse date and format for display (DD/MM/YYYY)
  static String formatDateForDisplay(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return '';

    try {
      // Try to parse as DateTime (standard format)
      final DateTime date = DateTime.parse(rawDate);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      // Try to handle different date formats
      if (rawDate.contains('-')) {
        final parts = rawDate.split('-');
        if (parts.length == 3) {
          try {
            // Assuming YYYY-MM-DD format
            final year = parts[0];
            final month = parts[1];
            final day = parts[2];
            return '$day/$month/$year';
          } catch (e) {
            return rawDate;
          }
        }
      } else if (rawDate.contains('/')) {
        // If already in DD/MM/YYYY format, return as is
        return rawDate;
      }
      return rawDate;
    }
  }

  // Get relationship type string based on relation and gender
  static String getRelationshipType(String relation, String gender) {
    switch (relation) {
      case 'parent':
        return gender == 'Male' ? 'father_to' : 'mother_to';
      case 'child':
        return gender == 'Male' ? 'son_of' : 'daughter_of';
      case 'spouse':
        return 'spouse_of';
      case 'sibling':
        return 'sibling_of';
      default:
        return 'related_to';
    }
  }

  // Get the reverse relationship type
  static String getReverseRelationshipType(String relationshipType) {
    switch (relationshipType) {
      case 'father_to':
        return 'son_of';
      case 'mother_to':
        return 'daughter_of';
      case 'son_of':
        return 'father_to';
      case 'daughter_of':
        return 'mother_to';
      case 'spouse_of':
        return 'spouse_of'; // Spouse is bi-directional
      case 'sibling_of':
        return 'sibling_of'; // Sibling is bi-directional
      default:
        return 'related_to';
    }
  }

  // Check if a relationship is bi-directional
  static bool isBidirectionalRelationship(String relationshipType) {
    return relationshipType == 'spouse_of' || relationshipType == 'sibling_of';
  }

  // Check if two people have common relationships
  static bool haveCommonRelationship(List<Map<String, dynamic>> relationships1,
      List<Map<String, dynamic>> relationships2, String relationshipType) {
    // Get all target IDs from the first relationship list with the specified type
    final targetIds1 = relationships1
        .where((r) => r['relationship_type'] == relationshipType)
        .map((r) => r['to_person_id'])
        .toSet();

    // Get all target IDs from the second relationship list with the specified type
    final targetIds2 = relationships2
        .where((r) => r['relationship_type'] == relationshipType)
        .map((r) => r['to_person_id'])
        .toSet();

    // Check if there's any overlap in the target IDs
    return targetIds1.intersection(targetIds2).isNotEmpty;
  }
}
