import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/errors/failures.dart';
import 'package:nyota_user/core/services/user_data_service.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/presentation/edit_profile/profileService.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:image/image.dart' as img;
import 'package:share_plus/share_plus.dart';
import '../../core/image_constant.dart';

class EditProfileController extends GetxController {
  // Form key for validation
  final formKey = GlobalKey<FormState>();

  // Theme helper instance
  final ThemeHelper themeHelper = ThemeHelper();

  // User data service instance
  final _userDataService = UserDataService.to;

  // Text controllers for all fields
  final firstNameController = TextEditingController().obs;
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController().obs;
  final emailController = TextEditingController();
  final birthdayController = TextEditingController();
  final anniversaryController = TextEditingController();
  final addressController = TextEditingController().obs;
  final cityController = TextEditingController().obs;
  final stateController = TextEditingController().obs;
  final zipCodeController = TextEditingController().obs;
  final currentLocation = ''.obs;

  // Observable states
  final isInitialLoading = true.obs; // Used for initial API loading
  final isLoading = false.obs;
  final isSavingToServer = false.obs;
  final profileImage = Rxn<File>();
  final hasChanges = false.obs;
  final isAPICallInProgress = false.obs;
  final apiErrorMessage = ''.obs;
  final isEditing = false.obs; // Controls editable state of fields
  final profileImageUrl = Rxn<String>(); // For remote image URL
  final isPhoneNumberEditable =
      false.obs; // Controls if phone number is editable
  final isEmailEditable = false.obs; // Controls if email is editable
  final isGoogleLogin = false.obs; // Whether this is a Google login

  // Image editing related states
  final isSaving = false.obs;
  final isSharing = false.obs;
  final Rx<File?> imageFile = Rx<File?>(null);
  final Rx<File?> editedImageFile = Rx<File?>(null);
  final isEdited = false.obs;

  // Location tracking
  final isLocationLoading = false.obs;

  // File path for downloaded/saved image
  final savedImagePath = ''.obs;

  // Image picker
  final ImagePicker _imagePicker = ImagePicker();

  // Callback function to notify profile settings when data changes
  VoidCallback? onProfileUpdatedCallback;

  @override
  void onInit() {
    super.onInit();
    // Fetch profile data from API
    fetchProfileData();

    // Add listeners to all text controllers to detect changes
    _setupTextFieldListeners();
    phoneController.value.text =
        PrefUtils.getString(AppConstants.phone, ''); // Load phone number
    emailController.text =
        PrefUtils.getString(AppConstants.email, ''); // Load email address
    print(
        "Phone: ${phoneController.value.text}, Email: ${emailController.text}");
    firstNameController.value.text = PrefUtils.getString("nname");

    // Check if this is a Google login
    final loginType = PrefUtils.getString("login_type", "");
    isGoogleLogin.value = loginType == "google";

    // If Google login, email should not be editable
    isEmailEditable.value = !isGoogleLogin.value;

    // Initialize location services
    _initializeLocation();

    // Sync profileImage with the UserDataService image
    profileImage.value = _userDataService.profileImage.value;
  }

  // Fetch profile data from API
  Future<void> fetchProfileData() async {
    try {
      isInitialLoading.value = true;
      apiErrorMessage.value = '';

      // Use UserDataService to fetch profile data
      final success = await ProfileApiService.fetchProfile();

      if (success!=null || success.isNotEmpty) {
        profileImageUrl.value=success['profile_pic'];
        // If successful, load data from UserDataService and preferences
        // Load name from UserDataService
        firstNameController.value.text =
            _userDataService.userName.value.split(' ').first;
        if (_userDataService.userName.value.split(' ').length > 1) {
          lastNameController.text =
              _userDataService.userName.value.split(' ').sublist(1).join(' ');
        } else {
          lastNameController.text = '';
        }

        // Load phone from UserDataService
        phoneController.value.text = _userDataService.userPhone.value;

        // Load email from preferences
        emailController.text = PrefUtils.getString(AppConstants.email, '');

        // Load address fields from preferences
        addressController.value.text = PrefUtils.getString('user_address', '');
        cityController.value.text = PrefUtils.getString('user_city', '');
        stateController.value.text = PrefUtils.getString('user_state', '');
        zipCodeController.value.text = PrefUtils.getString('user_zipcode', '');

        // Load dates from preferences
        birthdayController.text = PrefUtils.getString('user_birthday', '');
        anniversaryController.text =
            PrefUtils.getString('user_anniversary', '');

        // Profile image is already synchronized with UserDataService
        profileImage.value = _userDataService.profileImage.value;

        // Determine field editability based on login type
        final loginType = PrefUtils.getString("login_type", "");
        isGoogleLogin.value = loginType == "google";

        // If Google login, email should not be editable but phone can be
        isEmailEditable.value = !isGoogleLogin.value;
        isPhoneNumberEditable.value =
            isGoogleLogin.value || phoneController.value.text.isEmpty;

        // Reset changes flag after loading data
        hasChanges.value = false;
      } else {
        // If failed, show a generic error
        apiErrorMessage.value = 'Failed to load profile data';
        _showErrorSnackbar('Failed to load profile data');

        // Fall back to local data
        loadUserData();
      }
    } catch (e) {
      apiErrorMessage.value = 'An error occurred: ${e.toString()}';
      _showErrorSnackbar('Failed to load profile: ${e.toString()}');

      // Fall back to local data
      loadUserData();
    } finally {
      isInitialLoading.value = false;
    }
  }

  // Setup listeners for all text fields to detect changes
  void _setupTextFieldListeners() {
    firstNameController.value.addListener(() => checkChanges());
    lastNameController.addListener(() => checkChanges());
    phoneController.value.addListener(() => checkChanges());
    emailController.addListener(() => checkChanges());
    birthdayController.addListener(() => checkChanges());
    anniversaryController.addListener(() => checkChanges());
    addressController.value.addListener(() => checkChanges());
    cityController.value.addListener(() => checkChanges());
    stateController.value.addListener(() => checkChanges());
    zipCodeController.value.addListener(() => checkChanges());
  }

  // Load user data from preferences (fallback)
  void loadUserData() {
    try {
      // Load fields from local storage
      firstNameController.value.text =
          PrefUtils.getString('user_first_name', '');
      lastNameController.text = PrefUtils.getString('user_last_name', '');
      phoneController.value.text = PrefUtils.getString(AppConstants.phone, '');
      emailController.text = PrefUtils.getString(AppConstants.email, '');
      birthdayController.text = PrefUtils.getString('user_birthday', '');
      anniversaryController.text = PrefUtils.getString('user_anniversary', '');
      addressController.value.text = PrefUtils.getString('user_address', '');
      cityController.value.text = PrefUtils.getString('user_city', '');
      stateController.value.text = PrefUtils.getString('user_state', '');
      zipCodeController.value.text = PrefUtils.getString('user_zipcode', '');

      // Determine if fields should be editable
      final loginType = PrefUtils.getString("login_type", "");
      isGoogleLogin.value = loginType == "google";

      // If Google login, email should not be editable but phone can be
      isEmailEditable.value = !isGoogleLogin.value;
      isPhoneNumberEditable.value =
          isGoogleLogin.value || phoneController.value.text.isEmpty;

      // Get profile image from UserDataService
      profileImage.value = _userDataService.profileImage.value;

      // Reset changes flag
      hasChanges.value = false;
    } catch (e) {
      print('Error loading local user data: $e');
    }
  }

  // Toggle editing mode
  void toggleEditingMode() {
    isEditing.value = !isEditing.value;
    if (!isEditing.value && hasChanges.value) {
      // Reset to original values if canceling edit
      Get.dialog(
        AlertDialog(
          title: const Text('Discard Changes'),
          content: const Text(
              'You have unsaved changes. Do you want to discard them?'),
          actions: [
            TextButton(
              child: const Text('Discard'),
              onPressed: () {
                fetchProfileData(); // Reset to original values
                Get.back();
              },
            ),
            TextButton(
              child: const Text('Continue Editing'),
              onPressed: () {
                isEditing.value = true; // Continue editing
                Get.back();
              },
            ),
          ],
        ),
      );
    }
  }

  // Initialize location services
  Future<void> _initializeLocation() async {
    try {
      isLocationLoading.value = true;

      // First, check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Get.dialog(
          AlertDialog(
            title: const Text('Location Services Disabled'),
            content: const Text('Please enable location services to continue.'),
            actions: [
              TextButton(
                child: const Text('Open Settings'),
                onPressed: () async {
                  await Geolocator.openLocationSettings();
                  Get.back();
                },
              ),
              TextButton(
                child: const Text('Cancel'),
                onPressed: () => Get.back(),
              ),
            ],
          ),
        );
        isLocationLoading.value = false;
        return;
      }

      // Then, check permission status
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.snackbar(
            'Permission Denied',
            'Location permissions are required for this feature.',
            snackPosition: SnackPosition.BOTTOM,
          );
          isLocationLoading.value = false;
          return;
        }
      }

      // Handle permanently denied permissions
      if (permission == LocationPermission.deniedForever) {
        await Get.dialog(
          AlertDialog(
            title: const Text('Location Permission Required'),
            content: const Text(
              'Location permissions are permanently denied. Please enable them in your device settings.',
            ),
            actions: [
              TextButton(
                child: const Text('Open Settings'),
                onPressed: () async {
                  await Geolocator.openAppSettings();
                  Get.back();
                },
              ),
              TextButton(
                child: const Text('Cancel'),
                onPressed: () => Get.back(),
              ),
            ],
          ),
        );
        isLocationLoading.value = false;
        return;
      }
    } catch (e) {
      print('Error initializing location: $e');
    } finally {
      isLocationLoading.value = false;
    }
  }

  // Fetch user's current location
  Future<void> fetchLocation() async {
    // Only allow location fetching in edit mode
    if (!isEditing.value) {
      _showInfoSnackbar('Please enable editing mode first');
      return;
    }

    try {
      isLocationLoading.value = true;

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      // Get placemarks (address) from the coordinates
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        // Create a full address string from available address components
        final components = [
          place.street,
          place.subThoroughfare,
          place.thoroughfare,
          place.subLocality,
          place.locality,
          place.administrativeArea,
          place.country,
        ].where((element) => element != null && element.isNotEmpty);

        final fullAddress = components.join(', ');

        currentLocation.value = fullAddress;
        addressController.value.text = fullAddress;

        // Fill in other location fields
        if (place.locality != null && place.locality!.isNotEmpty) {
          cityController.value.text = place.locality!;
        }

        if (place.administrativeArea != null &&
            place.administrativeArea!.isNotEmpty) {
          stateController.value.text = place.administrativeArea!;
        }

        if (place.postalCode != null && place.postalCode!.isNotEmpty) {
          zipCodeController.value.text = place.postalCode!;
        }

        // Mark that we have changes
        checkChanges();
      } else {
        currentLocation.value = 'Location name not available';
      }
    } catch (e) {
      print('Error fetching location: $e');
      currentLocation.value = 'Unable to fetch location';
      _showErrorSnackbar('Failed to fetch your location');
    } finally {
      isLocationLoading.value = false;
    }
  }

  // Set callback for profile update notification
  void setProfileUpdatedCallback(VoidCallback callback) {
    onProfileUpdatedCallback = callback;
  }

  // Check if any changes were made
  void checkChanges() {
    // Only track changes when in editing mode
    if (!isEditing.value) return;

    // Set hasChanges flag to true when any field is modified
    hasChanges.value = true;
  }

  // Show image source dialog with updated UI
  void showImageSourceDialog() {
    // Only allow image picking in edit mode
    if (!isEditing.value) {
      _showInfoSnackbar('Please enable editing mode first');
      return;
    }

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
                  fontSize: themeHelper.sectionTitleSize,
                  fontWeight: FontWeight.bold,
                  color: themeHelper.primaryColor,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading:
                    Icon(Icons.camera_alt, color: themeHelper.primaryColor),
                title: Text(
                  'Camera',
                  style: TextStyle(
                    fontSize: themeHelper.bodyTextSize,
                    color: Colors.black87,
                  ),
                ),
                onTap: () {
                  Get.back();
                  _pickAndSetImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading:
                    Icon(Icons.photo_library, color: themeHelper.primaryColor),
                title: Text(
                  'Gallery',
                  style: TextStyle(
                    fontSize: themeHelper.bodyTextSize,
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

  // Pick and edit image
  Future<void> _pickAndSetImage(ImageSource source) async {
    try {
      isLoading.value = true;

      final XFile? image = await _imagePicker.pickImage(
          source: source,
          imageQuality: 100,
          preferredCameraDevice: CameraDevice.front);

      if (image != null) {
        print("Original Image Picked: ${image.path}");

        final editedImage = await Get.to<File?>(
          () => ProImageEditor.file(
            File(image.path),
            configs: ProImageEditorConfigs(
              layerInteraction: LayerInteractionConfigs(
                initialSelected: true,
                hideToolbarOnInteraction: true,
                widgets: LayerInteractionWidgets(),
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
                        // Download Icon
                        Obx(() => IconButton(
                              icon: isSaving.value
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ))
                                  : Icon(Icons.download,
                                      color: themeHelper.primaryColor),
                              onPressed: isLoading.value || isSaving.value
                                  ? null
                                  : downloadImage,
                            )),
                        // Share Icon
                        Obx(() => IconButton(
                              icon: isSharing.value
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ))
                                  : Icon(Icons.share,
                                      color: themeHelper.primaryColor),
                              onPressed: isLoading.value || isSharing.value
                                  ? null
                                  : shareImage,
                            )),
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
                  icons:
                      TextEditorIcons(bottomNavBar: Icons.text_fields_sharp)),
              tuneEditor: TuneEditorConfigs(
                  icons: TuneEditorIcons(bottomNavBar: Icons.light_mode)),
              designMode: ImageEditorDesignMode.material,
              theme: themeHelper.themeData(),
              stickerEditor: StickerEditorConfigs(
                icons: StickerEditorIcons(bottomNavBar: Icons.sticky_note_2),
                enabled: true,
                buildStickers: (setLayer, scrollController) {
                  final Map<String, List<String>> stickerCategories = {
                    'Stickers': [ImageConstant.applogo],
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
                            const Tab(icon: Icon(Icons.add)),
                          ],
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              ...stickerCategories.values.map((stickers) {
                                return GridView.builder(
                                  controller: scrollController,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                  ),
                                  itemCount: stickers.length,
                                  itemBuilder: (context, index) {
                                    return GestureDetector(
                                      onTap: () {
                                        setLayer(
                                          Image.asset(
                                            stickers[index],
                                            width: 100,
                                            height: 100,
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
                              }),
                              Center(
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.add),
                                  label: const Text("Add Sticker"),
                                  onPressed: () async {
                                    File? stickerImage =
                                        await _showImagePickerSheet();
                                    if (stickerImage != null) {
                                      setLayer(Image.file(stickerImage,
                                          width: 100, height: 100));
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
                print("Image editing completed.");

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
          print("Edited Image Received: ${editedImage.path}");
          profileImage.value = editedImage;

          // Update the UserDataService with the new image
          await _userDataService.updateProfileImage(editedImage);

          isEdited.value = true;
          editedImageFile.value = editedImage;
          hasChanges.value = true;
          update();
        }
      }
    } catch (e) {
      print("Error in pickAndSetImage: $e");
      _showErrorSnackbar('Failed to pick and edit image');
    } finally {
      isLoading.value = false;
    }
  }

// Process the edited image to fix orientation issues
  Future<Uint8List> _processEditedImage(Uint8List bytes) async {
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
      print('Error processing image: $e');
      // Return original bytes if there's an error
      return bytes;
    }
  }

  // Show image picker sheet for sticker selection
  Future<File?> _showImagePickerSheet() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await showModalBottomSheet<XFile?>(
      context: Get.context!,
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
                      ImageSource.camera, picker),
                  _pickerButton(context, "Gallery", Icons.photo_library,
                      ImageSource.gallery, picker),
                ],
              ),
            ],
          ),
        );
      },
    );
    return pickedFile != null ? File(pickedFile.path) : null;
  }

  // UI component for image picker button
  Widget _pickerButton(BuildContext context, String label, IconData icon,
      ImageSource source, ImagePicker picker) {
    return GestureDetector(
      onTap: () async {
        final pickedFile = await picker.pickImage(source: source);
        Navigator.pop(context, pickedFile);
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: themeHelper.primaryColor,
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  // Download the current image to device storage
  Future<void> downloadImage() async {
    try {
      isSaving.value = true;

      final File? fileToDownload =
          isEdited.value && editedImageFile.value != null
              ? editedImageFile.value
              : imageFile.value;

      if (fileToDownload == null) {
        _showErrorSnackbar('No image available to download');
        return;
      }

      // Create a safer path for the image
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final imagePath = '${directory.path}/nyota_$timestamp.png';

      // Log file details to help debug
      print('Source file exists: ${fileToDownload.existsSync()}');
      print('Source file size: ${await fileToDownload.length()} bytes');

      // Create a direct copy of the file without any processing
      try {
        // Simple file copy operation
        final bytes = await fileToDownload.readAsBytes();
        final newFile = File(imagePath);
        await newFile.writeAsBytes(bytes);

        print('File successfully copied to: $imagePath');
        print('Destination file exists: ${newFile.existsSync()}');
        print('Destination file size: ${await newFile.length()} bytes');

        // Save to gallery
        final result = await ImageGallerySaverPlus.saveFile(imagePath);
        print('Save result: $result');

        if (result != null && result['isSuccess'] == true) {
          savedImagePath.value = imagePath;
          _showSuccessSnackbar('Image saved to gallery successfully');
        } else {
          _showErrorSnackbar('Failed to save image to gallery');
        }
      } catch (e) {
        print('Error during file copy or gallery save: $e');
        rethrow; // Re-throw to be caught by outer catch
      }
    } catch (e) {
      print('Error downloading image: $e');
      _showErrorSnackbar('Failed to download image: ${e.toString()}');
    } finally {
      isSaving.value = false;
    }
  }

  // Share the current image to social media or other apps
  Future<void> shareImage() async {
    try {
      isSharing.value = true;

      // Get the file to share
      File? fileToShare = isEdited.value && editedImageFile.value != null
          ? editedImageFile.value
          : imageFile.value;

      if (fileToShare == null) {
        _showErrorSnackbar('No image available to share');
        return;
      }

      // If we haven't already saved the image, save it first
      if (savedImagePath.value.isEmpty) {
        final directory = await getTemporaryDirectory();
        final sharePath =
            '${directory.path}/share_nyota_${DateTime.now().millisecondsSinceEpoch}.png';

        // Copy the file to the share path
        await fileToShare.copy(sharePath);

        // Update the file path
        savedImagePath.value = sharePath;
        fileToShare = File(sharePath);
      }

      // Use share_plus to share the image
      final result = await Share.shareXFiles([XFile(fileToShare.path)]);

      // Track share result for analytics (optional)
      print('Share result: ${result.status}');

      if (result.status == ShareResultStatus.success) {
        // _showSuccessSnackbar('Image shared successfully');
      } else if (result.status == ShareResultStatus.dismissed) {
        print('User dismissed the share dialog');
      }
    } catch (e) {
      print('Error sharing image: $e');
      _showErrorSnackbar('Failed to share image: ${e.toString()}');
    } finally {
      isSharing.value = false;
    }
  }

  // Validate form fields before submission
  bool validateFields() {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    // Ensure we have first and last name
    if (firstNameController.value.text.trim().isEmpty) {
      _showErrorSnackbar('First name is required');
      return false;
    }

    // For optional fields like birthday and anniversary, validate format if provided
    if (birthdayController.text.isNotEmpty) {
      try {
        DateFormat('yyyy-MM-dd').parse(birthdayController.text);
      } catch (e) {
        _showErrorSnackbar('Birthday should be in yyyy-MM-dd format');
        return false;
      }
    }

    if (anniversaryController.text.isNotEmpty) {
      try {
        DateFormat('yyyy-MM-dd').parse(anniversaryController.text);
      } catch (e) {
        _showErrorSnackbar('Anniversary should be in yyyy-MM-dd format');
        return false;
      }
    }

    return true;
  }

  // Update profile
  Future<void> updateProfile() async {
    // Check if we're in editing mode and have changes
    if (!isEditing.value) {
      _showInfoSnackbar('Please enable editing mode first');
      return;
    }

    if (!hasChanges.value) {
      _showInfoSnackbar('No changes to save');
      return;
    }

    if (!validateFields()) {
      return; // Validation failed
    }

    try {
      isSavingToServer.value = true;
      isAPICallInProgress.value = true;
      apiErrorMessage.value = '';

      // Format dates for API (ensure they are in YYYY-MM-DD format)
      String formattedBirthDate = birthdayController.text;
      String formattedAnniversaryDate = anniversaryController.text;

      // Call the API service
      final response = await ProfileApiService.updateProfile(
        firstName: firstNameController.value.text.trim(),
        lastName: lastNameController.text.trim(),
        address: addressController.value.text.trim(),
        city: cityController.value.text.trim(),
        state: stateController.value.text.trim(),
        zipCode: zipCodeController.value.text.trim(),
        birthDate: formattedBirthDate,
        anniversaryDate: formattedAnniversaryDate,
        profilePic: profileImage.value,
      );

      // Check if response contains user data
      if (response.containsKey('user') || response.containsKey('data')) {
        final userData = response['user'] ?? response['data'];

        // Save all user profile data to preferences for offline access
        await saveUserData();

        // Reset changes flag
        hasChanges.value = false;

        // Exit editing mode
        isEditing.value = false;

        // Show success message
        _showSuccessSnackbar('Profile updated successfully');

        // Call the callback if set
        onProfileUpdatedCallback?.call();
      } else {
        // Generic success message if response format is unexpected
        _showSuccessSnackbar('Profile updated successfully');
        await saveUserData();
        hasChanges.value = false;
        isEditing.value = false;
        onProfileUpdatedCallback?.call();
      }
    } on ApiFailure catch (e) {
      apiErrorMessage.value = e.message;
      _showErrorSnackbar(e.message);
    } on NetworkFailure catch (e) {
      apiErrorMessage.value = e.message;
      _showErrorSnackbar(e.message);
    } on ServerFailure catch (e) {
      apiErrorMessage.value = e.message;
      _showErrorSnackbar(e.message);
    } catch (e) {
      apiErrorMessage.value = 'An unexpected error occurred';
      _showErrorSnackbar('Failed to update profile: ${e.toString()}');
    } finally {
      isSavingToServer.value = false;
      isAPICallInProgress.value = false;
    }
  }

  // Save user data to local storage
  Future<void> saveUserData() async {
    try {
      // Save all user profile data to preferences
      await PrefUtils.setString(
          'user_first_name', firstNameController.value.text);
      await PrefUtils.setString('user_last_name', lastNameController.text);

      // Save phone number to SharedPreferences
      await PrefUtils.setString(AppConstants.phone, phoneController.value.text);

      // Save email
      await PrefUtils.setString(AppConstants.email, emailController.text);

      // Save other profile details
      await PrefUtils.setString('user_birthday', birthdayController.text);
      await PrefUtils.setString('user_anniversary', anniversaryController.text);
      await PrefUtils.setString('user_address', addressController.value.text);
      await PrefUtils.setString('user_city', cityController.value.text);
      await PrefUtils.setString('user_state', stateController.value.text);
      await PrefUtils.setString('user_zipcode', zipCodeController.value.text);

      // Create a full name from first and last name
      String fullName =
          '${firstNameController.value.text} ${lastNameController.text}'.trim();

      // Save full name to SharedPreferences using the correct key
      await PrefUtils.setString("nname", fullName);

      // Log saved data for debugging
      print('✅ User data saved to local storage');
      print('📝 Saved name: $fullName');
      print('📞 Saved phone: ${phoneController.value.text}');

      // Refresh UserDataService to load the new values
      await _userDataService.refreshUserData();

      // Save image path if available
      if (profileImage.value != null && await profileImage.value!.exists()) {
        await _userDataService.updateProfileImage(profileImage.value);
      }
    } catch (e) {
      print('❌ Error saving user data: $e');
      throw Exception('Failed to save user data locally: $e');
    }
  }

  // Helper methods for showing snackbars
  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red[100],
      colorText: Colors.red[800],
      duration: const Duration(seconds: 3),
    );
  }

  void _showSuccessSnackbar(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green[100],
      colorText: Colors.green[800],
      duration: const Duration(seconds: 2),
    );
  }

  void _showInfoSnackbar(String message) {
    Get.snackbar(
      'Info',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue[100],
      colorText: Colors.blue[800],
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void onClose() {
    // Dispose all controllers
    firstNameController.value.dispose();
    lastNameController.dispose();
    phoneController.value.dispose();
    emailController.dispose();
    birthdayController.dispose();
    anniversaryController.dispose();
    addressController.value.dispose();
    cityController.value.dispose();
    stateController.value.dispose();
    zipCodeController.value.dispose();
    super.onClose();
  }
}
