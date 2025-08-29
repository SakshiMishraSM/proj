// edit_details_logic.dart
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyota_user/presentation/create_family_tree/Colleague/edit_colleague_details/edit_colleague_details_state.dart';
import 'package:nyota_user/presentation/create_family_tree/user/user_controller.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/pro_image_editor.dart';

class EditColleagueDetailsLogic extends GetxController {
  final state = EditColleagueDetailsState();
  final hasChanges = false.obs;
  final userController = Get.find<UserController>();
  final ImagePicker _imagePicker = ImagePicker();

  late String initialPrefix;
  late bool initialIsMale;
  late String initialNickname;
  late String initialProfilePath;
  late List<String> initialPhotos;
  late String initialNote;
  late String initialBirthDate;
  late String initialMarriageDate;

  final TextEditingController birthDayController = TextEditingController();
  final TextEditingController birthMonthController = TextEditingController();
  final TextEditingController birthYearController = TextEditingController();

  final TextEditingController marriageDayController = TextEditingController();
  final TextEditingController marriageMonthController = TextEditingController();
  final TextEditingController marriageYearController = TextEditingController();

  final TextEditingController joiningDayController = TextEditingController();
  final TextEditingController joiningMonthController = TextEditingController();
  final TextEditingController joiningYearController = TextEditingController();

  final String initialName;
  final String initialImagePath;
  final String initialDescription;

  //final List<String> allPrefixes = ['Mr.', 'Mrs.', 'Ms.', 'Late'];

  final List<String> malePrefixes = ['Mr.', 'Mohd.'];

  // List of prefixes that force female gender
  final List<String> femalePrefixes = ['Mrs.', 'Ms.'];

  // List of prefixes that allow gender flexibility
  final List<String> flexibleGenderPrefixes = [
    'Dr.',
    'Er.',
    'Prof.',
    'Adv.',
    'CA.',
    'Col.',
    'Capt.',
  ];

  // Get all prefixes combined
  List<String> get allPrefixes => [
        ...malePrefixes,
        ...femalePrefixes,
        'Late',
        ...flexibleGenderPrefixes,
      ];

  EditColleagueDetailsLogic({
    required this.initialName,
    required this.initialImagePath,
    required this.initialDescription,
  }) {
    _initializeFromUserData();
    _storeInitialValues();
    _setupChangeListeners();

    // Listen to changes
    ever(state.nickname, (_) => checkForChanges());
    ever(state.profileImagePath, (_) => checkForChanges());
    ever(state.prefix, (_) => checkForChanges());
    ever(state.isMale, (_) => checkForChanges());
    ever(state.photos, (_) => checkForChanges());
    ever(state.note, (_) => checkForChanges());
  }

  void _initializeFromUserData() {
    final userData = userController.userData.value;

    state.nickname.value = userData.nickName;
    state.profileImagePath.value = userData.profileImagePath;
    state.prefix.value = userData.prefix;
    state.isMale.value = userData.isMale;
    state.photos.value = userData.photos;
    state.note.value = userData.note;
    state.hasProfileImage.value = userData.hasProfileImage;
    state.showDeathAnniversary.value = userData.showDeathAnniversary;

    if (userData.birthDate.isNotEmpty) {
      final parts = userData.birthDate.split('-');
      if (parts.length == 3) {
        birthDayController.text = parts[0];
        birthMonthController.text = parts[1];
        birthYearController.text = parts[2];
      }
    }

    if (userData.marriageDate.isNotEmpty) {
      final parts = userData.marriageDate.split('-');
      if (parts.length == 3) {
        marriageDayController.text = parts[0];
        marriageMonthController.text = parts[1];
        marriageYearController.text = parts[2];
      }
    }
  }

  void updateTitle(String value) {
    state.title.value = value;
    checkForChanges();
  }

  void updateCompanyName(String value) {
    state.companyName.value = value;
    checkForChanges();
  }

  void updateDateOfJoining(String value) {
    state.dateOfJoining.value = value;
    checkForChanges();
  }

  void _storeInitialValues() {
    initialPrefix = state.prefix.value;
    initialIsMale = state.isMale.value;
    initialNickname = state.nickname.value;
    initialProfilePath = state.profileImagePath.value;
    initialPhotos = [...state.photos];
    initialNote = state.note.value;
    initialBirthDate =
        '${birthDayController.text}-${birthMonthController.text}-${birthYearController.text}';
    initialMarriageDate =
        '${marriageDayController.text}-${marriageMonthController.text}-${marriageYearController.text}';
  }

  void _setupChangeListeners() {
    // Listen to all possible changes
    ever(state.nickname, (_) => checkForChanges());
    ever(state.profileImagePath, (_) => checkForChanges());
    ever(state.prefix, (_) => checkForChanges());
    ever(state.photos, (_) => checkForChanges());
    ever(state.note, (_) => checkForChanges());

    // Listen to text controller changes
    birthDayController.addListener(checkForChanges);
    birthMonthController.addListener(checkForChanges);
    birthYearController.addListener(checkForChanges);
    marriageDayController.addListener(checkForChanges);
    marriageMonthController.addListener(checkForChanges);
    marriageYearController.addListener(checkForChanges);
  }

  // // Listen to changes
  //   ever(state.nickname, (_) => checkForChanges());
  //   ever(state.profileImagePath, (_) => checkForChanges());
  //   ever(state.prefix, (_) => checkForChanges());
  //   ever(state.isMale, (_) => checkForChanges());
  //   ever(state.photos, (_) => checkForChanges());
  //   ever(state.note, (_) => checkForChanges());
  // }

  void checkForChanges() {
    final currentBirthDate =
        '${birthDayController.text}-${birthMonthController.text}-${birthYearController.text}';
    final currentMarriageDate =
        '${marriageDayController.text}-${marriageMonthController.text}-${marriageYearController.text}';

    hasChanges.value = state.nickname.value != initialNickname ||
        state.profileImagePath.value != initialProfilePath ||
        state.prefix.value != initialPrefix ||
        state.note.value != initialNote ||
        !listEquals(state.photos,
            initialPhotos) || // Import 'package:flutter/foundation.dart' for listEquals
        currentBirthDate != initialBirthDate ||
        currentMarriageDate != initialMarriageDate;
  }

  void updateNickName(String value) {
    state.nickname.value = value;
  }

  void updatePrefix(String? value) {
    if (value != null) {
      state.prefix.value = value;

      // Update gender based on prefix
      if (malePrefixes.contains(value)) {
        // Force male gender and show marriage date
        state.isMale.value = true;
        state.canChangeGender.value = false;
        state.showDeathAnniversary.value = false;
      } else if (femalePrefixes.contains(value)) {
        // Force female gender and show marriage date
        state.isMale.value = false;
        state.canChangeGender.value = false;
        state.showDeathAnniversary.value = false;
      } else if (value == 'Late') {
        // Allow gender selection and show death anniversary
        state.canChangeGender.value = true;
        state.showDeathAnniversary.value = true;
      } else if (flexibleGenderPrefixes.contains(value)) {
        // Allow gender selection but keep marriage date
        state.canChangeGender.value = true;
        state.showDeathAnniversary.value = false;
      }

      checkForChanges();
    }
  }

  void updateGender(bool value) {
    state.isMale.value = value;
  }

  void updateNote(String value) {
    state.note.value = value;
    hasChanges.value = true;

    // Update in userData
    userController.userData.value =
        userController.userData.value.copyWith(note: value);
    userController.saveUserData();
  }

  // void showImageSourceDialog() {
  //   // Implement image picker dialog
  // }

  Future<void> pickImage() async {
    try {
      final List<XFile>? images = await _imagePicker.pickMultiImage(
        imageQuality: 80,
      );

      if (images != null && images.isNotEmpty) {
        // Add new photos to existing photos
        final List<String> imagePaths =
            images.map((image) => image.path).toList();
        state.photos.addAll(imagePaths); // This updates the UI state

        // Update userData
        userController.userData.value = userController.userData.value.copyWith(
            photos: state.photos.toList() // Create a new list with all photos
            );
        await userController.saveUserData();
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
    state.photos.remove(path); // Remove from UI state

    // Update userData
    userController.userData.value =
        userController.userData.value.copyWith(photos: state.photos.toList());
    userController.saveUserData();
  }

  Future<void> pickProfileImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image != null) {
        state.profileImagePath.value = image.path;
        state.hasProfileImage.value = true;
        hasChanges.value = true;

        // Update userData using copyWith
        userController.userData.value = userController.userData.value
            .copyWith(profileImagePath: image.path, hasProfileImage: true);
        await userController.saveUserData();
      }
    } catch (e) {
      // ... error handling ...
    }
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

                // Save the edited image locally
                final directory = await getApplicationDocumentsDirectory();
                final savedImagePath =
                    '${directory.path}/profile_image_${DateTime.now().millisecondsSinceEpoch}.png';
                final savedFile = File(savedImagePath);
                await savedFile.writeAsBytes(editedBytes);

                // Return the saved image file
                Get.back(result: savedFile);
              },
            ),
          ),
        );

        if (editedImage != null) {
          debugPrint("Edited Image Received: ${editedImage.path}");

          // Update state and user data
          state.profileImagePath.value = editedImage.path;
          state.hasProfileImage.value = true;

          // Set changes flag to true
          hasChanges.value = true;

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
                style: Get.textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF865AEE),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF865AEE)),
                title: Text(
                  'Camera',
                  style: TextStyle(color: const Color(0xFF865AEE)),
                ),
                onTap: () {
                  Get.back();
                  _pickAndSetImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.photo_library, color: Color(0xFF865AEE)),
                title: Text(
                  'Gallery',
                  style: TextStyle(color: const Color(0xFF865AEE)),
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

  String? validateDay(String? value) {
    if (value == null || value.isEmpty) return null;
    final day = int.tryParse(value);
    if (day == null || day < 1 || day > 31) return 'Invalid day';
    return null;
  }

  String? validateMonth(String? value) {
    if (value == null || value.isEmpty) return null;
    final month = int.tryParse(value);
    if (month == null || month < 1 || month > 12) return 'Invalid month';
    return null;
  }

  String? validateYear(String? value) {
    if (value == null || value.isEmpty) return null;
    final year = int.tryParse(value);
    if (year == null || year < 1900 || year > DateTime.now().year)
      return 'Invalid year';
    return null;
  }

  Future<void> saveChanges() async {
    if (state.nickname.value.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a name',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      final birthDate =
          '${birthDayController.text}-${birthMonthController.text}-${birthYearController.text}';
      final marriageDate =
          '${marriageDayController.text}-${marriageMonthController.text}-${marriageYearController.text}';

      // Save all data to UserController
      userController.userData.update((val) {
        val?.nickName = state.nickname.value;
        val?.prefix = state.prefix.value;
        val?.isMale = state.isMale.value;
        val?.profileImagePath = state.profileImagePath.value;
        val?.photos = [...state.photos];
        val?.note = state.note.value;
        val?.birthDate = birthDate;
        val?.marriageDate = marriageDate;
        val?.hasProfileImage = state.hasProfileImage.value;
        val?.showDeathAnniversary = state.showDeathAnniversary.value;
      });

      await userController.saveUserData();
      Get.back(result: true);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save changes: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    // Remove listeners
    birthDayController.removeListener(checkForChanges);
    birthMonthController.removeListener(checkForChanges);
    birthYearController.removeListener(checkForChanges);
    marriageDayController.removeListener(checkForChanges);
    marriageMonthController.removeListener(checkForChanges);
    marriageYearController.removeListener(checkForChanges);

    // Dispose controllers
    birthDayController.dispose();
    birthMonthController.dispose();
    birthYearController.dispose();
    marriageDayController.dispose();
    marriageMonthController.dispose();
    marriageYearController.dispose();

    super.onClose();
  }
}
