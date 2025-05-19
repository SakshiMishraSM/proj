import 'dart:io';
import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_api_service.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_utils.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/web_view/familytreescreen.dart';
import 'package:nyota_user/presentation/create_family_tree/add_person/add_person_view.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_dialogs.dart';
import 'package:nyota_user/presentation/create_family_tree/create_tree_screen/create_tree_screen_logic.dart';
import 'package:nyota_user/presentation/create_family_tree/create_tree_screen/create_tree_screen_view.dart';
import 'package:nyota_user/core/utils/pref_utils.dart';
import 'package:nyota_user/core/app_constant.dart';
import 'package:nyota_user/core/errors/failures.dart';
import 'package:http/http.dart' as http;
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/api_configs.dart';

enum TreeType {
  family,
  company,
  friends,
}

class FamilyTreeLauncher extends StatefulWidget {
  const FamilyTreeLauncher({Key? key}) : super(key: key);

  @override
  State<FamilyTreeLauncher> createState() => _FamilyTreeLauncherState();
}

class _FamilyTreeLauncherState extends State<FamilyTreeLauncher>
    with SingleTickerProviderStateMixin {
  final FamilyTreeApiService _apiService = FamilyTreeApiService();
  bool isLoading = true;
  List<Person> allPersons = [];
  List<Person> rootPersonsToDisplay = []; // For persons with prefixes
  Person? selectedRoot;
  String? errorMessage;
  final ThemeHelper themeHelper = ThemeHelper();
  TreeType selectedTreeType = TreeType.family; // Default to family tree

  // Add tab controller and tree type
  late TabController _tabController;
  final RxString _selectedTreeType = 'Family'.obs;

  // Define tree types
  final List<String> _treeTypes = ['Family', 'Company', 'Friends'];

  final List<String> prefixes = [
    'Mr.',
    'Mrs.',
    'Ms.',
    'Dr.',
    'Prof.',
    'Er.',
    'Adv.',
    'CA.',
    'Col.',
    'Capt.',
    'Late'
  ];

  @override
  void initState() {
    super.initState();
    // Initialize tab controller with 3 tabs
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabChange);

    // Ensure CreateTreeLogic is available
    if (!Get.isRegistered<CreateTreeLogic>()) {
      Get.lazyPut(() => CreateTreeLogic());
    }
    _fetchData();
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _selectedTreeType.value = _treeTypes[_tabController.index];
      });
    }
  }

  /// Function to get properly formatted image URL
  String _getFormattedImageUrl(String url) {
    if (url.isEmpty) return '';

    // Check if it's an S3 URL and convert to regional endpoint format
    if (url.contains('nyota-templates.s3.amazonaws.com')) {
      // Transform: https://nyota-templates.s3.amazonaws.com/path
      // To: https://s3.amazonaws.com/nyota-templates/path

      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;

      // Create new path with bucket name as first segment
      final newPath = ['nyota-templates', ...pathSegments];

      // Construct new URL with regional endpoint
      return Uri(
        scheme: 'https',
        host: 's3.amazonaws.com',
        pathSegments: newPath,
      ).toString();
    }

    // Handle internal server URLs
    if (url.startsWith('/')) {
      return 'https://ec2-13-203-180-35.ap-south-1.compute.amazonaws.com:7000$url';
    }

    // Return original URL for other cases
    return url;
  }

  Future<void> _fetchData() async {
    try {
      // Get authentication token
      final token = await PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw const AuthFailure(
          message: 'Authentication token not found, please login again',
        );
      }

      // Get user ID
      final userId = await PrefUtils.getString(AppConstants.id, '');
      if (userId.isEmpty) {
        throw const AuthFailure(
          message: 'User ID not found, please login again',
        );
      }

      // Determine tree_id based on selected tree type
      final treeId = switch (selectedTreeType) {
        TreeType.family => 1,
        TreeType.company => 2,
        TreeType.friends => 3,
      };

      // Fetch persons using the new API endpoint
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.baseUrl}/api/family_tree/parent/?parent_uuid=$userId&tree_id=$treeId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = json.decode(response.body);
        debugPrint('Fetched ${responseData.length} persons');

        // Filter persons based on prefix
        final filteredPersons = responseData.where((person) {
          final name = person['name'] as String;
          return prefixes.any((prefix) => name.startsWith(prefix));
        }).map((person) {
          // Convert string UUIDs to int, handling null values
          final personData = Map<String, dynamic>.from(person);

          // Safely convert uuid
          if (personData['uuid'] != null) {
            personData['uuid'] =
                int.tryParse(personData['uuid'].toString()) ?? 0;
          }

          // Safely convert parent_uuid
          if (personData['parent_uuid'] != null) {
            personData['parent_uuid'] =
                int.tryParse(personData['parent_uuid'].toString()) ?? 0;
          }

          // Safely convert tree_id
          if (personData['tree_id'] != null) {
            personData['tree_id'] =
                int.tryParse(personData['tree_id'].toString()) ?? 1;
          }

          // Convert relationships UUIDs to int, handling null values
          if (personData.containsKey('relationships')) {
            final relationships =
                (personData['relationships'] as List).map((rel) {
              final relData = Map<String, dynamic>.from(rel);
              if (relData['related_person_uuid'] != null) {
                relData['related_person_uuid'] =
                    int.tryParse(relData['related_person_uuid'].toString()) ??
                        0;
              }
              return relData;
            }).toList();
            personData['relationships'] = relationships;
          }

          return Person.fromJson(personData);
        }).toList();

        debugPrint(
            'Filtered to ${filteredPersons.length} persons with valid prefixes');

        if (filteredPersons.isEmpty) {
          debugPrint('No persons found with valid prefixes');
          setState(() {
            allPersons = [];
            rootPersonsToDisplay = [];
            selectedRoot = null;
            isLoading = false;
          });
          return;
        }

        // Update state with filtered persons
        setState(() {
          allPersons = filteredPersons;
          rootPersonsToDisplay =
              filteredPersons; // Use filtered persons as root nodes

          // Set selected root to the first person with a prefix
          selectedRoot = filteredPersons.first;
        });

        // Show success message when refreshing
        if (!isLoading) {
          FamilyTreeUtils.showSuccessSnackbar(
              'Success', 'Family trees updated successfully');
        }
      } else {
        debugPrint('Error fetching persons: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw Exception('Failed to fetch persons: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error in _fetchData: $e');
      debugPrint('Error type: ${e.runtimeType}');
      debugPrint('Error message: ${e.toString()}');
      setState(() {
        errorMessage = 'Failed to load family data: $e';
      });
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to load family data: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _launchFamilyTree() {
    if (selectedRoot == null && allPersons.isEmpty) {
      // No family members yet, guide user to add first person
      Get.to(() => AddPersonView());
    } else {
      // Launch the family tree with the selected root
      Get.to(() => FamilyTreeScreen(
            rootPerson: selectedRoot,
            allPersons: allPersons,
          ));
    }
  }

  void _navigateToCreateTreeView() {
    // Ensure the CreateTreeLogic is registered
    if (!Get.isRegistered<CreateTreeLogic>()) {
      Get.lazyPut(() => CreateTreeLogic());
    }
    Get.to(() => const CreateTreeView());
  }

  Future<void> _addNewPerson() async {
    await Get.to(() => AddPersonView());
    // Refresh data after adding a new person
    _fetchData();
  }

  // Add new function to add a company
  Future<void> _addNewCompany() async {
    // This would be implemented to add a company
    // For now, we'll show a snackbar
    FamilyTreeUtils.showInfoSnackbar(
        'Coming Soon', 'Company tree functionality is coming soon!');
  }

  // Add new function to add a friend
  Future<void> _addNewFriend() async {
    // This would be implemented to add a friend
    // For now, we'll show a snackbar
    FamilyTreeUtils.showInfoSnackbar(
        'Coming Soon', 'Friends tree functionality is coming soon!');
  }

  void _personSelected(Person person) {
    setState(() {
      selectedRoot = person;
    });
  }

  Widget _buildProfileImageContainer(Person person, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: person.gender.toLowerCase() == 'female'
            ? const Color(0xFFDFD3FE)
            : themeHelper.getLighterShade(themeHelper.primaryColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size),
        child: person.profilePicsUrls.isNotEmpty
            ? _buildImageWithFallback(
                person.profilePicsUrls.first, person, size)
            : _buildDefaultProfileImage(person),
      ),
    );
  }

  Widget _buildImageWithFallback(String imageUrl, Person person, double size) {
    // Log the original URL for debugging
    debugPrint('Original image URL: $imageUrl');

    // Process the URL
    String processedUrl = imageUrl;

    // Handle relative URLs
    if (imageUrl.startsWith('/')) {
      processedUrl =
          'https://ec2-13-203-180-35.ap-south-1.compute.amazonaws.com:7000$imageUrl';
      debugPrint('Converted to absolute URL: $processedUrl');
    }

    // For local file paths (added by your app)
    else if (imageUrl.startsWith('/data/') ||
        imageUrl.startsWith('/storage/') ||
        imageUrl.startsWith('/var/mobile/') ||
        imageUrl.contains('profile_image_')) {
      // Try to use direct File if it's a local path
      final file = File(imageUrl);
      if (file.existsSync()) {
        debugPrint('Loading local file: $imageUrl');
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('Error loading local image: $error');
            return _buildDefaultProfileImage(person);
          },
        );
      } else {
        debugPrint('Local file does not exist: $imageUrl');
        return _buildDefaultProfileImage(person);
      }
    }

    // Use CachedNetworkImage for remote images with better error handling
    return CachedNetworkImage(
      imageUrl: processedUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(themeHelper.primaryColor),
          strokeWidth: 2,
        ),
      ),
      // errorBuilder: (context, error, stackTrace) {
      //   debugPrint('Error loading image: $error');
      //   return _buildDefaultProfileImage(person);
      // },
    );
  }

  Widget _buildDefaultProfileImage(Person person) {
    return Image.asset(
      person.gender.toLowerCase() == 'female'
          ? 'assets/icons/female.png'
          : 'assets/icons/male.png',
      fit: BoxFit.cover,
    );
  }

  Widget _buildSwipeablePersonCard(Person person, bool isSelected) {
    return Dismissible(
      key: ValueKey<int>(person.uuid),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
          size: 30,
        ),
      ),
      confirmDismiss: (direction) async {
        return await Get.dialog(
          AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              'Delete Family Member',
              style: GoogleFonts.quicksand(
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            content: Text(
              'Are you sure you want to delete ${person.name}? This action cannot be undone.',
              style: GoogleFonts.quicksand(),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.quicksand(
                    color: themeHelper.primaryColor,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Get.back(result: true),
                child: Text(
                  'Delete',
                  style: GoogleFonts.quicksand(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) async {
        try {
          await _apiService.deletePerson(person.uuid);
          setState(() {
            rootPersonsToDisplay.remove(person);
            if (selectedRoot?.uuid == person.uuid) {
              selectedRoot = rootPersonsToDisplay.isNotEmpty
                  ? rootPersonsToDisplay.first
                  : null;
            }
          });
          FamilyTreeUtils.showSuccessSnackbar(
              'Success', 'Family tree deleted successfully');
        } catch (e) {
          FamilyTreeUtils.showErrorSnackbar(
              'Error', 'Failed to delete family tree: $e');
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isSelected ? themeHelper.primaryColor : Colors.transparent,
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: () => _personSelected(person),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildProfileImageContainer(person, 50),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.name,
                        style: GoogleFonts.quicksand(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: themeHelper.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Date of Birth: ${FamilyTreeUtils.formatDateForDisplay(person.dateOfBirth) ?? 'Not set'}',
                        style: GoogleFonts.quicksand(
                          fontSize: 12,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Gender: ${person.gender}',
                        style: GoogleFonts.quicksand(
                          fontSize: 12,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                ),
                Radio<bool>(
                  value: true,
                  groupValue: isSelected,
                  activeColor: themeHelper.primaryColor,
                  onChanged: (_) => _personSelected(person),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget to build the company tree view
  Widget _buildCompanyTreeView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.business,
            size: 100,
            color: themeHelper.getLighterShade(themeHelper.primaryColor),
          ),
          const SizedBox(height: 20),
          Text(
            'Company Tree',
            style: GoogleFonts.quicksand(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: themeHelper.primaryColor,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Create your company organization structure and visualize relationships',
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _addNewCompany,
            style: ElevatedButton.styleFrom(
              backgroundColor: themeHelper.primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.business_center),
            label: Text(
              'Add Company',
              style: GoogleFonts.quicksand(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget to build the friends tree view
  Widget _buildFriendsTreeView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people,
            size: 100,
            color: themeHelper.getLighterShade(themeHelper.primaryColor),
          ),
          const SizedBox(height: 20),
          Text(
            'Friends Tree',
            style: GoogleFonts.quicksand(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: themeHelper.primaryColor,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Map your friendship connections and social circles',
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _addNewFriend,
            style: ElevatedButton.styleFrom(
              backgroundColor: themeHelper.primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.person_add),
            label: Text(
              'Add Friend',
              style: GoogleFonts.quicksand(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: themeHelper.primaryColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: Container(
          decoration: themeHelper.appBarGradient,
          child: SafeArea(
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(
                'Connections Tree', // Changed title as requested
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: themeHelper.appBarTitleSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: _navigateToCreateTreeView,
              ),
              actions: [
                // Add refresh button in app bar
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: _fetchData,
                  tooltip: 'Refresh connections',
                ),
                // Add button varies based on tree type
                Obx(() {
                  Icon icon;
                  switch (_selectedTreeType.value) {
                    case 'Company':
                      icon = const Icon(Icons.business_center,
                          color: Colors.white);
                      break;
                    case 'Friends':
                      icon = const Icon(Icons.group_add, color: Colors.white);
                      break;
                    case 'Family':
                    default:
                      icon = const Icon(Icons.person_add, color: Colors.white);
                  }

                  return IconButton(
                    icon: icon,
                    onPressed: () {
                      switch (_selectedTreeType.value) {
                        case 'Company':
                          _addNewCompany();
                          break;
                        case 'Friends':
                          _addNewFriend();
                          break;
                        case 'Family':
                        default:
                          _addNewPerson();
                      }
                    },
                    tooltip: 'Add new ${_selectedTreeType.value.toLowerCase()}',
                  );
                }),
              ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          children: [
            // Add TabBar for tree types
            Container(
              margin: const EdgeInsets.only(top: 20, left: 16, right: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(25),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  color: themeHelper.primaryColor,
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey.shade700,
                labelStyle: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(text: 'Family'),
                  Tab(text: 'Company'),
                  Tab(text: 'Friends'),
                ],
              ),
            ),

            // Tab content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Family Tree Tab
                  isLoading
                      ? Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                themeHelper.primaryColor),
                          ),
                        )
                      : errorMessage != null
                          ? _buildErrorState()
                          : allPersons.isEmpty
                              ? _buildEmptyState()
                              : Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Family Tree',
                                        style: GoogleFonts.quicksand(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          color: themeHelper.primaryColor,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        rootPersonsToDisplay.isEmpty
                                            ? 'Start your family tree by adding your first family member'
                                            : 'Select a family tree  ',
                                        style: GoogleFonts.quicksand(
                                          fontSize: 16,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                      const SizedBox(height: 24),

                                      // Root person selection section
                                      if (rootPersonsToDisplay.isNotEmpty) ...[
                                        Text(
                                          rootPersonsToDisplay == allPersons
                                              ? 'Which tree would you like to view?'
                                              : 'Your Root Family Members',
                                          style: GoogleFonts.quicksand(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: themeHelper.primaryColor,
                                          ),
                                        ),
                                        const SizedBox(height: 12),

                                        // Current selected person card
                                        if (selectedRoot != null)
                                          InkWell(
                                            onTap: () {
                                              // Show person options dialog
                                              // FamilyTreeDialogs.showAddMemberOptions(
                                              //   selectedRoot!,
                                              //   _fetchData,
                                              // );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(16),
                                              decoration: BoxDecoration(
                                                color: themeHelper
                                                    .getLighterShade(themeHelper
                                                        .primaryColor),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color:
                                                      themeHelper.primaryColor,
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  // Profile image using improved widget
                                                  _buildProfileImageContainer(
                                                      selectedRoot!, 60),
                                                  const SizedBox(width: 16),

                                                  // Person details
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          selectedRoot!.name,
                                                          style: GoogleFonts
                                                              .quicksand(
                                                            fontSize: 18,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: themeHelper
                                                                .primaryColor,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 4),
                                                        Text(
                                                          'Date of Birth: ${FamilyTreeUtils.formatDateForDisplay(selectedRoot!.dateOfBirth) ?? 'Not set'}',
                                                          style: GoogleFonts
                                                              .quicksand(
                                                            fontSize: 14,
                                                            color: Colors
                                                                .grey[800],
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 2),
                                                        Text(
                                                          'Gender: ${selectedRoot!.gender}',
                                                          style: GoogleFonts
                                                              .quicksand(
                                                            fontSize: 14,
                                                            color: Colors
                                                                .grey[800],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  // Selected indicator
                                                  Container(
                                                    width: 24,
                                                    height: 24,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: themeHelper
                                                          .primaryColor,
                                                    ),
                                                    child: const Icon(
                                                      Icons.check,
                                                      color: Colors.white,
                                                      size: 16,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                        const SizedBox(height: 16),

                                        // Family members list
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                rootPersonsToDisplay ==
                                                        allPersons
                                                    ? 'Your Family Trees'
                                                    : 'Available Members',
                                                style: GoogleFonts.quicksand(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      themeHelper.primaryColor,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Expanded(
                                                child: rootPersonsToDisplay
                                                        .isEmpty
                                                    ? Center(
                                                        child: Text(
                                                          'No family trees found',
                                                          style: GoogleFonts
                                                              .quicksand(
                                                            fontSize: 16,
                                                            color: Colors
                                                                .grey[600],
                                                          ),
                                                        ),
                                                      )
                                                    : ListView.builder(
                                                        itemCount:
                                                            rootPersonsToDisplay
                                                                .length,
                                                        itemBuilder:
                                                            (context, index) {
                                                          final person =
                                                              rootPersonsToDisplay[
                                                                  index];
                                                          final isSelected =
                                                              selectedRoot
                                                                      ?.uuid ==
                                                                  person.uuid;
                                                          return _buildSwipeablePersonCard(
                                                              person,
                                                              isSelected);
                                                        },
                                                      ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],

                                      // Empty state (this should never be reached but added for safety)
                                      if (rootPersonsToDisplay.isEmpty)
                                        _buildEmptyState(),
                                    ],
                                  ),
                                ),

                  // Company Tree Tab
                  _buildCompanyTreeView(),

                  // Friends Tree Tab
                  _buildFriendsTreeView(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Obx(() {
        // Different FAB based on selected tree type
        switch (_selectedTreeType.value) {
          case 'Company':
            return FloatingActionButton.extended(
              onPressed: _addNewCompany,
              label: Text(
                'Add Company',
                style: GoogleFonts.quicksand(
                  fontWeight: FontWeight.w600,
                ),
              ),
              icon: const Icon(Icons.business_center),
              backgroundColor: themeHelper.primaryColor,
              heroTag: 'addCompany',
            );
          case 'Friends':
            return FloatingActionButton.extended(
              onPressed: _addNewFriend,
              label: Text(
                'Add Friend',
                style: GoogleFonts.quicksand(
                  fontWeight: FontWeight.w600,
                ),
              ),
              icon: const Icon(Icons.person_add_alt_1),
              backgroundColor: themeHelper.primaryColor,
              heroTag: 'addFriend',
            );
          case 'Family':
          default:
            return allPersons.isNotEmpty
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // View family tree button
                      FloatingActionButton.extended(
                        onPressed: _launchFamilyTree,
                        label: Text(
                          'View Family Tree',
                          style: GoogleFonts.quicksand(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        icon: const Icon(Icons.account_tree),
                        backgroundColor: themeHelper.primaryColor,
                        heroTag: 'viewTree',
                      ),
                    ],
                  )
                : FloatingActionButton.extended(
                    onPressed: _addNewPerson,
                    label: Text(
                      'Add First Member',
                      style: GoogleFonts.quicksand(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    icon: const Icon(Icons.person_add),
                    backgroundColor: themeHelper.primaryColor,
                    heroTag: 'addFirstPerson',
                  );
        }
      }),
    );
  }

  Widget _buildEmptyState() {
    String message = '';
    IconData icon;
    String buttonText = '';
    Function() onPressed;

    // Customize empty state based on tree type
    switch (_selectedTreeType.value) {
      case 'Company':
        message =
            'Add your first company to begin building your organization structure';
        icon = Icons.business;
        buttonText = 'Add First Company';
        onPressed = _addNewCompany;
        break;
      case 'Friends':
        message =
            'Add your first friend to start mapping your social connections';
        icon = Icons.people;
        buttonText = 'Add First Friend';
        onPressed = _addNewFriend;
        break;
      case 'Family':
      default:
        message =
            'Add your first family member to get started building your family tree';
        icon = Icons.family_restroom;
        buttonText = 'Add First Member';
        onPressed = _addNewPerson;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 120,
              color: themeHelper.getLighterShade(themeHelper.primaryColor),
            ),
            const SizedBox(height: 24),
            Text(
              'Your ${_selectedTreeType.value} Tree is Empty',
              style: GoogleFonts.quicksand(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: themeHelper.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.quicksand(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeHelper.primaryColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(icon),
              label: Text(
                buttonText,
                style: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: GoogleFonts.quicksand(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.red.shade800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage ?? 'Unknown error',
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchData,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeHelper.primaryColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () {
                switch (_selectedTreeType.value) {
                  case 'Company':
                    _addNewCompany();
                    break;
                  case 'Friends':
                    _addNewFriend();
                    break;
                  case 'Family':
                  default:
                    _addNewPerson();
                }
              },
              icon: const Icon(
                Icons.add_circle_outline,
                color: Colors.grey,
              ),
              label: Text(
                'Add New ${_selectedTreeType.value == 'Family' ? 'Person' : _selectedTreeType.value}',
                style: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: themeHelper.primaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
