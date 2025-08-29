import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Node;
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_contacts/flutter_contacts.dart'; // For contacts integration
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart'; // For sharing
import 'package:url_launcher/url_launcher.dart'; // For launching URLs
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/edit_person_details/edit_person_details_binding.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/edit_person_details/edit_person_details_view.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/api_configs.dart';
import 'family_tree_utils.dart';
import 'family_tree_api_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/pro_image_editor.dart';

class FamilyTreeDialogs {
  static final FamilyTreeApiService _apiService = FamilyTreeApiService();
  static final ImagePicker _imagePicker = ImagePicker();
  static ThemeHelper _getThemeHelper() {
    return ThemeHelper();
  }

  // Show options dialog for adding family members
  static void showAddMemberOptions(Person person, Function onComplete,
      {int? rootNodeId}) {
    final themeHelper = _getThemeHelper();
    final primaryColor = themeHelper.primaryColor;

    // Check if this is the root node
    final bool isRootNode = rootNodeId != null && person.uuid == rootNodeId;

    // Debug logging of parent IDs
    final List<int> parentIds = person.getParentIds();
    debugPrint(
        'Person ${person.name} (ID: ${person.uuid}) has ${parentIds.length} parents: $parentIds');

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: themeHelper.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.family_restroom,
                      color: themeHelper.primaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Family Options for ${person.name}',
                      style: GoogleFonts.quicksand(
                        color: themeHelper.primaryColor,
                        fontSize: themeHelper.headlineSize,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Options using buildOptionTile which already uses themeHelper
              FamilyTreeUtils.buildOptionTile(
                icon: Icons.people_alt,
                title: 'Add Parent',
                onTap: () {
                  Get.back();

                  // Check if the person already has two parents
                  if (parentIds.length >= 2) {
                    // Show confirmation dialog for adding more than two parents
                    _showParentLimitConfirmationDialog(person, onComplete);
                  } else {
                    showAddNewMemberDialog(
                        person, 'parent', true, onComplete, rootNodeId);
                  }
                },
              ),
              FamilyTreeUtils.buildDivider(),
              FamilyTreeUtils.buildOptionTile(
                icon: Icons.child_care,
                title: 'Add Child',
                onTap: () {
                  Get.back();
                  showAddNewMemberDialog(
                      person, 'child', false, onComplete, rootNodeId);
                },
              ),
              FamilyTreeUtils.buildDivider(),
              FamilyTreeUtils.buildOptionTile(
                icon: Icons.favorite,
                title: 'Add Spouse',
                onTap: () {
                  Get.back();
                  showAddNewMemberDialog(
                      person, 'spouse', false, onComplete, rootNodeId);
                },
              ),

              // Sibling option with conditional logic for root node
              // if (!isRootNode) ...[
              //   FamilyTreeUtils.buildDivider(),
              //   FamilyTreeUtils.buildOptionTile(
              //     icon: Icons.group,
              //     title: 'Add Sibling',
              //     onTap: () {
              //       Get.back();
              //       showAddNewMemberDialog(
              //           person, 'sibling', false, onComplete, rootNodeId);
              //     },
              //   ),
              // ],

              FamilyTreeUtils.buildDivider(),
              FamilyTreeUtils.buildOptionTile(
                icon: Icons.visibility_rounded,
                title: 'View Details',
                onTap: () {
                  Get.back();
                  _showPersonDetailsCard(person, onComplete);
                },
              ),

              // Delete Option
              FamilyTreeUtils.buildDivider(),
              FamilyTreeUtils.buildOptionTile(
                icon: Icons.delete_outline_rounded,
                title: 'Delete Member',
                isDestructive: true,
                onTap: () {
                  Get.back();
                  showDeleteConfirmation(person, onComplete);
                },
              ),

              // Hint for root node
              if (isRootNode) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: Colors.amber[800], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          // 'This is the root node. Siblings can only be added through parents.',
                          'Siblings can only be added through parents.',
                          style: GoogleFonts.quicksand(
                            fontSize: 12,
                            color: Colors.amber[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // New method to show confirmation dialog when adding more than two parents
  static void _showParentLimitConfirmationDialog(
      Person person, Function onComplete) {
    final themeHelper = _getThemeHelper();
    final primaryColor = themeHelper.primaryColor;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Warning Icon
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.amber[800],
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Additional Parent',
                      style: GoogleFonts.quicksand(
                        color: themeHelper.primaryColor,
                        fontSize: themeHelper.headlineSize,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Message
              Text(
                '${person.name} already has two parents connected to them. Adding more parents may create complex family relationships.',
                style: GoogleFonts.quicksand(
                  color: Colors.grey[800],
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Do you want to continue?',
                style: GoogleFonts.quicksand(
                  color: Colors.grey[800],
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.quicksand(
                        color: Colors.grey[600],
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () {
                      Get.back();
                      showAddNewMemberDialog(
                          person, 'parent', true, onComplete, null);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeHelper.primaryColor,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Continue',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Generate deep link for sharing
  static String _generateDeepLink(int personId) {
    // Format: nyotauser://family_tree/${personId}
    return 'https://nyotauser.ai/nyotauser/family_tree/$personId';
  }

  // Share family tree with image and message
  static Future<void> shareFamilyTree(String imagePath, int rootNodeId) async {
    try {
      // Generate the deep link
      final deepLink = _generateDeepLink(rootNodeId);

      // Create fallback web link for app store
      const playStoreLink =
          'https://play.google.com/store/apps/details?id=com.kpro.nyota&authuser=1&hl=en-US&ah=RiFPMvlbQofylsTqF1k7NUPkQCM';

      // Create a message with both options
      final message =
          "Hey, Check out my family tree I made using the Nyota App.\n"
          "Tap this link to view my family tree: $deepLink\n\n"
          "Don't have the app? Download it here: $playStoreLink\n\n"
          "After installing, open this message again and tap the link.";

      // Share the image with message
      if (imagePath.isNotEmpty) {
        final file = File(imagePath);
        if (await file.exists()) {
          await Share.shareXFiles(
            [XFile(imagePath)],
            text: message,
          );
        } else {
          // Fallback to text-only share if image doesn't exist
          await Share.share(message);
        }
      } else {
        // Text-only share
        await Share.share(message);
      }
    } catch (e) {
      debugPrint('Error sharing family tree: $e');
      FamilyTreeUtils.showErrorSnackbar(
        'Error',
        'Failed to share family tree: ${e.toString()}',
      );
    }
  }

  // Show contact picker with search functionality
  static Future<ContactResult?> _showContactPickerWithSearch() async {
    try {
      // Request permission first
      if (!await Permission.contacts.request().isGranted) {
        FamilyTreeUtils.showErrorSnackbar('Permission Denied',
            'Contact access is needed to select phone numbers');
        return null;
      }

      // Fetch contacts
      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );

      if (contacts.isEmpty) {
        FamilyTreeUtils.showErrorSnackbar(
            'No Contacts', 'No contacts found on device');
        return null;
      }

      final themeHelper = _getThemeHelper();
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

      return result;
    } catch (e) {
      debugPrint('Error picking contact: $e');
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to pick contact: ${e.toString()}');
      return null;
    }
  }

  static Future<ContactResult?> _pickContact() async {
    final ContactResult? contactResult = await _showContactPickerWithSearch();
    return contactResult;
  }

  // Dialog for adding a new family member
  static void showAddNewMemberDialog(
    Person currentPerson,
    String relation,
    bool isSenior,
    Function onComplete,
    int? rootNodeId,
  ) {
    final themeHelper = _getThemeHelper();
    final primaryColor = themeHelper.primaryColor;

    final nameController = TextEditingController();
    final birthDayController = TextEditingController();
    final birthMonthController = TextEditingController();
    final birthYearController = TextEditingController();
    final phoneController = TextEditingController(); // Phone number controller
    String selectedGender = 'Male';
    File? selectedImage;

    // Rx value to track if we should share with the contact
    final RxBool shouldShare = false.obs;

    // Calculate a reasonable birth year based on relationship and current person's age
    int calculateBirthYear(Person person, String relation) {
      int personBirthYear;

      // Try to get the current person's birth year
      if (person.dateOfBirth != null && person.dateOfBirth!.isNotEmpty) {
        try {
          final birthDate = DateTime.parse(person.dateOfBirth!);
          personBirthYear = birthDate.year;
        } catch (e) {
          // Fallback to current year if date parsing fails
          personBirthYear =
              DateTime.now().year - 30; // Assume 30 years old if unknown
        }
      } else {
        // If no birth date, approximate based on current year
        personBirthYear =
            DateTime.now().year - 30; // Assume 30 years old if unknown
      }

      // Calculate based on relationship
      switch (relation) {
        case 'parent':
          return personBirthYear - 30; // Parents typically ~30 years older
        case 'child':
          return personBirthYear + 30; // Children typically ~30 years younger
        case 'spouse':
          return personBirthYear; // Spouses typically around the same age
        case 'sibling':
          return personBirthYear; // Siblings typically around the same age
        default:
          return DateTime.now().year - 30; // Default fallback
      }
    }

    // Pre-populate with sensible defaults based on selected person
    if (relation == 'child') {
      // For children, calculate based on parent's birth year
      birthYearController.text =
          calculateBirthYear(currentPerson, 'child').toString();
    } else if (relation == 'parent') {
      // For parents, calculate based on child's birth year
      birthYearController.text =
          calculateBirthYear(currentPerson, 'parent').toString();

      // If adding parent to a male, default to female and vice versa
      if (currentPerson.gender.toLowerCase() == 'male') {
        selectedGender = 'Female';
      } else {
        selectedGender = 'Male';
      }
    } else if (relation == 'spouse') {
      // For spouse, opposite gender and similar age
      selectedGender =
          currentPerson.gender.toLowerCase() == 'male' ? 'Female' : 'Male';
      birthYearController.text =
          calculateBirthYear(currentPerson, 'spouse').toString();
    } else if (relation == 'sibling') {
      // For siblings, similar age
      birthYearController.text =
          calculateBirthYear(currentPerson, 'sibling').toString();
    }

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: StatefulBuilder(
            builder: (context, setStateDialog) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Icon(
                          Icons.person_add,
                          color: primaryColor,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Add New ${relation.capitalize}',
                          style: GoogleFonts.quicksand(
                            color: primaryColor,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Profile Image
                    Center(
                      child: GestureDetector(
                        onTap: () async {
                          // Show image source dialog
                          Get.dialog(
                            Dialog(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Select Image Source',
                                      style: GoogleFonts.quicksand(
                                        color: primaryColor,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    ListTile(
                                      leading: Icon(
                                        Icons.camera_alt,
                                        color: primaryColor,
                                      ),
                                      title: Text(
                                        'Camera',
                                        style: GoogleFonts.quicksand(
                                          color: Colors.black87,
                                          fontSize: 16,
                                        ),
                                      ),
                                      onTap: () async {
                                        Get.back();
                                        final XFile? image =
                                            await _imagePicker.pickImage(
                                          source: ImageSource.camera,
                                          imageQuality: 80,
                                        );
                                        if (image != null) {
                                          await _processSelectedImage(
                                              image, setStateDialog,
                                              (File? file) {
                                            setStateDialog(() {
                                              selectedImage = file;
                                            });
                                          });
                                        }
                                      },
                                    ),
                                    ListTile(
                                      leading: Icon(
                                        Icons.photo_library,
                                        color: primaryColor,
                                      ),
                                      title: Text(
                                        'Gallery',
                                        style: GoogleFonts.quicksand(
                                          color: Colors.black87,
                                          fontSize: 16,
                                        ),
                                      ),
                                      onTap: () async {
                                        Get.back();
                                        final XFile? image =
                                            await _imagePicker.pickImage(
                                          source: ImageSource.gallery,
                                          imageQuality: 80,
                                        );
                                        if (image != null) {
                                          await _processSelectedImage(
                                              image, setStateDialog,
                                              (File? file) {
                                            setStateDialog(() {
                                              selectedImage = file;
                                            });
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        child: Stack(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFFFE5D3),
                              ),
                              child: ClipOval(
                                child: selectedImage != null
                                    ? Image.file(
                                        selectedImage!,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.asset(
                                        selectedGender == 'Male'
                                            ? 'assets/icons/male.png'
                                            : 'assets/icons/female.png',
                                        fit: BoxFit.contain,
                                      ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: themeHelper.primaryColor,
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.camera_alt,
                                  size: 16,
                                  color: themeHelper.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Gender Selection
                    Text(
                      'Gender',
                      style: GoogleFonts.quicksand(
                        color: Colors.grey[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Wrap the Radio in a Theme to ensure unselected radio is visible
                        Theme(
                          data: ThemeData(
                            unselectedWidgetColor:
                                primaryColor.withOpacity(0.6),
                          ),
                          child: Radio<String>(
                            value: 'Male',
                            groupValue: selectedGender,
                            onChanged: (value) {
                              setStateDialog(() => selectedGender = value!);
                            },
                            activeColor: primaryColor,
                          ),
                        ),
                        Text(
                          'Male',
                          style: GoogleFonts.quicksand(
                            color: primaryColor,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Theme(
                          data: ThemeData(
                            unselectedWidgetColor:
                                primaryColor.withOpacity(0.6),
                          ),
                          child: Radio<String>(
                            value: 'Female',
                            groupValue: selectedGender,
                            onChanged: (value) {
                              setStateDialog(() => selectedGender = value!);
                            },
                            activeColor: primaryColor,
                          ),
                        ),
                        Text(
                          'Female',
                          style: GoogleFonts.quicksand(
                            color: primaryColor,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Name Field
                    Text(
                      'Name',
                      style: GoogleFonts.quicksand(
                        color: Colors.grey[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        hintText: 'Enter full name',
                        hintStyle: GoogleFonts.quicksand(color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Birth Date
                    Text(
                      'Birth Date',
                      style: GoogleFonts.quicksand(
                        color: Colors.grey[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: birthDayController,
                            decoration: InputDecoration(
                              hintText: 'DD',
                              hintStyle:
                                  GoogleFonts.quicksand(color: Colors.grey),
                              filled: true,
                              fillColor: Colors.grey[50],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                            maxLength: 2,
                            buildCounter: (_,
                                    {required currentLength,
                                    required isFocused,
                                    maxLength}) =>
                                null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: birthMonthController,
                            decoration: InputDecoration(
                              hintText: 'MM',
                              hintStyle:
                                  GoogleFonts.quicksand(color: Colors.grey),
                              filled: true,
                              fillColor: Colors.grey[50],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                            maxLength: 2,
                            buildCounter: (_,
                                    {required currentLength,
                                    required isFocused,
                                    maxLength}) =>
                                null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: birthYearController,
                            decoration: InputDecoration(
                              hintText: 'YYYY',
                              hintStyle:
                                  GoogleFonts.quicksand(color: Colors.grey),
                              filled: true,
                              fillColor: Colors.grey[50],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            buildCounter: (_,
                                    {required currentLength,
                                    required isFocused,
                                    maxLength}) =>
                                null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Phone Number Field
                    Text(
                      'Phone Number',
                      style: GoogleFonts.quicksand(
                        color: Colors.grey[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: phoneController,
                            decoration: InputDecoration(
                              hintText: 'Enter phone number',
                              hintStyle:
                                  GoogleFonts.quicksand(color: Colors.grey),
                              filled: true,
                              fillColor: Colors.grey[50],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              prefixIcon: Icon(
                                Icons.phone,
                                color: themeHelper.primaryColor,
                              ),
                            ),
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Contact picker button
                        ElevatedButton(
                          onPressed: () async {
                            final contactResult = await _pickContact();
                            if (contactResult != null) {
                              phoneController.text = contactResult.phone;
                              // Also fill the name field if it's empty
                              if (nameController.text.isEmpty) {
                                nameController.text = contactResult.name;
                              }
                              // Automatically check the share checkbox when a contact is selected
                              shouldShare.value = true;
                              setStateDialog(() {});
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeHelper.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          child: Icon(
                            Icons.contacts,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Notification option
                    Obx(() => CheckboxListTile(
                          title: Text(
                            'Share family tree with this person',
                            style: GoogleFonts.quicksand(
                              color: Colors.grey[800],
                              fontSize: 14,
                            ),
                          ),
                          value: shouldShare.value,
                          onChanged: (value) {
                            shouldShare.value = value ?? false;
                            setStateDialog(() {});
                          },
                          activeColor: themeHelper.primaryColor,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          dense: true,
                        )),

                    const SizedBox(height: 24),

                    // Action Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Get.back(),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.quicksand(
                              color: Colors.grey[600],
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: () {
                            if (nameController.text.isEmpty) {
                              FamilyTreeUtils.showErrorSnackbar(
                                'Error',
                                'Please enter a name',
                              );
                              return;
                            }

                            // Close the form dialog immediately
                            Get.back();

                            // Format date
                            final formattedDate = FamilyTreeUtils.formatDate(
                              birthDayController.text,
                              birthMonthController.text,
                              birthYearController.text,
                            );

                            // Person data for API
                            final personData = {
                              'uuid':
                                  '${DateTime.now().millisecondsSinceEpoch}',
                              'name': nameController.text,
                              'gender': selectedGender,
                              'phone': phoneController.text
                                  .trim()
                                  .toString(), // Changed from phone_number to phone
                              'is_alive': 'true',
                            };

                            // Add birth date if available
                            if (formattedDate.isNotEmpty) {
                              personData['date_of_birth'] = formattedDate;
                            }

                            // Debug print the person data
                            debugPrint('Person data being sent: $personData');
                            debugPrint(
                                'Phone number type: ${phoneController.text.trim().runtimeType}');

                            // Store the share preference since we'll be using it later
                            final shouldShareValue = shouldShare.value;
                            final phoneNumber = phoneController.text.trim();

                            // Call API to create person without showing loading indicator
                            _apiService
                                .createPerson(personData, selectedImage)
                                .then((response) {
                              if (response != null &&
                                  response['uuid'] != null) {
                                final newPersonId = response['uuid'];
                                final newPersonName = personData['name'] ?? '';
                                final newPersonGender =
                                    personData['gender'] ?? '';
                                final relationshipType =
                                    FamilyTreeUtils.getRelationshipType(
                                        relation, selectedGender);

                                // Add relationship between persons
                                _apiService
                                    .addRelationship(
                                  currentPerson.uuid,
                                  newPersonId,
                                  newPersonName,
                                  newPersonGender,
                                  relationshipType,
                                )
                                    .then((_) {
                                  FamilyTreeUtils.showSuccessSnackbar(
                                    'Success',
                                    '$relation added successfully',
                                  );

                                  // Share with the person if option is selected and phone number is provided
                                  if (shouldShareValue &&
                                      phoneNumber.isNotEmpty) {
                                    // Use root node ID for sharing if available
                                    final idToShare =
                                        rootNodeId ?? currentPerson.uuid;
                                    // Create the text message using the root's information
                                    _shareInviteWithRoot(
                                      phoneNumber,
                                      idToShare,
                                    );
                                  }

                                  // Refresh the tree
                                  onComplete();
                                }).catchError((e) {
                                  FamilyTreeUtils.showErrorSnackbar(
                                    'Error',
                                    'Failed to add relationship: ${e.toString()}',
                                  );
                                });
                              } else {
                                FamilyTreeUtils.showErrorSnackbar(
                                  'Error',
                                  'Failed to create family member',
                                );
                              }
                            }).catchError((e) {
                              FamilyTreeUtils.showErrorSnackbar(
                                'Error',
                                'Failed to create person: ${e.toString()}',
                              );
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeHelper.primaryColor,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Add Member',
                            style: GoogleFonts.quicksand(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // Helper method to process and edit a selected image
  static Future<void> _processSelectedImage(XFile image, StateSetter setState,
      Function(File?) onImageProcessed) async {
    try {
      // Open image in ProImageEditor with the same configuration as add_person_logic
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
                bottomBarBackground: ThemeHelper().primaryColor,
                appBarBackground: ThemeHelper().gradientStartColor,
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

      // Call the callback with the processed image
      onImageProcessed(editedImage);
    } catch (e) {
      debugPrint("Error processing image: $e");
      FamilyTreeUtils.showErrorSnackbar('Error', 'Failed to process image');
    }
  }

  static Future<void> _notifyBusinessAccount(String message) async {
    try {
      const businessPhone = '+1234567890'; // Your business number
      final encodedMessage = Uri.encodeComponent(message);
      final whatsappUrl = 'https://wa.me/$businessPhone?text=$encodedMessage';

      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        await launchUrl(Uri.parse(whatsappUrl));
      } else {
        // Alternative: Send to your backend
        // await _apiService.sendToBackend({
        //   'phone': businessPhone,
        //   'message': message
        // });
      }
    } catch (e) {
      debugPrint('Business notification failed: $e');
    }
  }

  // Share invite with the added person - but use the root node information
  static Future<void> _shareInviteWithRoot(
      String phoneNumber, int rootNodeId) async {
    try {
      // Fetch the root node person to get their name
      final rootPerson = await _apiService.getPersonById(rootNodeId);
      final rootName = rootPerson?.name ?? "A family member";

      // Generate the deep link for the root node
      final deepLink = _generateDeepLink(rootNodeId);

      // Create fallback web links for app stores
      const playStoreLink =
          'https://play.google.com/store/apps/details?id=com.kpro.nyota&authuser=1&hl=en-US&ah=RiFPMvlbQofylsTqF1k7NUPkQCM';

      // Create a message including the root node's name
      final message =
          'Hi! $rootName has added you to their family tree in Nyota app. '
          'Tap this link to view the family tree: $deepLink\n\n'
          'Don\'t have the app? Download it here: $playStoreLink\n\n'
          'After installing, open this message again and tap the link.';

      // Share via system dialog
      await Share.share(message);
    } catch (e) {
      debugPrint('Error sharing invite: $e');
      throw Exception('Failed to share invite: ${e.toString()}');
    }
  }

  // Dialog for confirming member deletion
  static void showDeleteConfirmation(Person person, Function onComplete) {
    final themeHelper = _getThemeHelper();
    final primaryColor = themeHelper.primaryColor;

    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'Confirm Delete',
          style: GoogleFonts.quicksand(
            color: themeHelper.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to delete ${person.name}? This action cannot be undone.',
          style: GoogleFonts.quicksand(
            color: Colors.grey[800],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: GoogleFonts.quicksand(
                color: Colors.grey[600],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // Close confirmation dialog
              Get.back();

              // Call API to delete person
              _apiService.deletePerson(person.uuid).then((response) {
                if (response != null) {
                  FamilyTreeUtils.showSuccessSnackbar(
                    'Success',
                    'Family member deleted successfully',
                  );

                  // Refresh the tree
                  onComplete();
                } else {
                  FamilyTreeUtils.showErrorSnackbar(
                    'Error',
                    'Failed to delete family member',
                  );
                }
              }).catchError((e) {
                FamilyTreeUtils.showErrorSnackbar(
                  'Error',
                  'Failed to delete person: ${e.toString()}',
                );
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // New method to show person details card
  static void _showPersonDetailsCard(Person person, Function onComplete) {
    final themeHelper = _getThemeHelper();
    final primaryColor = themeHelper.primaryColor;

    // Calculate age from birthdate
    String calculateAge(String? birthdate) {
      if (birthdate == null || birthdate.isEmpty) return 'Not specified';
      try {
        final parts = birthdate.split('-');
        if (parts.length != 3) return 'Invalid date';

        final birth = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        final now = DateTime.now();
        final age = now.year - birth.year;
        if (now.month < birth.month ||
            (now.month == birth.month && now.day < birth.day)) {
          return '${age - 1} years';
        }
        return '$age years';
      } catch (e) {
        return 'Invalid date';
      }
    }

    // Helper function to display full-screen image
    void showFullScreenImage(String imageUrl) {
      Get.dialog(
        Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Center(
                child: Image.network(
                  imageUrl.startsWith('http')
                      ? imageUrl
                      : ApiConfig.imageBaseUrl + imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 50,
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: 16,
                right: 16,
                child: IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: () => Get.back(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Helper function to build an image thumbnail
    Widget buildImageThumbnail(String imageUrl) {
      return GestureDetector(
        onTap: () => showFullScreenImage(imageUrl),
        child: Container(
          width: 100,
          height: 100,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: primaryColor.withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              imageUrl.startsWith('http')
                  ? imageUrl
                  : ApiConfig.imageBaseUrl + imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Icon(
                    Icons.error_outline,
                    color: primaryColor,
                    size: 30,
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    // Combine profile and additional images for the gallery
    final List<String> allImages = [];

    // Add profile images except the main one which is displayed separately
    if (person.profilePicsUrls.isNotEmpty &&
        person.profilePicsUrls.length > 1) {
      allImages.addAll(person.profilePicsUrls.sublist(1));
    }

    // Add additional images from image_urls (photos)
    if (person.photos != null && person.photos.isNotEmpty) {
      allImages.addAll(person.photos);
    }

    // Add images from the 'images' field (API)
    if (person.images.isNotEmpty) {
      allImages.addAll(person.images);
    }

    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          width: MediaQuery.of(Get.context!).size.width * 0.9,
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with name and close button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        person.name,
                        style: GoogleFonts.quicksand(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Get.back(),
                      color: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Main Profile Image
                Center(
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryColor.withOpacity(0.1),
                      border: Border.all(color: primaryColor, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: person.profilePicsUrls.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(70),
                            child: Image.network(
                              person.profilePicsUrls[0].startsWith('http')
                                  ? person.profilePicsUrls[0]
                                  : ApiConfig.imageBaseUrl +
                                      person.profilePicsUrls[0],
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Text(
                                    person.gender.toLowerCase() == 'female'
                                        ? '👩'
                                        : '👨',
                                    style: const TextStyle(fontSize: 50),
                                  ),
                                );
                              },
                            ),
                          )
                        : Center(
                            child: Text(
                              person.gender.toLowerCase() == 'female'
                                  ? '👩'
                                  : '👨',
                              style: const TextStyle(fontSize: 50),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),

                // Details section with improved UI
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Gender
                      _buildDetailRow(
                        icon: Icons.person,
                        label: 'Gender',
                        value: person.gender,
                        iconColor: Colors.purple,
                      ),
                      const Divider(height: 24),

                      // Birth Date and Age
                      _buildDetailRow(
                        icon: Icons.calendar_today,
                        label: 'Birth Date',
                        value: person.dateOfBirth ?? 'Not specified',
                        iconColor: Colors.blue,
                      ),
                      const SizedBox(height: 8),
                      _buildDetailRow(
                        icon: Icons.cake,
                        label: 'Age',
                        value: calculateAge(person.dateOfBirth),
                        iconColor: Colors.orange,
                      ),
                      const Divider(height: 24),

                      // Phone Number with clickable action
                      if (person.phone != null && person.phone!.isNotEmpty)
                        _buildDetailRow(
                          icon: Icons.phone,
                          label: 'Phone Number',
                          value: person.phone!,
                          iconColor: Colors.green,
                          onTap: () {
                            final phoneUri = Uri.parse('tel:${person.phone}');
                            launchUrl(phoneUri);
                          },
                          isClickable: true,
                        ),

                      // Additional dates if available
                      if (person.dateOfMarriage != null) ...[
                        const Divider(height: 24),
                        _buildDetailRow(
                          icon: Icons.favorite,
                          label: 'Marriage Date',
                          value: person.dateOfMarriage!,
                          iconColor: Colors.red,
                        ),
                      ],

                      if (person.dateOfDeathAnniversary != null) ...[
                        const Divider(height: 24),
                        _buildDetailRow(
                          icon: Icons.celebration,
                          label: 'Death Anniversary',
                          value: person.dateOfDeathAnniversary!,
                          iconColor: Colors.grey,
                        ),
                      ],
                    ],
                  ),
                ),

                // Photo Gallery with improved UI
                if (allImages.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Photos',
                    style: GoogleFonts.quicksand(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: allImages.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final imageUrl = allImages[index];
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: GestureDetector(
                              onTap: () {
                                // Show full screen image on tap
                                showDialog(
                                  context: context,
                                  builder: (_) => Dialog(
                                    backgroundColor: Colors.transparent,
                                    child: GestureDetector(
                                      onTap: () => Navigator.of(context).pop(),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: Image.network(
                                          imageUrl,
                                          fit: BoxFit.contain,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Container(
                                            color: Colors.grey[300],
                                            child: const Icon(
                                                Icons.broken_image,
                                                size: 48,
                                                color: Colors.red),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                              child: Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                width: 100,
                                height: 100,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.broken_image,
                                      size: 32, color: Colors.red),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                // Notes section with improved UI
                if (person.note != null && person.note!.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Icon(
                        Icons.note,
                        color: primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Notes',
                        style: GoogleFonts.quicksand(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: primaryColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      person.note!,
                      style: GoogleFonts.quicksand(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Edit button with improved UI
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back(); // Close details dialog
                      Get.to(
                        () => EditPersonDetailsView(
                          person: person,
                          onUpdateComplete: onComplete,
                        ),
                        binding: EditPersonDetailsBinding(
                          person: person,
                          onUpdateComplete: onComplete,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      'Edit Details',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper method to build detail rows with improved UI
  static Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? iconColor,
    VoidCallback? onTap,
    bool isClickable = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (iconColor ?? Colors.grey[600])!.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: iconColor ?? Colors.grey[600],
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.quicksand(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: GoogleFonts.quicksand(
                      color: isClickable ? Colors.blue : Colors.black87,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      decoration: isClickable ? TextDecoration.underline : null,
                    ),
                  ),
                ],
              ),
            ),
            if (isClickable)
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey[400],
              ),
          ],
        ),
      ),
    );
  }
}

// Structure for contact results
class ContactResult {
  final String name;
  final String phone;

  ContactResult({required this.name, required this.phone});
}
