import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:flutter/material.dart';

class ImageUtils {
  static final ImagePicker _picker = ImagePicker();

  static Future<List<XFile>?> pickMultipleImages() async {
    try {
      return await _picker.pickMultiImage();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick multiple images: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }
  }
}
