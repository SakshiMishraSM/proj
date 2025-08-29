import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyota_user/core/theme/theme_helper.dart'; // Add this import
import 'package:nyota_user/presentation/create_family_tree/Colleague/colleague_tree/Colleague_tree.dart';
import 'package:nyota_user/presentation/create_family_tree/Colleague/colleague_tree/colleague_member.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/pro_image_editor.dart';

import 'add_colleague_state.dart';

class AddColleagueLogic extends GetxController {
  final state = AddColleagueState();
  final ImagePicker _imagePicker = ImagePicker();

  final List<String> malePrefixes = ['Mr.'];
  final List<String> femalePrefixes = ['Mrs.', 'Ms.'];
  final List<String> flexibleGenderPrefixes = [
    'Dr.',
    'Er.',
    'Prof.',
    'Adv.',
    'CA.',
    'Col.',
    'Capt.',
  ];

  List<String> get allPrefixes => [
    ...malePrefixes,
    ...femalePrefixes,
    'Late',
    ...flexibleGenderPrefixes,
  ];

  final birthDayController = TextEditingController();
  final birthMonthController = TextEditingController();
  final birthYearController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    // Reset all state to default values
    state.nickName.value = '';
    state.prefix.value = 'Mr.';
    state.isMale.value = true;
    state.canChangeGender.value = false;
    state.showDeathAnniversary.value = false;
    state.profileImagePath.value = '';
    state.photos.clear();
    state.note.value = '';
    state.hasProfileImage.value = false;
    state.showDeathAnniversary.value = false;

    // Clear all controllers
    birthDayController.clear();
    birthMonthController.clear();
    birthYearController.clear();
  }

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

  final isValid = false.obs; // Add this for tracking form validity

  // Validation methods
  String? validateDay(String value) {
    if (value.isEmpty) return null;

    final day = int.tryParse(value);
    if (day == null || day < 1) {
      Get.snackbar(
        'Error',
        'Day must be a valid number',
        snackPosition: SnackPosition.BOTTOM,
      );
      return '';
    }

    if (day > 31) {
      Get.snackbar(
        'Error',
        'Day cannot exceed 31',
        snackPosition: SnackPosition.BOTTOM,
      );
      return '';
    }

    return null;
  }

  String? validateMonth(String value) {
    if (value.isEmpty) return null;

    final month = int.tryParse(value);
    if (month == null || month < 1) {
      Get.snackbar(
        'Error',
        'Month must be a valid number',
        snackPosition: SnackPosition.BOTTOM,
      );
      return '';
    }

    if (month > 12) {
      Get.snackbar(
        'Error',
        'Month cannot exceed 12',
        snackPosition: SnackPosition.BOTTOM,
      );
      return '';
    }

    return null;
  }

  String? validateYear(String value) {
    if (value.isEmpty) return null;

    final year = int.tryParse(value);
    final currentYear = DateTime.now().year;

    if (year == null || year < 1900) {
      Get.snackbar(
        'Error',
        'Please enter a valid year',
        snackPosition: SnackPosition.BOTTOM,
      );
      return '';
    }

    if (year > currentYear) {
      Get.snackbar(
        'Error',
        'Year cannot exceed current year',
        snackPosition: SnackPosition.BOTTOM,
      );
      return '';
    }

    return null;
  }

  void checkFormValidity() {
    isValid.value = state.nickName.value.trim().isNotEmpty &&
        state.title.value.trim().isNotEmpty &&
        state.companyName.value.trim().isNotEmpty;
  }

  // Update methods
  void updateNickName(String value) {
    state.nickName.value = value;
    checkFormValidity();
  }

  void updateTitle(String value) {
    state.title.value = value;
    checkFormValidity();
  }

  void updateCompanyName(String value) {
    state.companyName.value = value;
    checkFormValidity();
  }

  void updatePrefix(String value) {
    state.prefix.value = value;

    if (malePrefixes.contains(value)) {
      // Force male gender and hide death anniversary
      state.isMale.value = true;
      state.canChangeGender.value = false;
      state.showDeathAnniversary.value = false;
    } else if (femalePrefixes.contains(value)) {
      // Force female gender and hide death anniversary
      state.isMale.value = false;
      state.canChangeGender.value = false;
      state.showDeathAnniversary.value = false;
    } else if (value == 'Late') {
      // Allow gender selection and show death anniversary
      state.canChangeGender.value = true;
      state.showDeathAnniversary.value = true;
    } else if (flexibleGenderPrefixes.contains(value)) {
      // Allow gender selection but hide death anniversary
      state.canChangeGender.value = true;
      state.showDeathAnniversary.value = false;
    }
  }

  void updateDateOfJoining(String value) {
    state.dateOfJoining.value = value;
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
    // Only allow gender update if prefix is 'Late' or canChangeGender is true
    if (state.prefix.value == 'Late' || state.canChangeGender.value) {
      state.isMale.value = value;
    }
  }

  void updateIsAlive(bool value) {
    state.isAlive.value = value;
  }

  void updateNote(String value) {
    state.note.value = value;
  }

  // Update the showImageSourceDialog method to use ThemeHelper
  void showImageSourceDialog() {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Image Source',
                style: TextStyle(
                  fontSize: ThemeHelper().sectionTitleSize,
                  fontWeight: FontWeight.bold,
                  color: ThemeHelper().primaryColor,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.camera_alt, color: ThemeHelper().primaryColor),
                title: Text(
                  'Camera',
                  style: TextStyle(
                    fontSize: ThemeHelper().bodyTextSize,
                    color: Colors.black87,
                  ),
                ),
                onTap: () {
                  Get.back();
                  _pickAndSetImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: ThemeHelper().primaryColor),
                title: Text(
                  'Gallery',
                  style: TextStyle(
                    fontSize: ThemeHelper().bodyTextSize,
                    color: Colors.black87,
                  ),
                ),
                onTap: () {
                  Get.back();
                  _pickAndSetImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickAndSetImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image != null) {
        debugPrint("Original Image Picked: ${image.path}");

        final editedImage = await Get.to<File?>(
              () => ProImageEditor.file(
            File(image.path),
            configs: ProImageEditorConfigs(),
            callbacks: ProImageEditorCallbacks(
              onImageEditingComplete: (Uint8List editedBytes) async {
                debugPrint("Image editing completed.");

                final directory = await getApplicationDocumentsDirectory();
                final savedImagePath =
                    '${directory.path}/profile_image_${DateTime.now().millisecondsSinceEpoch}.png';
                final savedFile = File(savedImagePath);
                await savedFile.writeAsBytes(editedBytes);

                Get.back(result: savedFile);
              },
            ),
          ),
        );

        if (editedImage != null) {
          debugPrint("Edited Image Received: ${editedImage.path}");

          state.profileImagePath.value = editedImage.path;
          state.hasProfileImage.value = true;

          debugPrint("Updated Profile Image Path: ${editedImage.path}");
        }
      }
    } catch (e) {
      debugPrint("Error in pickAndSetImage: $e");
      Get.snackbar(
        'Error',
        'Failed to pick and edit image',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> savePerson() async {
    if (state.nickName.value.isEmpty || state.title.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill in name and title',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      final rootMember = CompanyMember(
        id: 'root',
        name: 'Saksham',
        imagePath: state.profileImagePath.value,
        title: 'Flutter',
        relation: 'root',
        description: 'Developer',
      );

      Get.to(() => CompanyTree(rootMember: rootMember));
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save person details',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}