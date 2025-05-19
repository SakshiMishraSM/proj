import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyota_user/presentation/create_family_tree/add_friends/add_friends_state.dart';

class AddFriendsLogic extends GetxController {
  final state = AddFriendsState();
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> pickImage() async {
    try {
      final List<XFile>? images = await _imagePicker.pickMultiImage(
        imageQuality: 80,
      );

      if (images != null && images.isNotEmpty) {
        state.photos.addAll(images.map((image) => image.path));
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick images',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void removePhoto(String path) {
    state.photos.remove(path);
  }

  Future<void> pickPhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        state.photos.add(image.path);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void updateGender(bool value) {
    state.isMale.value = value;
  }

  void updateIsAlive(bool value) {
    state.isAlive.value = value;
  }

  void updateNickName(String value) {
    state.nickName.value = value;
  }

  void updateFullName(String value) {
    state.fullName.value = value;
  }

  void updateNote(String value) {
    state.note.value = value;
  }

  void showImageSourceDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Image Source',
                style: Get.textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF865AEE),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF865AEE)),
                title: const Text('Camera'),
                onTap: () {
                  Get.back();
                  pickProfileImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.photo_library, color: Color(0xFF865AEE)),
                title: const Text('Gallery'),
                onTap: () {
                  Get.back();
                  pickProfileImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> pickProfileImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: source);

      if (image != null) {
        // Update the state with the selected image path
        state.profileImagePath.value = image.path;
        state.hasProfileImage.value = true;
      }
    } catch (e) {
      // Handle any errors that occur during image selection
      Get.snackbar(
        'Error',
        'Failed to pick image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> savePerson() async {
    if (state.nickName.value.isEmpty || state.fullName.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill in all required fields',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      // Implement your save logic here
      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save person details',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
