import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/edit_person_details/edit_person_details_state.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/api_configs.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_api_service.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_utils.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/web_view/familytreelauncher.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/web_view/familytreescreen.dart';
import 'package:nyota_user/presentation/image_edit/image_edit_binding.dart';
import 'package:nyota_user/presentation/image_edit/image_edit_view.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/errors/failures.dart';

class ContactResult {
  final String name;
  final String phone;

  ContactResult({required this.name, required this.phone});
}

class EditPersonDetailsLogic extends GetxController {
  final state = EditPersonDetailsState();
  final Person person;
  final Function onUpdateComplete;
  bool isInitialized = false;

  // Services
  final FamilyTreeApiService _apiService = FamilyTreeApiService();
  final ImagePicker _imagePicker = ImagePicker();
  final nameController = TextEditingController();

  // Controllers
  final birthDayController = TextEditingController();
  final birthMonthController = TextEditingController();
  final birthYearController = TextEditingController();
  final marriageDayController = TextEditingController();
  final marriageMonthController = TextEditingController();
  final marriageYearController = TextEditingController();
  final noteController = TextEditingController();
  final phoneController = TextEditingController();

  // For date validation
  final Rx<int?> currentMonth = Rx<int?>(null);
  final Rx<int?> currentYear = Rx<int?>(null);

  // Flag to determine if the person is a root node
  final RxBool isRootNode = false.obs;

  // Original prefix (to know if we need to preserve root status)
  String? originalPrefix;

  // Prefix lists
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

  // Combined prefixes
  List<String> get allPrefixes => [
        ...malePrefixes,
        ...femalePrefixes,
        'Late', // Special behavior
        ...flexibleGenderPrefixes,
      ];

  final themeHelper = ThemeHelper();

  EditPersonDetailsLogic({
    required this.person,
    required this.onUpdateComplete,
  });

  @override
  void onInit() {
    super.onInit();
    _initializeControllers();
  }

  void _initializeControllers() {
    nameController.text = person.name;
    isRootNode.value =
        person.name.startsWith(RegExp(r'^(Mr\.|Mrs\.|Ms\.|Late)'));

    // Extract prefix and name
    String nameWithoutPrefix = person.name;
    String prefix = 'Mr.';

    // Check if this is a root node by seeing if it has a prefix
    bool hasPrefix = false;
    for (var pr in allPrefixes) {
      if (person.name.startsWith(pr)) {
        prefix = pr;
        nameWithoutPrefix = person.name.substring(pr.length).trim();
        hasPrefix = true;
        break;
      }
    }

    // Store the original prefix if this is a root node
    if (hasPrefix) {
      originalPrefix = prefix;
      isRootNode.value = true;
    } else {
      isRootNode.value = false;
    }

    // Set text controllers with initial values
    nameController.text = nameWithoutPrefix;
    state.nickName.value = nameWithoutPrefix;

    // Initialize phone controller
    phoneController.text = person.phone ?? '';

    // Parse and set birth date if available
    if (person.dateOfBirth != null && person.dateOfBirth!.isNotEmpty) {
      try {
        final DateTime birthDate = DateTime.parse(person.dateOfBirth!);
        birthDayController.text = birthDate.day.toString().padLeft(2, '0');
        birthMonthController.text = birthDate.month.toString().padLeft(2, '0');
        birthYearController.text = birthDate.year.toString();

        state.birthDay.value = birthDayController.text;
        state.birthMonth.value = birthMonthController.text;
        state.birthYear.value = birthYearController.text;
      } catch (e) {
        debugPrint('Error parsing birth date: $e');
      }
    }

    // Parse and set marriage/death date if available
    if (state.showDeathAnniversary.value &&
        person.dateOfDeathAnniversary != null &&
        person.dateOfDeathAnniversary!.isNotEmpty) {
      try {
        final DateTime date = DateTime.parse(person.dateOfDeathAnniversary!);
        marriageDayController.text = date.day.toString().padLeft(2, '0');
        marriageMonthController.text = date.month.toString().padLeft(2, '0');
        marriageYearController.text = date.year.toString();

        state.marriageDay.value = marriageDayController.text;
        state.marriageMonth.value = marriageMonthController.text;
        state.marriageYear.value = marriageYearController.text;
      } catch (e) {
        debugPrint('Error parsing death date: $e');
      }
    } else if (!state.showDeathAnniversary.value &&
        person.dateOfMarriage != null &&
        person.dateOfMarriage!.isNotEmpty) {
      try {
        final DateTime date = DateTime.parse(person.dateOfMarriage!);
        marriageDayController.text = date.day.toString().padLeft(2, '0');
        marriageMonthController.text = date.month.toString().padLeft(2, '0');
        marriageYearController.text = date.year.toString();

        state.marriageDay.value = marriageDayController.text;
        state.marriageMonth.value = marriageMonthController.text;
        state.marriageYear.value = marriageYearController.text;
      } catch (e) {
        debugPrint('Error parsing marriage date: $e');
      }
    }

    // Initialize note controller
    if (person.note != null) {
      noteController.text = person.note!;
      state.note.value = person.note!;
    }

    // Initialize profile image
    if (person.profilePicsUrls.isNotEmpty) {
      state.hasProfileImage.value = true;
      state.profileImagePath.value =
          person.profilePicsUrls[0].startsWith('http')
              ? person.profilePicsUrls[0]
              : ApiConfig.imageBaseUrl + person.profilePicsUrls[0];
    }

    // Initialize additional photos from image_urls/photos
    if (person.photos != null && person.photos.isNotEmpty) {
      for (String photoUrl in person.photos) {
        if (photoUrl.isNotEmpty) {
          state.existingPhotos.add(photoUrl);
        }
      }
      debugPrint(
          'Loaded ${state.existingPhotos.length} existing photos from server');
    }

    // Also load images from the 'images' field (API)
    if (person.images != null && person.images.isNotEmpty) {
      for (String imageUrl in person.images) {
        if (imageUrl.isNotEmpty && !state.existingPhotos.contains(imageUrl)) {
          state.existingPhotos.add(imageUrl);
        }
      }
      debugPrint(
          'Loaded images from person.images, total now: ${state.existingPhotos.length}');
    }

    // Parse and set birth date if available
    if (person.dateOfBirth != null && person.dateOfBirth!.isNotEmpty) {
      try {
        final DateTime birthDate = DateTime.parse(person.dateOfBirth!);
        birthDayController.text = birthDate.day.toString().padLeft(2, '0');
        birthMonthController.text = birthDate.month.toString().padLeft(2, '0');
        birthYearController.text = birthDate.year.toString();

        state.birthDay.value = birthDayController.text;
        state.birthMonth.value = birthMonthController.text;
        state.birthYear.value = birthYearController.text;
      } catch (e) {
        debugPrint('Error parsing birth date: $e');
      }
    }

    // Parse and set marriage/death date if available
    if (state.showDeathAnniversary.value &&
        person.dateOfDeathAnniversary != null &&
        person.dateOfDeathAnniversary!.isNotEmpty) {
      try {
        final DateTime date = DateTime.parse(person.dateOfDeathAnniversary!);
        marriageDayController.text = date.day.toString().padLeft(2, '0');
        marriageMonthController.text = date.month.toString().padLeft(2, '0');
        marriageYearController.text = date.year.toString();

        state.marriageDay.value = marriageDayController.text;
        state.marriageMonth.value = marriageMonthController.text;
        state.marriageYear.value = marriageYearController.text;
      } catch (e) {
        debugPrint('Error parsing death date: $e');
      }
    } else if (!state.showDeathAnniversary.value &&
        person.dateOfMarriage != null &&
        person.dateOfMarriage!.isNotEmpty) {
      try {
        final DateTime date = DateTime.parse(person.dateOfMarriage!);
        marriageDayController.text = date.day.toString().padLeft(2, '0');
        marriageMonthController.text = date.month.toString().padLeft(2, '0');
        marriageYearController.text = date.year.toString();

        state.marriageDay.value = marriageDayController.text;
        state.marriageMonth.value = marriageMonthController.text;
        state.marriageYear.value = marriageYearController.text;
      } catch (e) {
        debugPrint('Error parsing marriage date: $e');
      }
    }

    _initializeFormWithPersonData();
  }

  @override
  void onClose() {
    nameController.dispose();
    birthDayController.dispose();
    birthMonthController.dispose();
    birthYearController.dispose();
    marriageDayController.dispose();
    marriageMonthController.dispose();
    marriageYearController.dispose();
    noteController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  void _initializeFormWithPersonData() {
    if (person == null) return;

    // Extract prefix and name from full name
    String nameWithoutPrefix = person.name;
    String prefix = 'Mr.';

    // Try to extract prefix if present
    bool hasPrefix = false;
    for (var p in allPrefixes) {
      if (person.name.startsWith(p)) {
        prefix = p;
        nameWithoutPrefix = person.name.substring(p.length).trim();
        hasPrefix = true;
        break;
      }
    }

    state.nickName.value = nameWithoutPrefix;
    state.prefix.value = prefix;
    state.isMale.value = person.gender.toLowerCase() == 'male';
    state.showDeathAnniversary.value = prefix == 'Late';
    state.canChangeGender.value =
        prefix == 'Late' || flexibleGenderPrefixes.contains(prefix);
    state.personId.value = person.uuid;

    // Initialize note controller
    if (person.note != null) {
      noteController.text = person.note!;
      state.note.value = person.note!;
    }

    // Initialize phone controller
    if (person.phone != null && person.phone!.isNotEmpty) {
      phoneController.text = person.phone!;
    }

    // Initialize profile image
    if (person.profilePicsUrls.isNotEmpty) {
      state.hasProfileImage.value = true;
      state.profileImagePath.value =
          person.profilePicsUrls[0].startsWith('http')
              ? person.profilePicsUrls[0]
              : ApiConfig.imageBaseUrl + person.profilePicsUrls[0];
      state.isNetworkImage.value = true;
    }

    // Initialize additional photos from image_urls/photos
    if (person.photos != null && person.photos.isNotEmpty) {
      for (String photoUrl in person.photos) {
        if (photoUrl.isNotEmpty) {
          state.existingPhotos.add(photoUrl);
        }
      }
      debugPrint(
          'Loaded ${state.existingPhotos.length} existing photos from server');
    }

    // Also load images from the 'images' field (API)
    if (person.images != null && person.images.isNotEmpty) {
      for (String imageUrl in person.images) {
        if (imageUrl.isNotEmpty && !state.existingPhotos.contains(imageUrl)) {
          state.existingPhotos.add(imageUrl);
        }
      }
      debugPrint(
          'Loaded images from person.images, total now: ${state.existingPhotos.length}');
    }

    // Parse and set birth date if available
    if (person.dateOfBirth != null && person.dateOfBirth!.isNotEmpty) {
      try {
        final DateTime birthDate = DateTime.parse(person.dateOfBirth!);
        birthDayController.text = birthDate.day.toString().padLeft(2, '0');
        birthMonthController.text = birthDate.month.toString().padLeft(2, '0');
        birthYearController.text = birthDate.year.toString();

        state.birthDay.value = birthDayController.text;
        state.birthMonth.value = birthMonthController.text;
        state.birthYear.value = birthYearController.text;
      } catch (e) {
        debugPrint('Error parsing birth date: $e');
      }
    }

    // Parse and set marriage/death date if available
    if (state.showDeathAnniversary.value &&
        person.dateOfDeathAnniversary != null &&
        person.dateOfDeathAnniversary!.isNotEmpty) {
      try {
        final DateTime date = DateTime.parse(person.dateOfDeathAnniversary!);
        marriageDayController.text = date.day.toString().padLeft(2, '0');
        marriageMonthController.text = date.month.toString().padLeft(2, '0');
        marriageYearController.text = date.year.toString();

        state.marriageDay.value = marriageDayController.text;
        state.marriageMonth.value = marriageMonthController.text;
        state.marriageYear.value = marriageYearController.text;
      } catch (e) {
        debugPrint('Error parsing death date: $e');
      }
    } else if (!state.showDeathAnniversary.value &&
        person.dateOfMarriage != null &&
        person.dateOfMarriage!.isNotEmpty) {
      try {
        final DateTime date = DateTime.parse(person.dateOfMarriage!);
        marriageDayController.text = date.day.toString().padLeft(2, '0');
        marriageMonthController.text = date.month.toString().padLeft(2, '0');
        marriageYearController.text = date.year.toString();

        state.marriageDay.value = marriageDayController.text;
        state.marriageMonth.value = marriageMonthController.text;
        state.marriageYear.value = marriageYearController.text;
      } catch (e) {
        debugPrint('Error parsing marriage date: $e');
      }
    }
  }

  Future<void> deleteExistingPhoto(String photoUrl) async {
    try {
      // Show confirmation dialog
      final bool confirm = await Get.dialog<bool>(
            AlertDialog(
              title: Text(
                'Delete Photo?',
                style: GoogleFonts.quicksand(
                  fontWeight: FontWeight.bold,
                  color: themeHelper.primaryColor,
                ),
              ),
              content: Text(
                'Are you sure you want to delete this photo? This action cannot be undone.',
                style: GoogleFonts.quicksand(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(result: false),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.quicksand(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => Get.back(result: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: Text(
                    'Delete',
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ) ??
          false;

      if (confirm) {
        // Remove the photo from the state
        state.existingPhotos.remove(photoUrl);
        state.photosToDelete.add(photoUrl);

        debugPrint('Marked photo for deletion: $photoUrl');
        debugPrint('Photos to delete count: ${state.photosToDelete.length}');

        // Refresh the UI
        update();
      }
    } catch (e) {
      debugPrint('Error deleting photo: $e');
      FamilyTreeUtils.showErrorSnackbar('Error', 'Failed to delete photo');
    }
  }

  void updatePrefix(String newPrefix) {
    state.prefix.value = newPrefix;

    if (malePrefixes.contains(newPrefix)) {
      // Force male gender and show marriage date
      state.isMale.value = true;
      state.canChangeGender.value = false;
      state.showDeathAnniversary.value = false;
    } else if (femalePrefixes.contains(newPrefix)) {
      // Force female gender and show marriage date
      state.isMale.value = false;
      state.canChangeGender.value = false;
      state.showDeathAnniversary.value = false;
    } else if (newPrefix == 'Late') {
      // Allow gender selection and show death anniversary
      state.canChangeGender.value = true;
      state.showDeathAnniversary.value = true;
    } else if (flexibleGenderPrefixes.contains(newPrefix)) {
      // Allow gender selection but keep marriage date
      state.canChangeGender.value = true;
      state.showDeathAnniversary.value = false;
    }
  }

  // Format date in YYYY-MM-DD format
  String _formatDate(String day, String month, String year) {
    if (day.isEmpty || month.isEmpty || year.isEmpty) return '';

    final paddedDay = day.padLeft(2, '0');
    final paddedMonth = month.padLeft(2, '0');

    return '$year-$paddedMonth-$paddedDay';
  }

  // Date validation functions
  int getDaysInMonth(int month, int year) {
    if (month == 2) {
      // Check for leap year
      if ((year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)) {
        return 29;
      }
      return 28;
    }

    // Months with 31 days
    if ([1, 3, 5, 7, 8, 10, 12].contains(month)) {
      return 31;
    }

    // Months with 30 days
    return 30;
  }

  String? validateDay(String value) {
    if (value.isEmpty) return null;

    final day = int.tryParse(value);
    if (day == null) {
      showValidationError('Day must be a valid number');
      return '';
    }

    if (day < 1) {
      showValidationError('Day must be at least 1');
      return '';
    }

    // If we have both month and year, do complete validation
    if (currentMonth.value != null && currentYear.value != null) {
      final maxDays = getDaysInMonth(currentMonth.value!, currentYear.value!);
      if (day > maxDays) {
        showValidationError(
            '${currentMonth.value}/${currentYear.value} has only $maxDays days');
        return '';
      }
    } else if (day > 31) {
      // Basic validation if month/year not set
      showValidationError('Day cannot exceed 31');
      return '';
    }

    return null;
  }

  String? validateMonth(String value) {
    if (value.isEmpty) return null;

    final month = int.tryParse(value);
    if (month == null) {
      showValidationError('Month must be a valid number');
      return '';
    }

    if (month < 1) {
      showValidationError('Month must be at least 1');
      return '';
    }

    if (month > 12) {
      showValidationError('Month cannot exceed 12');
      return '';
    }

    currentMonth.value = month;

    // Revalidate day if it exists
    if (birthDayController.text.isNotEmpty) {
      validateDay(birthDayController.text);
    }

    return null;
  }

  String? validateYear(String value) {
    if (value.isEmpty) return null;

    final year = int.tryParse(value);
    final thisYear = DateTime.now().year;

    if (year == null) {
      showValidationError('Year must be a valid number');
      return '';
    }

    if (year < 1) {
      showValidationError('Year must be at least 1');
      return '';
    }

    if (year > thisYear) {
      showValidationError('Year cannot exceed current year ($thisYear)');
      return '';
    }

    currentYear.value = year;

    // Revalidate day if it exists
    if (birthDayController.text.isNotEmpty &&
        birthMonthController.text.isNotEmpty) {
      validateDay(birthDayController.text);
    }

    return null;
  }

  void showValidationError(String message) {
    Get.closeAllSnackbars();
    Get.snackbar(
      '',
      '',
      titleText: Text(
        'Invalid Input',
        style: GoogleFonts.quicksand(
          color: Colors.red,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      messageText: Text(
        message,
        style: GoogleFonts.quicksand(
          color: Colors.black87,
          fontSize: 14,
        ),
      ),
      backgroundColor: Colors.white,
      colorText: Colors.black87,
      borderRadius: 8,
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
    );
  }

  void updateNickName(String value) {
    state.nickName.value = value;
  }

  void updateGender(bool isMale) {
    // Only allow gender update if prefix is 'Late' or canChangeGender is true
    if (state.prefix.value == 'Late' || state.canChangeGender.value) {
      state.isMale.value = isMale;
    }
  }

  void updateNote(String value) {
    state.note.value = value;
  }

  Future<void> pickAndSetImage() async {
    try {
      // Close any existing dialogs
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        await _processPickedImage(image);
      }
    } catch (e) {
      debugPrint("Error in pickAndSetImage: $e");
      FamilyTreeUtils.showErrorSnackbar(
        'Error',
        'Failed to pick and edit image',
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
                title: const Text('Camera'),
                onTap: () async {
                  // Close the dialog first
                  Get.back();

                  final XFile? image = await _imagePicker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 80,
                  );

                  if (image != null) {
                    await _processPickedImage(image);
                  }
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.photo_library, color: Color(0xFF865AEE)),
                title: const Text('Gallery'),
                onTap: () {
                  // Close the dialog first
                  Get.back();
                  // Open gallery picker
                  pickAndSetImage();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _processPickedImage(XFile image) async {
    try {
      final editedImage = await Get.to<File?>(
        () => ProImageEditor.file(
          File(image.path),
          configs: ProImageEditorConfigs(
            layerInteraction: LayerInteractionConfigs(
              initialSelected: true,
              hideToolbarOnInteraction: true,
            ),
            mainEditor: MainEditorConfigs(
              style: MainEditorStyle(
                background: Colors.white,
                bottomBarBackground: themeHelper.primaryColor,
                appBarBackground: themeHelper.gradientStartColor,
              ),
            ),
          ),
          callbacks: ProImageEditorCallbacks(
            onImageEditingComplete: (Uint8List editedBytes) async {
              debugPrint("Image editing completed.");

              // Save the edited image locally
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
        state.profileImagePath.value = editedImage.path;
        state.hasProfileImage.value = true;
      }
    } catch (e) {
      debugPrint("Error processing image: $e");
      FamilyTreeUtils.showErrorSnackbar('Error', 'Failed to process image');
    }
  }

  Future<void> pickImage() async {
    try {
      // Replace pickMultipleImages with a properly supported method
      // ImagePicker doesn't have pickMultipleImages directly, use pickMultiImage instead
      final List<XFile>? images = await _imagePicker.pickMultiImage(
        imageQuality: 80,
      );

      if (images != null && images.isNotEmpty) {
        state.photos.addAll(images.map((image) => image.path).toList());
      }
    } catch (e) {
      FamilyTreeUtils.showErrorSnackbar(
        'Error',
        'Failed to pick images: ${e.toString()}',
      );
    }
  }

  void removePhoto(String path) {
    state.photos.remove(path);
  }

  Future<void> updatePerson() async {
    if (state.nickName.value.isEmpty) {
      FamilyTreeUtils.showErrorSnackbar('Error', 'Please enter a name');
      return;
    }

    if (person == null) {
      FamilyTreeUtils.showErrorSnackbar('Error', 'No person data available');
      return;
    }

    // Show loading indicator
    Get.dialog(
      const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF865AEE)),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      // Create the multipart request directly
      var request = http.MultipartRequest(
        'PATCH',
        Uri.parse(ApiConfig.updatePerson(person.uuid)),
      );

      // Get authentication token
      final token = await PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      // Add authentication headers
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Add basic fields
      request.fields['name'] = isRootNode.value
          ? '${state.prefix.value} ${state.nickName.value}'.trim()
          : state.nickName.value.trim();
      request.fields['gender'] = state.isMale.value ? 'Male' : 'Female';
      request.fields['is_alive'] = (state.prefix.value != 'Late').toString();

      // Add phone if available
      if (phoneController.text.isNotEmpty) {
        request.fields['phone'] = phoneController.text.trim();
      }

      // Add birth date if available
      if (birthDayController.text.isNotEmpty &&
          birthMonthController.text.isNotEmpty &&
          birthYearController.text.isNotEmpty) {
        request.fields['date_of_birth'] = _formatDate(
          birthDayController.text,
          birthMonthController.text,
          birthYearController.text,
        );
      }

      // Add marriage or death date if available
      if (marriageDayController.text.isNotEmpty &&
          marriageMonthController.text.isNotEmpty &&
          marriageYearController.text.isNotEmpty) {
        final formattedDate = _formatDate(
          marriageDayController.text,
          marriageMonthController.text,
          marriageYearController.text,
        );

        if (state.showDeathAnniversary.value) {
          request.fields['date_of_death_anniversary'] = formattedDate;
        } else {
          request.fields['date_of_marriage'] = formattedDate;
        }
      }

      // Add note if available
      if (state.note.value.isNotEmpty) {
        request.fields['note'] = state.note.value;
      }

      // Add photos to delete as a comma-separated list
      if (state.photosToDelete.isNotEmpty) {
        request.fields['photos_to_delete'] = state.photosToDelete.join(',');
        debugPrint(
            'Sending photos to delete: ${state.photosToDelete.join(',')}');
      }

      // Handle profile image
      if (state.hasProfileImage.value &&
          state.profileImagePath.value.isNotEmpty) {
        if (!state.isNetworkImage.value) {
          // Only send the file if it's a local file, not a network URL
          final profileImage = File(state.profileImagePath.value);
          if (await profileImage.exists()) {
            request.files.add(await http.MultipartFile.fromPath(
                'profile_pics', profileImage.path));
            debugPrint('Added profile image: ${profileImage.path}');
          }
        }
      }

      // Add newly added photos with the key 'images'
      for (String photoPath in state.photos) {
        final file = File(photoPath);
        if (await file.exists()) {
          request.files
              .add(await http.MultipartFile.fromPath('images', file.path));
          debugPrint('Added new photo: ${file.path}');
        }
      }

      // Send the request
      final streamResponse = await request.send();
      final response = await http.Response.fromStream(streamResponse);

      // Close loading dialog
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);

        debugPrint('Person update response: $responseData');

        // Check for profile image URL updates
        if (responseData.containsKey('profile_pics_urls') &&
            responseData['profile_pics_urls'] is List &&
            responseData['profile_pics_urls'].isNotEmpty) {
          debugPrint(
              'Updated profile image: ${responseData['profile_pics_urls'][0]}');
        }

        // Check for image URLs updates
        if (responseData.containsKey('image_urls') &&
            responseData['image_urls'] is List) {
          debugPrint('Updated image URLs: ${responseData['image_urls']}');
        }

        FamilyTreeUtils.showSuccessSnackbar(
          'Success',
          'Person details updated successfully',
        );

        // Call the callback to refresh data
        if (onUpdateComplete != null) {
          onUpdateComplete();
        }

        // Navigate directly to family tree visualization
        Get.to(() => FamilyTreeLauncher());
      } else {
        debugPrint('Error response: ${response.body}');
        FamilyTreeUtils.showErrorSnackbar(
          'Error',
          'Failed to update person: ${response.statusCode}',
        );
      }
    } catch (e) {
      // Close loading dialog on error
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      debugPrint("Error updating person: $e");
      FamilyTreeUtils.showErrorSnackbar(
        'Error',
        'Failed to update person: ${e.toString()}',
      );
    }
  }

  Future<void> pickContact() async {
    try {
      // Request permission first
      if (!await Permission.contacts.request().isGranted) {
        FamilyTreeUtils.showErrorSnackbar('Permission Denied',
            'Contact access is needed to select phone numbers');
        return;
      }

      // Fetch contacts
      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );

      if (contacts.isEmpty) {
        FamilyTreeUtils.showErrorSnackbar(
            'No Contacts', 'No contacts found on device');
        return;
      }

      final themeHelper = ThemeHelper();
      final RxString searchQuery = ''.obs;
      final RxList<Contact> filteredContacts = contacts.obs;

      // Filter contacts function
      void filterContacts(String query) {
        if (query.isEmpty) {
          filteredContacts.value = contacts;
        } else {
          filteredContacts.value = contacts.where((contact) {
            return contact.displayName
                .toLowerCase()
                .contains(query.toLowerCase());
          }).toList();
        }
      }

      // Show contacts in a dialog with search
      final result = await Get.dialog<ContactResult>(
        Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            width: double.infinity,
            height: 500,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.contacts,
                      color: themeHelper.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Select Contact',
                      style: GoogleFonts.quicksand(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: themeHelper.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Search field
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search contacts...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    searchQuery.value = value;
                    filterContacts(value);
                  },
                ),

                const SizedBox(height: 8),

                // Contacts list
                Expanded(
                  child: Obx(() {
                    if (filteredContacts.isEmpty) {
                      return const Center(
                        child: Text('No contacts found'),
                      );
                    }

                    return ListView.builder(
                      itemCount: filteredContacts.length,
                      itemBuilder: (context, index) {
                        final contact = filteredContacts[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                themeHelper.primaryColor.withOpacity(0.2),
                            child: Text(
                              contact.displayName.isNotEmpty
                                  ? contact.displayName[0]
                                  : '?',
                              style: TextStyle(
                                color: themeHelper.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(contact.displayName),
                          onTap: () async {
                            // Get full contact details
                            final fullContact =
                                await FlutterContacts.getContact(contact.id);
                            if (fullContact == null ||
                                fullContact.phones.isEmpty) {
                              FamilyTreeUtils.showErrorSnackbar(
                                  'No Phone Number',
                                  'Contact has no phone number');
                              return;
                            }

                            Get.back(
                                result: ContactResult(
                              name: fullContact.displayName,
                              phone: fullContact.phones.first.number,
                            ));
                          },
                        );
                      },
                    );
                  }),
                ),

                TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.quicksand(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      if (result != null) {
        phoneController.text = result.phone;
      }
    } catch (e) {
      debugPrint('Error picking contact: $e');
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to pick contact: ${e.toString()}');
    }
  }
}
