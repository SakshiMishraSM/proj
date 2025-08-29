import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/data/apiClient/base_api.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/edit_person_details/edit_person_details_logic.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/api_configs.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_api_service.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_utils.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_visualization.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/web_view/familytreelauncher.dart';
import 'package:nyota_user/presentation/create_family_tree/user/user_controller.dart';
import 'package:nyota_user/presentation/create_family_tree/utils/image_utils.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'add_person_state.dart';
import '../../image_edit/widgets/custom_text_color_picker.dart';
import 'package:http/http.dart' as http;
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/errors/failures.dart';

class AddPersonLogic extends GetxController {
  final state = AddPersonState();
  final ThemeHelper themeHelper = ThemeHelper();

  // Use the NetworkApiServices directly
  final NetworkApiServices _apiServices = NetworkApiServices();
  final String _apiEndpoint = ApiConfig.createPerson();
  final FamilyTreeApiService _apiService = FamilyTreeApiService();

  // final FamilyTreeRepository _familyTreeRepo = Get.put(FamilyTreeRepository());
  final ImagePicker _imagePicker = ImagePicker();
  final userController = Get.find<UserController>();
  final List<String> flexibleGenderPrefixes = [
    'Dr.',
    'Er.',
    'Prof.',
    'Adv.',
    'CA.',
    'Col.',
    'Capt.',
  ];

  Person? relatedPerson;
  String relationshipType = '';
  bool isAddingRelation = false;
  bool isEditing = false;

  final birthDayController = TextEditingController();
  final birthMonthController = TextEditingController();
  final birthYearController = TextEditingController();

  final Rx<int?> currentMonth = Rx<int?>(null);
  final Rx<int?> currentYear = Rx<int?>(null);

  // Text editing controllers for marriage date
  final marriageDayController = TextEditingController();
  final marriageMonthController = TextEditingController();
  final marriageYearController = TextEditingController();
  final phoneController = TextEditingController();

  // For ProImageEditor
  final isLoading = false.obs;

  String _formatDate(String day, String month, String year) {
    if (day.isEmpty || month.isEmpty || year.isEmpty) return '';

    // Ensure proper padding with leading zeros
    final paddedDay = day.padLeft(2, '0');
    final paddedMonth = month.padLeft(2, '0');

    return '$year-$paddedMonth-$paddedDay';
  }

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
    marriageDayController.clear();
    marriageMonthController.clear();
    marriageYearController.clear();
    phoneController.clear();
  }

  void _initializeControllers() {
    final userData = userController.userData.value;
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

    state.nickName.value = userData.nickName;
    state.prefix.value = userData.prefix;
    state.isMale.value = userData.isMale;
    state.profileImagePath.value = userData.profileImagePath;
    state.photos.value = userData.photos;
    state.note.value = userData.note;
    state.hasProfileImage.value = userData.hasProfileImage;
    state.showDeathAnniversary.value = userData.showDeathAnniversary;
  }

  void showValidationError(String message) {
    Get.closeAllSnackbars(); // Close any existing snackbars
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

  // Add this helper function for calculating days in month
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

    // Allow entering "0" but with validation when complete
    if (value == "0") return null;

    final day = int.tryParse(value);
    if (day == null) {
      showValidationError('Day must be a valid number');
      return '';
    }

    if (day < 1 || day > 31) {
      showValidationError('Day must be between 01 and 31');
      return '';
    }

    // Only format with leading zero when the entry is complete (length is 1)
    // This allows typing "1" and getting "01" but also typing "12" directly
    if (value.length == 1 && day < 10) {
      // Don't auto-format while typing - just validate
      return null;
    }

    return null;
  }

  String? validateMonth(String value) {
    if (value.isEmpty) return null;

    // Allow entering "0" but with validation when complete
    if (value == "0") return null;

    final month = int.tryParse(value);
    if (month == null) {
      showValidationError('Month must be a valid number');
      return '';
    }

    if (month < 1 || month > 12) {
      showValidationError('Month must be between 01 and 12');
      return '';
    }

    // Only format with leading zero when the entry is complete (length is 1)
    if (value.length == 1 && month < 10) {
      // Don't auto-format while typing - just validate
      return null;
    }

    // Update the current month for cross-validation
    currentMonth.value = month;

    // Re-validate day if necessary
    if (birthDayController.text.isNotEmpty) {
      validateDay(birthDayController.text);
    }

    return null;
  }

  String? validateYear(String value) {
    if (value.isEmpty) return null;

    final year = int.tryParse(value);
    final currentYear = DateTime.now().year;

    if (year == null) {
      showValidationError('Year must be a valid number');
      return '';
    }

    if (year < 1) {
      showValidationError('Year must be at least 1');
      return '';
    }

    if (year > currentYear) {
      showValidationError('Year cannot exceed current year ($currentYear)');
      return '';
    }

    this.currentYear.value = year;

    // Revalidate day if it exists
    if (birthDayController.text.isNotEmpty &&
        birthMonthController.text.isNotEmpty) {
      validateDay(birthDayController.text);
    }

    return null;
  }

  // List of prefixes that force male gender
  final List<String> malePrefixes = ['Mr.'];

  // List of prefixes that force female gender
  final List<String> femalePrefixes = ['Mrs.', 'Ms.'];

  // Get all prefixes combined
  List<String> get allPrefixes => [
        ...malePrefixes,
        ...femalePrefixes,
        'Late', // Keep Late separate as it has special behavior
        ...flexibleGenderPrefixes,
      ];

  void updatePrefix(String newPrefix) {
    state.prefix.value = newPrefix;

    if (malePrefixes.contains(newPrefix)) {
      // Force male gender and show marriage date
      state.isMale.value = true;
      state.canChangeGender.value = false;
      state.showDeathAnniversary.value = false; // Add this line
    } else if (femalePrefixes.contains(newPrefix)) {
      // Force female gender and show marriage date
      state.isMale.value = false;
      state.canChangeGender.value = false;
      state.showDeathAnniversary.value = false; // Add this line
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

  Future<bool> requestPhotoPermission() async {
    var status = await Permission.photos.status;
    if (status.isDenied) {
      status = await Permission.photos.request();
    }
    if (status.isPermanentlyDenied) {
      // Open app settings if permission is permanently denied
      await openAppSettings();
      return false;
    }
    return status.isGranted;
  }

  void updateGender(bool value) {
    // Only allow gender update if prefix is 'Late' or canChangeGender is true
    if (state.prefix.value == 'Late' || state.canChangeGender.value) {
      state.isMale.value = value;
    }
  }

  Future<void> pickImage() async {
    try {
      final List<XFile>? images = await ImageUtils.pickMultipleImages();
      if (images != null && images.isNotEmpty) {
        final List<String> imagePaths =
            images.map((image) => image.path).toList();
        state.photos.addAll(imagePaths);

        userController.userData.value = userController.userData.value
            .copyWith(photos: state.photos.toList());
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

  void updateNickName(String value) {
    state.nickName.value = value;
  }

  void updateProfileImagePath(String value) {
    state.profileImagePath.value = value;
  }

  void updateNote(String value) {
    state.note.value = value;

    // Also update in userData
    userController.userData.value =
        userController.userData.value.copyWith(note: value);
    userController.saveUserData();
  }

  // Enhanced image source dialog similar to EditProfileScreen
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
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF865AEE),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF865AEE)),
                title: Text(
                  'Camera',
                  style: GoogleFonts.quicksand(
                    color: Colors.black87,
                    fontSize: 16,
                  ),
                ),
                onTap: () {
                  Get.back();
                  _pickAndEditProfileImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.photo_library, color: Color(0xFF865AEE)),
                title: Text(
                  'Gallery',
                  style: GoogleFonts.quicksand(
                    color: Colors.black87,
                    fontSize: 16,
                  ),
                ),
                onTap: () {
                  Get.back();
                  _pickAndEditProfileImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method for processing edited image if needed
  Future<Uint8List> _processEditedImage(Uint8List bytes) async {
    // In a real implementation, you might do image processing here
    // For now, just return the original bytes
    return bytes;
  }

  // Sticker picker helper if needed
  Future<File?> _showImagePickerSheet() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      return File(image.path);
    }
    return null;
  }

  // New implementation matching the EditProfileController's implementation
  Future<void> _pickAndEditProfileImage(ImageSource source) async {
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
            configs: ProImageEditorConfigs(
              layerInteraction: LayerInteractionConfigs(
                // Core interaction settings
                initialSelected: true,
                hideToolbarOnInteraction: true,
                widgets: LayerInteractionWidgets(),
                // Visual style
                style: LayerInteractionStyle(),
              ),
              mainEditor: MainEditorConfigs(
                enableZoom: true,
                widgets: MainEditorWidgets(
                  appBar: (editor, rebuildStream) => ReactiveAppbar(
                    stream: rebuildStream,
                    builder: (_) => AppBar(
                      backgroundColor: themeHelper.gradientStartColor,
                      leading: IconButton(
                        icon: Icon(Icons.arrow_back,
                            color: themeHelper.primaryColor),
                        onPressed: () => Get.back(),
                      ),
                      actions: [
                        // Undo Button
                        IconButton(
                          icon: Icon(Icons.undo,
                              color: editor.canUndo
                                  ? themeHelper.primaryColor
                                  : Colors.grey),
                          onPressed: editor.canUndo ? editor.undoAction : null,
                        ),
                        // Redo Button
                        IconButton(
                          icon: Icon(Icons.redo,
                              color: editor.canRedo
                                  ? themeHelper.primaryColor
                                  : Colors.grey),
                          onPressed: editor.canRedo ? editor.redoAction : null,
                        ),
                        // Save Button
                        IconButton(
                          icon: Icon(Icons.check,
                              color: themeHelper.primaryColor),
                          onPressed: () {
                            editor.doneEditing();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                enableCloseButton: true,
                style: MainEditorStyle(
                  background: Colors.white,
                  bottomBarBackground: themeHelper.primaryColor,
                  appBarBackground: themeHelper.gradientStartColor,
                ),
              ),
              paintEditor: PaintEditorConfigs(
                  icons: PaintEditorIcons(bottomNavBar: Icons.design_services)),
              textEditor: TextEditorConfigs(
                  icons: TextEditorIcons(bottomNavBar: Icons.text_fields_sharp),
                  widgets: TextEditorWidgets(
                    colorPicker: (editorState, rebuildStream, currentColor, setColor) {
                      return ReactiveWidget(
                        stream: rebuildStream,
                        builder: (_) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomTextColorPicker(
                              currentColor: currentColor,
                              onColorChanged: setColor,
                              editorState: editorState,
                              rebuildStream: rebuildStream,
                            ),
                          ],
                        ),
                      );
                    },
                  )),
              tuneEditor: TuneEditorConfigs(
                  icons: TuneEditorIcons(bottomNavBar: Icons.light_mode)),
              designMode: ImageEditorDesignMode.material,
              theme: ThemeHelper().themeData(),
              stickerEditor: StickerEditorConfigs(
                icons: StickerEditorIcons(bottomNavBar: Icons.sticky_note_2),
                enabled: true,
                builder: (setLayer, scrollController) {
                  final Map<String, List<String>> stickerCategories = {
                    'Stickers': [
                      'assets/images/logo.png'
                    ], // Use appropriate image constant
                  };

                  return DefaultTabController(
                    length: stickerCategories.length + 1,
                    child: Column(
                      children: [
                        TabBar(
                          indicator: BoxDecoration(
                            color: themeHelper.primaryColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          isScrollable: true,
                          tabs: [
                            ...stickerCategories.keys
                                .map((category) => Tab(text: category)),
                            Tab(icon: Icon(Icons.add)),
                          ],
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              ...stickerCategories.values.map((stickers) {
                                return GridView.builder(
                                  controller: scrollController,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                  ),
                                  itemCount: stickers.length,
                                  itemBuilder: (context, index) {
                                    return GestureDetector(
                                      onTap: () {
                                        setLayer(
                                          WidgetLayer(
                                            widget: Image.asset(
                                              stickers[index],
                                              width: 100,
                                              height: 100,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey.shade300),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Image.asset(
                                          stickers[index],
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }).toList(),
                              Center(
                                child: ElevatedButton.icon(
                                  icon: Icon(Icons.add),
                                  label: Text("Add Sticker"),
                                  onPressed: () async {
                                    File? stickerImage =
                                        await _showImagePickerSheet();
                                    if (stickerImage != null) {
                                      setLayer(WidgetLayer(
                                        widget: Image.file(stickerImage,
                                            width: 100, height: 100),
                                      ));
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            callbacks: ProImageEditorCallbacks(
              onImageEditingComplete: (Uint8List editedBytes) async {
                debugPrint("Image editing completed.");

                // Process the image to fix orientation issues
                final processedBytes = await _processEditedImage(editedBytes);

                // Save the processed image to a temporary file
                final directory = await getApplicationDocumentsDirectory();
                final savedImagePath =
                    '${directory.path}/edited_image_${DateTime.now().millisecondsSinceEpoch}.png';
                final savedFile = File(savedImagePath);
                await savedFile.writeAsBytes(processedBytes);

                Get.back(result: savedFile);
              },
            ),
          ),
        );

        if (editedImage != null) {
          debugPrint("Edited Image Received: ${editedImage.path}");

          // Update state variables
          state.profileImagePath.value = editedImage.path;
          state.hasProfileImage.value = true;

          // Update user data
          userController.userData.value =
              userController.userData.value.copyWith(
            profileImagePath: editedImage.path,
            hasProfileImage: true,
          );

          // Save changes to persistent storage
          await userController.saveUserData();

          debugPrint("Profile image updated successfully: ${editedImage.path}");
        }
      }
    } catch (e) {
      debugPrint("Error in _pickAndEditProfileImage: $e");
      Get.snackbar(
        'Error',
        'Failed to pick and edit image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
        duration: const Duration(seconds: 3),
      );
    }
  }

  Map<String, dynamic> _buildPersonData() {
    final Map<String, dynamic> formData = {
      'name': '${state.prefix.value} ${state.nickName.value}'.trim(),
      'gender': state.isMale.value ? 'Male' : 'Female',
      'is_alive': (state.prefix.value != 'Late').toString(),
      'uuid':
          '${DateTime.now().millisecondsSinceEpoch}', // Generate a unique UUID
    };

    // Add phone number if available
    if (phoneController.text.isNotEmpty) {
      // Remove any non-digit characters except for '+'
      String cleanedPhoneNumber =
          phoneController.text.replaceAll(RegExp(r'[^\d+]'), '');
      formData['phone'] = cleanedPhoneNumber;
    }

    // Add birth date if available
    if (birthDayController.text.isNotEmpty &&
        birthMonthController.text.isNotEmpty &&
        birthYearController.text.isNotEmpty) {
      formData['date_of_birth'] = _formatDate(
        birthDayController.text,
        birthMonthController.text,
        birthYearController.text,
      );
    }

    // Add marriage date if available
    if (marriageDayController.text.isNotEmpty &&
        marriageMonthController.text.isNotEmpty &&
        marriageYearController.text.isNotEmpty) {
      final marriageOrDeathDate = _formatDate(
        marriageDayController.text,
        marriageMonthController.text,
        marriageYearController.text,
      );

      if (state.showDeathAnniversary.value) {
        formData['date_of_death_anniversary'] = marriageOrDeathDate;
      } else {
        formData['date_of_marriage'] = marriageOrDeathDate;
      }
    }

    // Add note if available
    if (state.note.value.isNotEmpty) {
      formData['note'] = state.note.value;
    }

    // Add profile image if available
    if (state.hasProfileImage.value &&
        state.profileImagePath.value.isNotEmpty) {
      formData['profile_pics'] = File(state.profileImagePath.value);
    }

    return formData;
  }

  // Helper method to build data for updating an existing person
  Map<String, dynamic> _buildPersonUpdateData() {
    // Start with the basic person data
    Map<String, dynamic> formData = _buildPersonData();

    // Add the person ID for the update
    formData['uuid'] = relatedPerson?.uuid.toString() ?? state.personId.value;

    return formData;
  }

  // Helper method to build data for creating a relation
  Map<String, dynamic> _buildRelationshipData() {
    if (relatedPerson == null) {
      throw Exception('Related person is null');
    }

    // Map the relationship type to the API's expected values
    String relationshipTypeApi = _mapRelationshipTypeToApi();

    // Build the new person data
    Map<String, dynamic> newPersonData = _buildPersonData();

    // Remove profile_pics from newPersonData since it's a File object and needs special handling
    File? profilePics;
    if (newPersonData.containsKey('profile_pics')) {
      profilePics = newPersonData['profile_pics'] as File;
      newPersonData.remove('profile_pics');
    }

    // Build the relationship request data
    Map<String, dynamic> requestData = {
      'existing_person_id': relatedPerson!.uuid,
      'new_person': newPersonData,
      'relationship': {'relationship_type': relationshipTypeApi}
    };

    // Add profile_pics separately if available
    if (profilePics != null) {
      requestData['profile_pics'] = profilePics;
    }

    return requestData;
  }

  // Helper method to map our relationship types to API's relationship types
  String _mapRelationshipTypeToApi() {
    // Based on the relationship type and genders, determine the API relationship type
    switch (relationshipType) {
      case 'parent':
        return state.isMale.value ? 'father_to' : 'mother_to';
      case 'child':
        return state.isMale.value ? 'son_of' : 'daughter_of';
      case 'spouse':
        return 'spouse_of';
      case 'sibling':
        return 'sibling_of';
      default:
        return 'related_to'; // Default fallback
    }
  }

  void setRelationshipContext(Person existingPerson, String relationship) {
    relatedPerson = existingPerson;
    relationshipType = relationship;
    isAddingRelation = true;
    isEditing = false;

    // Reset form
    onInit();

    // Set appropriate default values based on relationship
    if (relationship == 'parent') {
      // For parents, set older age
      final currentYear = DateTime.now().year;
      birthYearController.text = (currentYear - 30).toString();

      // Default gender settings
      if (existingPerson.gender.toLowerCase() == 'male') {
        // If existing person is male, default parent could be female (mother)
        state.prefix.value = 'Mrs.';
        state.isMale.value = false;
      } else {
        // If existing person is female, default parent could be male (father)
        state.prefix.value = 'Mr.';
        state.isMale.value = true;
      }
    } else if (relationship == 'child') {
      // For children, set younger age
      final currentYear = DateTime.now().year;
      birthYearController.text = (currentYear - 5).toString();

      // Default prefix
      state.prefix.value = 'Mr.'; // Default, will be changed by user
    } else if (relationship == 'spouse') {
      // For spouse, set opposite gender of related person
      if (relatedPerson?.gender.toLowerCase() == 'male') {
        state.prefix.value = 'Mrs.';
        state.isMale.value = false;
      } else {
        state.prefix.value = 'Mr.';
        state.isMale.value = true;
      }

      // For spouse, copy the birth year if available
      if (relatedPerson?.dateOfBirth != null) {
        try {
          final relatedBirthDate = DateTime.parse(relatedPerson!.dateOfBirth!);
          birthYearController.text = relatedBirthDate.year.toString();
        } catch (e) {
          // Fallback to current year - 25
          final currentYear = DateTime.now().year;
          birthYearController.text = (currentYear - 25).toString();
        }
      }
    } else if (relationship == 'sibling') {
      // For siblings, copy birth year from related person if available
      if (relatedPerson?.dateOfBirth != null) {
        try {
          final relatedBirthDate = DateTime.parse(relatedPerson!.dateOfBirth!);
          birthYearController.text = relatedBirthDate.year.toString();
        } catch (e) {
          // Fallback
          final currentYear = DateTime.now().year;
          birthYearController.text = (currentYear - 25).toString();
        }
      }

      // Default prefix
      state.prefix.value = 'Mr.'; // Default, will be changed by user
    }
  }

  void loadExistingPersonData(Person person) {
    isEditing = true;
    isAddingRelation = false;
    relatedPerson = person;

    // Extract prefix and name
    final fullName = person.name;
    String prefix = 'Mr.';
    String name = fullName;

    // Try to extract prefix if present
    for (var p in allPrefixes) {
      if (fullName.startsWith(p)) {
        prefix = p;
        name = fullName.substring(p.length).trim();
        break;
      }
    }
    // Set basic information
    state.prefix.value = prefix;
    state.nickName.value = name;
    state.isMale.value = person.gender.toLowerCase() == 'male';

// Set birth date if available
    if (person.dateOfBirth != null && person.dateOfBirth!.isNotEmpty) {
      try {
        final birthDate = DateTime.parse(person.dateOfBirth!);
        birthDayController.text = birthDate.day.toString().padLeft(2, '0');
        birthMonthController.text = birthDate.month.toString().padLeft(2, '0');
        birthYearController.text = birthDate.year.toString();
      } catch (e) {
        debugPrint('Error parsing birth date: $e');
      }
    }

// Load other data fields as needed
    if (person.note != null) {
      state.note.value = person.note!;
    }

// Handle profile picture if available
    if (person.profilePicsUrls.isNotEmpty) {
      // This would need additional logic to handle remote images
      // For now, just noting that we'd need to handle it
      state.hasProfileImage.value = true;
    }
  }

  Future<void> savePerson() async {
    int treeId = 1; // fallback
    try {
      // Get authentication token
      final token = await PrefUtils.getString(AppConstants.accessToken, '');
      debugPrint(
          'Retrieved token from storage: ${token.isNotEmpty ? 'Token exists' : 'Token is empty'}');

      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      final treeResponse = await http.post(
        Uri.parse('http://nyota-backend-env.eba-z6aivmhx.ap-south-1.elasticbeanstalk.com/api/family_tree/family-tree/tree/'),
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'type': 'Family'}),
      );
      if (treeResponse.statusCode == 201) {
        final treeData = json.decode(treeResponse.body);
        if (treeData != null && treeData['id'] != null) {
          treeId = treeData['id'] is int
              ? treeData['id']
              : int.tryParse(treeData['id'].toString()) ?? 1;
        }
      }

      // Get user ID
      final userId = await PrefUtils.getString(AppConstants.id, '');
      debugPrint(
          'Retrieved user ID from storage: ${userId.isNotEmpty ? 'ID exists' : 'ID is empty'}');

      if (userId.isEmpty) {
        throw const AuthFailure(
          message: 'User ID not found, please login again',
        );
      }

      // Create a new multipart request directly
      var request =
          http.MultipartRequest('POST', Uri.parse(ApiConfig.createPerson()));

      // Add authentication headers
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // Add all basic fields
      request.fields['name'] =
          '${state.prefix.value} ${state.nickName.value}'.trim();
      request.fields['gender'] = state.isMale.value ? 'Male' : 'Female';
      request.fields['is_alive'] = (state.prefix.value != 'Late').toString();
      request.fields['uuid'] = DateTime.now().millisecondsSinceEpoch.toString();
      request.fields['parent_uuid'] =
          userId; // Add parent_uuid from current user
      request.fields['tree_id'] = treeId.toString(); // Use dynamic tree_id
      debugPrint('Base request fields: ${request.fields}');

      // Add phone number if available
      if (phoneController.text.isNotEmpty) {
        request.fields['phone'] =
            phoneController.text.replaceAll(RegExp(r'[^\d+]'), '');
        debugPrint('Added phone number: ${request.fields['phone']}');
      }

      // Add birth date if available
      if (birthDayController.text.isNotEmpty &&
          birthMonthController.text.isNotEmpty &&
          birthYearController.text.isNotEmpty) {
        final birthDate = _formatDate(
          birthDayController.text,
          birthMonthController.text,
          birthYearController.text,
        );
        request.fields['date_of_birth'] = birthDate;
        debugPrint('Added birth date: $birthDate');
      }

      // Add marriage date if available
      if (marriageDayController.text.isNotEmpty &&
          marriageMonthController.text.isNotEmpty &&
          marriageYearController.text.isNotEmpty) {
        final marriageOrDeathDate = _formatDate(
          marriageDayController.text,
          marriageMonthController.text,
          marriageYearController.text,
        );

        if (state.showDeathAnniversary.value) {
          request.fields['date_of_death_anniversary'] = marriageOrDeathDate;
          debugPrint('Added death anniversary date: $marriageOrDeathDate');
        } else {
          request.fields['date_of_marriage'] = marriageOrDeathDate;
          debugPrint('Added marriage date: $marriageOrDeathDate');
        }
      }

      // Add note if available
      if (state.note.value.isNotEmpty) {
        request.fields['note'] = state.note.value;
        debugPrint('Added note: ${state.note.value}');
      }

      // Add profile image if available
      if (state.hasProfileImage.value &&
          state.profileImagePath.value.isNotEmpty) {
        final profileImage = File(state.profileImagePath.value);
        if (await profileImage.exists()) {
          request.files.add(await http.MultipartFile.fromPath(
              'profile_pics', profileImage.path));
          debugPrint('Added profile image: ${profileImage.path}');
        } else {
          debugPrint('Profile image file does not exist: ${profileImage.path}');
        }
      }

      // Add ALL additional photos with the same field name 'images'
      for (String photoPath in state.photos) {
        final file = File(photoPath);
        if (await file.exists()) {
          request.files
              .add(await http.MultipartFile.fromPath('images', file.path));
          debugPrint('Added additional image: ${file.path}');
        } else {
          debugPrint('Additional image file does not exist: ${file.path}');
        }
      }

      debugPrint('Sending request with ${request.files.length} files');
      debugPrint('Request headers: ${request.headers}');
      debugPrint('Request fields: ${request.fields}');

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Response status code: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        debugPrint('Success response data: $responseData');

        // Check if images were saved
        if (responseData.containsKey('image_urls') &&
            responseData['image_urls'] is List &&
            responseData['image_urls'].isNotEmpty) {
          debugPrint(
              'Images saved successfully: ${responseData['image_urls']}');
        } else {
          debugPrint('No images saved in response');
        }

        // Convert string UUID to int for Person model
        final personData = Map<String, dynamic>.from(responseData);
        personData['uuid'] = int.parse(responseData['uuid'].toString());
        personData['parent_uuid'] =
            int.parse(responseData['parent_uuid'].toString());
        personData['tree_id'] = int.parse(responseData['tree_id'].toString());

        final person = Person.fromJson(personData);
        Get.back(result: person);
      } else {
        debugPrint('Error response: ${response.body}');
        throw Exception(
            'Failed to create person: ${response.statusCode}, ${response.body}');
      }
    } catch (e) {
      debugPrint('Error in savePerson: $e');
      debugPrint('Error type: ${e.runtimeType}');
      debugPrint('Error message: ${e.toString()}');
      rethrow;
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
