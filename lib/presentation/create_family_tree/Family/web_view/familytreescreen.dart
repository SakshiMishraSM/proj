import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_api_service.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_utils.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_dialogs.dart';

class FamilyTreeScreen extends StatefulWidget {
  final Person? rootPerson;
  final List<Person> allPersons;
  final bool useInitialData;

  FamilyTreeScreen({
    Key? key,
    this.rootPerson,
    required this.allPersons,
    this.useInitialData = true,
  }) : super(key: key);

  @override
  State<FamilyTreeScreen> createState() => _FamilyTreeScreenState();
}

class _FamilyTreeScreenState extends State<FamilyTreeScreen> {
  late WebViewController _controller;
  final FamilyTreeApiService _apiService = FamilyTreeApiService();
  bool isLoading = true;
  List<Person> persons = [];
  Person? currentRoot;
  String currentLayout = 'vertical';
  double currentZoom = 1.0;
  String? errorMessage;
  bool isExpanded = true;
  final ThemeHelper themeHelper = ThemeHelper();

  @override
  void initState() {
    super.initState();
    if (widget.useInitialData) {
      persons = List.from(widget.allPersons);
      currentRoot =
          widget.rootPerson ?? (persons.isNotEmpty ? persons.first : null);
      _initWebView();
      // Add automatic refresh
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _refreshData();
      });
    } else {
      _fetchData();
    }
  }

  Future<void> _fetchData() async {
    setState(() => isLoading = true);

    try {
      // Fetch all persons from API
      final List<Person> fetchedPersons = await _apiService.getAllPersons();

      setState(() {
        persons = fetchedPersons;
        // Set root person (first person if none specified)
        if (persons.isNotEmpty) {
          currentRoot = widget.rootPerson ?? persons.first;
        }
        errorMessage = null;
      });

      _initWebView();
    } catch (e) {
      debugPrint('Error fetching data: $e');
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load family data: $e';
      });
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to load family data: $e');
    }
  }

  // void _initWebView() {
  //   _controller = WebViewController()
  //     ..setJavaScriptMode(JavaScriptMode.unrestricted)
  //     ..setBackgroundColor(Colors.white)
  //     ..enableZoom(true)
  //     ..setNavigationDelegate(
  //       NavigationDelegate(
  //         onPageFinished: (String url) {
  //           debugPrint('WebView loaded successfully');
  //           _loadFamilyTreeData();
  //           _applyThemeColors();
  //         },
  //         onWebResourceError: (WebResourceError error) {
  //           debugPrint('WebView error: ${error.description}');
  //           setState(() {
  //             errorMessage = 'WebView error: ${error.description}';
  //             isLoading = false;
  //           });
  //           FamilyTreeUtils.showErrorSnackbar(
  //               'Error', 'WebView error: ${error.description}');
  //         },
  //       ),
  //     )
  //     ..addJavaScriptChannel(
  //       'Console',
  //       onMessageReceived: (JavaScriptMessage message) {
  //         debugPrint('JavaScript console: ${message.message}');
  //       },
  //     )
  //     ..addJavaScriptChannel(
  //       'Flutter',
  //       onMessageReceived: (JavaScriptMessage message) {
  //         _handleJsMessage(message.message);
  //       },
  //     )
  //     ..loadHtmlString(_getFamilyTreeHtml());
  //
  //   // Add a small delay to ensure WebView is properly initialized
  //   Future.delayed(const Duration(milliseconds: 1000), () {
  //     setState(() => isLoading = false);
  //   });
  // }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..enableZoom(true)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            debugPrint('WebView loaded successfully');
            _loadFamilyTreeData();
            _applyThemeColors();
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('WebView error: ${error.description}');
            setState(() {
              errorMessage = 'WebView error: ${error.description}';
              isLoading = false;
            });
            FamilyTreeUtils.showErrorSnackbar(
                'Error', 'WebView error: ${error.description}');
          },
        ),
      )
      ..addJavaScriptChannel(
        'Console',
        onMessageReceived: (JavaScriptMessage message) {
          debugPrint('JavaScript console: ${message.message}');
        },
      )
      ..addJavaScriptChannel(
        'Flutter',
        onMessageReceived: (JavaScriptMessage message) {
          _handleJsMessage(message.message);
        },
      )
    // Choose HTML file based on current layout
      ..loadHtmlString(currentLayout == 'vertical'
          ? _getVerticalFamilyTreeHtml()
          : _getHorizontalFamilyTreeHtml());

    // Add a small delay to ensure WebView is properly initialized
    Future.delayed(const Duration(milliseconds: 1000), () {
      setState(() => isLoading = false);
    });
  }

// Method to handle layout changes
  void _changeLayout(String layout) {
    // If already in this layout, do nothing
    if (layout == currentLayout) return;

    setState(() {
      isLoading = true;
      currentLayout = layout;
    });

    // Re-initialize the webview with the new layout
    _initWebView();
  }

  void _applyThemeColors() {
    // Get the primary color and its lighter shade
    final primaryColorHex =
        '#${themeHelper.primaryColor.value.toRadixString(16).substring(2)}';
    final lighterColorHex =
        '#${themeHelper.getLighterShade(themeHelper.primaryColor).value.toRadixString(16).substring(2)}';
    final femaleColorHex =
        '#${themeHelper.getLighterShade(const Color(0xFFDFD3FE)).value.toRadixString(16).substring(2)}';

    // Update the theme colors in JavaScript
    _controller.runJavaScript("""
    updateThemeColors('$primaryColorHex', '$lighterColorHex', '$femaleColorHex');
  """);
  }

  void _handleJsMessage(String message) {
    debugPrint('Raw message received from JS: $message');

    try {
      final data = jsonDecode(message);
      final String type = data['type'] ?? '';

      debugPrint('Decoded message type: $type');

      switch (type) {
        case 'nodeClick':
          final dynamic id = data['id'];
          debugPrint(
              'Node clicked with ID (raw): $id (type: ${id.runtimeType})');

          try {
            int personId;
            if (id is int) {
              personId = id;
            } else if (id is String) {
              personId = int.parse(id);
            } else {
              debugPrint('Unexpected ID type: ${id.runtimeType}');
              return;
            }

            debugPrint('Converted personId: $personId');
            _handleNodeClick(personId);
          } catch (e) {
            debugPrint('Error parsing ID: $e');
          }
          break;
        case 'exportImage':
          _handleImageExport(data['data']);
          break;
        case 'ready':
          setState(() {
            isLoading = false;
          });
          break;
        case 'error':
          debugPrint('JS Error: ${data['message']}');
          FamilyTreeUtils.showErrorSnackbar('Error', data['message']);
          setState(() {
            errorMessage = data['message'];
          });
          break;
        case 'debug':
          debugPrint('JS Debug: ${data['message']}');
          break;
        default:
          debugPrint('Unknown message type: $type');
      }
    } catch (e) {
      debugPrint('Error parsing JS message: $e');
    }
  }

  Future<void> _loadFamilyTreeData() async {
    setState(() {
      isLoading = true;
    });

    if (persons.isEmpty) {
      await _controller.runJavaScript(
          "showEmptyState('No family members found. Add your first family member to begin.');");
      setState(() {
        isLoading = false;
      });
      return;
    }

    final familyData = _prepareFamilyData();
    final dataJsonString = jsonEncode(familyData).replaceAll("'", "\\'");

    try {
      // Pass properly escaped JSON string to the JavaScript function
      await _controller
          .runJavaScript("initializeFamilyTree('${dataJsonString}');");

      // Wait for a short time to ensure tree has processed the data
      await Future.delayed(const Duration(milliseconds: 500));

      // Then, if we have a root person, center on it
      if (currentRoot != null) {
        await _controller.runJavaScript("centerOnNode(${currentRoot!.uuid});");
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error executing JavaScript: $e');
      setState(() {
        errorMessage = 'Error loading family tree: $e';
        isLoading = false;
      });
      FamilyTreeUtils.showErrorSnackbar(
          'Error', 'Failed to load family tree: $e');
    }
  }

  Map<String, dynamic> _prepareFamilyData() {
    final List<Map<String, dynamic>> nodes = [];
    final List<Map<String, dynamic>> links = [];

    // Create maps to track relationships efficiently
    final Map<int, int> personIndexMap = {};
    final Map<int, List<int>> parentToChildrenMap = {};
    final Map<int, List<int>> childToParentsMap = {};
    final Map<int, List<int>> spouseMap = {};
    final Map<int, List<int>> siblingMap = {};

    // First pass: Create nodes and build relationship maps
    for (int i = 0; i < persons.length; i++) {
      final person = persons[i];
      personIndexMap[person.uuid] = i;

      // Initialize relationship maps for this person
      parentToChildrenMap[person.uuid] = [];
      childToParentsMap[person.uuid] = [];
      spouseMap[person.uuid] = [];
      siblingMap[person.uuid] = [];

      // Create node data
      final Map<String, dynamic> nodeData = {
        'id': person.uuid,
        'name': person.name,
        'gender': person.gender.toLowerCase(),
        'data': {
          'birthDate': person.dateOfBirth != null
              ? FamilyTreeUtils.formatDateForDisplay(person.dateOfBirth)
              : 'No birth date',
          'uuid': person.uuid,
        }
      };

      // Add profile image if available
      if (person.profilePicsUrls.isNotEmpty) {
        String photoUrl = person.profilePicsUrls[0];
        // Ensure the URL is absolute
        if (photoUrl.startsWith('/')) {
          photoUrl =
          'https://ec2-13-203-180-35.ap-south-1.compute.amazonaws.com:7000$photoUrl';
        }
        // Add the image URL to the node data
        nodeData['image'] = photoUrl;
        debugPrint('Added image URL for person ${person.name}: $photoUrl');
      }

      nodes.add(nodeData);

      // Process relationships
      for (final relationship in person.relationships) {
        final relationType = relationship['relation_type'] as String;
        final relatedPersonUuid =
            int.tryParse(relationship['related_person_uuid'].toString()) ?? 0;

        // Skip if related person ID is invalid
        if (relatedPersonUuid == 0) continue;

        // Initialize maps for related person if not already done
        parentToChildrenMap.putIfAbsent(relatedPersonUuid, () => []);
        childToParentsMap.putIfAbsent(relatedPersonUuid, () => []);
        spouseMap.putIfAbsent(relatedPersonUuid, () => []);
        siblingMap.putIfAbsent(relatedPersonUuid, () => []);

        // Process based on relationship type
        if (relationType.toLowerCase().contains('spouse')) {
          // Add to spouse map (bidirectional)
          if (!spouseMap[person.uuid]!.contains(relatedPersonUuid)) {
            spouseMap[person.uuid]!.add(relatedPersonUuid);
          }
          if (!spouseMap[relatedPersonUuid]!.contains(person.uuid)) {
            spouseMap[relatedPersonUuid]!.add(person.uuid);
          }
        } else if (relationType.toLowerCase().contains('to')) {
          // Person is parent of related person
          if (!parentToChildrenMap[person.uuid]!.contains(relatedPersonUuid)) {
            parentToChildrenMap[person.uuid]!.add(relatedPersonUuid);
          }
          if (!childToParentsMap[relatedPersonUuid]!.contains(person.uuid)) {
            childToParentsMap[relatedPersonUuid]!.add(person.uuid);
          }
        } else if (relationType.toLowerCase().contains('of')) {
          // Person is child of related person
          if (!childToParentsMap[person.uuid]!.contains(relatedPersonUuid)) {
            childToParentsMap[person.uuid]!.add(relatedPersonUuid);
          }
          if (!parentToChildrenMap[relatedPersonUuid]!.contains(person.uuid)) {
            parentToChildrenMap[relatedPersonUuid]!.add(person.uuid);
          }
        } else if (relationType.toLowerCase().contains('sibling')) {
          // Add to sibling map (bidirectional)
          if (!siblingMap[person.uuid]!.contains(relatedPersonUuid)) {
            siblingMap[person.uuid]!.add(relatedPersonUuid);
          }
          if (!siblingMap[relatedPersonUuid]!.contains(person.uuid)) {
            siblingMap[relatedPersonUuid]!.add(person.uuid);
          }
        }
      }
    }

    // Second pass: Infer siblings from common parents (key improvement)
    for (int i = 0; i < persons.length; i++) {
      final person = persons[i];
      final parents = childToParentsMap[person.uuid] ?? [];

      // For each parent, find all their children (which are siblings of this person)
      for (final parentId in parents) {
        final siblings = parentToChildrenMap[parentId] ?? [];

        // Add all siblings except self
        for (final siblingId in siblings) {
          if (siblingId != person.uuid &&
              !siblingMap[person.uuid]!.contains(siblingId)) {
            siblingMap[person.uuid]!.add(siblingId);
            siblingMap[siblingId]!.add(person.uuid);
          }
        }
      }
    }

    // Update node data with relationship information
    for (int i = 0; i < persons.length; i++) {
      final person = persons[i];
      final nodeData = nodes[i]['data'] as Map<String, dynamic>;

      // Add relationship data to help JavaScript rendering
      nodeData['parents'] = childToParentsMap[person.uuid] ?? [];
      nodeData['children'] = parentToChildrenMap[person.uuid] ?? [];
      nodeData['spouses'] = spouseMap[person.uuid] ?? [];
      nodeData['siblings'] = siblingMap[person.uuid] ?? [];
      print(nodeData['siblings']);
    }

    // Third pass: Create links between family members
    // Track processed relationships to avoid duplicates
    final Set<String> processedLinks = {};

    for (int i = 0; i < persons.length; i++) {
      final person = persons[i];

      // Create parent-child links
      final children = parentToChildrenMap[person.uuid] ?? [];
      for (final childId in children) {
        final linkKey = 'p${person.uuid}-c$childId';
        if (!processedLinks.contains(linkKey)) {
          links.add({
            'source': person.uuid,
            'target': childId,
            'type': 'parent-child'
          });
          processedLinks.add(linkKey);
        }
      }

      // Create spouse links
      final spouses = spouseMap[person.uuid] ?? [];
      for (final spouseId in spouses) {
        // Create a unique marriage ID to avoid duplicates
        final ids = [person.uuid, spouseId]..sort();
        final marriageKey = 's${ids[0]}-s${ids[1]}';

        if (!processedLinks.contains(marriageKey)) {
          links.add(
              {'source': person.uuid, 'target': spouseId, 'type': 'marriage'});
          processedLinks.add(marriageKey);
        }
      }

      // Create sibling links
      final siblings = siblingMap[person.uuid] ?? [];
      for (final siblingId in siblings) {
        // Only add the link if the sibling ID is greater than the person ID to avoid duplicates
        if (siblingId > person.uuid) {
          final linkKey = 'sib${person.uuid}-sib$siblingId';
          if (!processedLinks.contains(linkKey)) {
            links.add({
              'source': person.uuid,
              'target': siblingId,
              'type': 'sibling'
            });
            processedLinks.add(linkKey);
          }
        }
      }
    }

    return {
      'nodes': nodes,
      'links': links,
      'rootId': currentRoot?.uuid ?? (nodes.isNotEmpty ? nodes[0]['id'] : null)
    };
  }

  void _handleNodeClick(int personId) {
    debugPrint('_handleNodeClick called with ID: $personId');

    try {
      // Find the person in our list with proper error handling
      Person selectedPerson;

      try {
        selectedPerson = persons.firstWhere(
              (p) => p.uuid == personId,
          orElse: () {
            debugPrint('Person not found with ID: $personId, using fallback');
            return currentRoot != null ? currentRoot! : persons.first;
          },
        );

        debugPrint(
            'Found person: ${selectedPerson.name} (UUID: ${selectedPerson.uuid})');
      } catch (e) {
        debugPrint('Error finding person with ID $personId: $e');
        return;
      }

      // Ensure we're calling on UI thread with a slight delay to avoid race conditions
      Future.microtask(() {
        try {
          // Pass the root node ID from currentRoot to determine if this is the root
          final int? rootId = currentRoot?.uuid;

          FamilyTreeDialogs.showAddMemberOptions(
            selectedPerson,
            _refreshData,
            rootNodeId: rootId, // Pass the root node ID correctly
          );
          debugPrint('Dialog shown successfully');
        } catch (e) {
          debugPrint('Error showing dialog: $e');
          // Simple fallback dialog
          Get.dialog(
            AlertDialog(
              title: Text('Family Options'),
              content: Text('Options for ${selectedPerson.name}'),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text('Close'),
                ),
              ],
            ),
          );
        }
      });
    } catch (e) {
      debugPrint('Error in _handleNodeClick: $e');
    }
  }

  // Method for sharing image with link (without saving to gallery)
  Future<void> _shareTreeWithImage() async {
    try {
      FamilyTreeUtils.showSuccessSnackbar(
        'Preparing Share',
        'Creating image of your family tree...',
      );

      // Export the SVG first
      _controller.runJavaScript("exportSVG();");

      // Wait for the image data
      Uint8List? imageData;
      try {
        // Create a temporary file for sharing
        imageData = await _waitForExportedImageData();
        if (imageData == null) {
          FamilyTreeUtils.showErrorSnackbar(
            'Error',
            'Could not create family tree image',
          );
          return;
        }
      } catch (e) {
        FamilyTreeUtils.showErrorSnackbar(
          'Error',
          'Could not create family tree image: $e',
        );
        return;
      }

      // Make sure we have a root person
      if (currentRoot == null) {
        FamilyTreeUtils.showErrorSnackbar(
          'Error',
          'Could not share family tree. No root person selected.',
        );
        return;
      }

      // Create a temporary file for sharing (won't be saved to gallery)
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
          '${tempDir.path}/family_tree_share_${DateTime.now().millisecondsSinceEpoch}.png');
      await tempFile.writeAsBytes(imageData);

      // Generate the deep link for the current root person
      final String treeDeepLink = _generateDeepLink(currentRoot!.uuid);

      // Create message with link
      final String message =
          "I made a family tree using the Nyota App. Tap the link to check it out: $treeDeepLink";

      // Share the image with text
      await Share.shareXFiles(
        [XFile(tempFile.path)],
        text: message,
      );
    } catch (e) {
      debugPrint('Error sharing family tree: $e');
      FamilyTreeUtils.showErrorSnackbar(
        'Error',
        'Failed to share family tree: ${e.toString()}',
      );
    }
  }

  String _generateDeepLink(int personId) {
    // Format: nyotauser://family_tree/${personId}
    return 'nyotauser://family_tree/$personId';
  }

// Method for saving image to gallery only
  Future<void> _downloadImage() async {
    try {
      FamilyTreeUtils.showSuccessSnackbar(
        'Saving Image',
        'Saving family tree to gallery...',
      );

      // Export the SVG
      _controller.runJavaScript("exportSVG();");

      // Wait for the image data
      Uint8List? imageData;
      try {
        imageData = await _waitForExportedImageData();
        if (imageData == null) {
          FamilyTreeUtils.showErrorSnackbar(
            'Error',
            'Could not create family tree image',
          );
          return;
        }
      } catch (e) {
        FamilyTreeUtils.showErrorSnackbar(
          'Error',
          'Could not create family tree image: $e',
        );
        return;
      }

      // Save to gallery
      final String? savedPath = await FamilyTreeUtils.saveImage(imageData);

      if (savedPath != null) {
        FamilyTreeUtils.showSuccessSnackbar(
          'Success',
          'Family tree image saved to gallery',
        );
      } else {
        FamilyTreeUtils.showErrorSnackbar(
          'Error',
          'Could not save image to gallery',
        );
      }
    } catch (e) {
      debugPrint('Error saving image: $e');
      FamilyTreeUtils.showErrorSnackbar(
        'Error',
        'Failed to save image: ${e.toString()}',
      );
    }
  }

// Helper method to wait for exported image data
  Future<Uint8List?> _waitForExportedImageData() async {
    // Create a completer that will be resolved when the image data is ready
    final completer = Completer<Uint8List?>();

    // Set up a timeout
    final timeout = Duration(seconds: 15);

    // Set up a subscription to listen for the image data
    final subscription = _exportedImageDataController.stream.listen((data) {
      if (!completer.isCompleted) {
        completer.complete(data);
      }
    });

    // Set up a timer to handle timeout
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        subscription.cancel();
        completer.complete(null);
      }
    });

    // Wait for either the image to be exported or timeout
    final result = await completer.future;

    // Clean up
    subscription.cancel();
    timer.cancel();

    return result;
  }

// Add new StreamController for image data
  final _exportedImageDataController = StreamController<Uint8List>.broadcast();

// Update the image export handler to emit data directly
  void _handleImageExport(String dataUrl) async {
    try {
      // Extract base64 data
      if (dataUrl.contains('base64,')) {
        String base64Data = dataUrl.split('base64,')[1];
        final imageData = base64Decode(base64Data);

        // Emit the image data directly through the controller
        _exportedImageDataController.add(imageData);
      } else {
        FamilyTreeUtils.showErrorSnackbar('Error', 'Invalid image data format');
      }
    } catch (e) {
      FamilyTreeUtils.showErrorSnackbar('Error', 'Failed to process image: $e');
    }
  }

  @override
  void dispose() {
    //_exportedImageController.close();
    _exportedImageDataController.close(); // Close the new controller
    super.dispose();
  }

  Future<void> _refreshData() async {
    setState(() => isLoading = true);

    try {
      // Fetch updated data
      final List<Person> updatedPersons = await _apiService.getAllPersons();

      setState(() {
        persons = updatedPersons;
        errorMessage = null;
        // Keep the current root if it still exists
        if (currentRoot != null) {
          final rootExists = persons.any((p) => p.uuid == currentRoot!.uuid);
          if (!rootExists && persons.isNotEmpty) {
            currentRoot = persons.first;
          }
        } else if (persons.isNotEmpty) {
          currentRoot = persons.first;
        }
      });

      // Reload the tree with new data
      await _loadFamilyTreeData();

      FamilyTreeUtils.showSuccessSnackbar('Success', 'Family tree refreshed');
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to refresh data: $e';
        isLoading = false;
      });
      FamilyTreeUtils.showErrorSnackbar('Error', 'Failed to refresh data: $e');
    }
  }

  // void _changeLayout(String layout) {
  //   setState(() {
  //     currentLayout = layout;
  //   });
  //   _controller.runJavaScript("changeLayout('$layout');");
  // }

  void _exportImage() {
    _controller.runJavaScript("exportSVG();");
  }

  @override
  Widget build(BuildContext context) {
    final ThemeHelper themeHelper = ThemeHelper();
    return Scaffold(
      backgroundColor: themeHelper.primaryColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: Container(
          decoration: themeHelper.appBarGradient,
          child: SafeArea(
            child: AppBar(
              elevation: 0,
              backgroundColor: Colors.transparent,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Get.back(),
              ),
              title: Text(
                'Family Tree',
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: themeHelper.appBarTitleSize,
                  fontWeight: FontWeight.w500,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.white),
                  tooltip: 'Share Family Tree',
                  onPressed: _shareTreeWithImage,
                ),

                // // Layout options
                PopupMenuButton<String>(
                  icon: const Icon(Icons.view_array, color: Colors.white),
                  tooltip: 'Change Layout',
                  onSelected: _changeLayout,
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'vertical',
                      child: Row(
                        children: [
                          Icon(Icons.arrow_downward, size: 18),
                          SizedBox(width: 8),
                          Text('Top to Bottom'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'horizontal',
                      child: Row(
                        children: [
                          Icon(Icons.arrow_forward, size: 18),
                          SizedBox(width: 8),
                          Text('Left to Right'),
                        ],
                      ),
                    ),
                  ],
                ),
                // Refresh button
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: _refreshData,
                ),
                // Export button
                IconButton(
                  icon: const Icon(Icons.save_alt, color: Colors.white),
                  onPressed: _downloadImage,
                ),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Main content container with rounded corners
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: errorMessage != null
                ? _buildErrorState()
                : ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
              child:
              Center(child: WebViewWidget(controller: _controller)),
            ),
          ),

          // Loading indicator
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: Center(
                child: CircularProgressIndicator(
                  valueColor:
                  AlwaysStoppedAnimation<Color>(themeHelper.primaryColor),
                ),
              ),
            ),

          // Tips overlay
          Positioned(
            left: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Tips:',
                    style: GoogleFonts.quicksand(
                      fontWeight: FontWeight.bold,
                      color: themeHelper.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Tap any person to add family members',
                    style: GoogleFonts.quicksand(fontSize: 12),
                  ),
                  Text(
                    '• Use fingers to zoom and navigate',
                    style: GoogleFonts.quicksand(fontSize: 12),
                  ),
                  Text(
                    '• Change layout in the top menu',
                    style: GoogleFonts.quicksand(fontSize: 12),
                  ),
                  Text(
                    '• Use parents to add siblings',
                    style: GoogleFonts.quicksand(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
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
              onPressed: _refreshData,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeHelper.primaryColor,
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  String _getVerticalFamilyTreeHtml() {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=0.5, maximum-scale=5.0, user-scalable=yes">
  <title>Family Tree</title>
  <style>
    body, html {
      margin: 0;
      padding: 0;
      width: 100%;
      height: 100%;
      font-family: Arial, sans-serif;
      overflow: hidden;
      background-color: #ffffff;
      touch-action: none; /* Prevent browser default touch actions */
    }

    #tree-container {
      width: 100%;
      height: 100%;
      overflow: hidden;
      position: relative;
    }

    #tree-content {
      position: absolute;
      top: 0;
      left: 0;
      width: 20000px;  /* Larger width to allow expansion */
      height: 20000px; /* Larger height to allow expansion */
      transform-origin: 0 0;
      will-change: transform; /* Optimization for better performance */
    }

    .node {
      width: 145px;
      height: 60px;
      margin: 0 15px;
      background-color: var(--node-bg-color, #EEE4FE);
      border-radius: 8px;
      box-shadow: 0 2px 4px rgba(0,0,0,0.1);
      display: flex;
      align-items: center;
      padding: 6px;
      box-sizing: border-box;
      cursor: pointer;
      position: absolute;
      z-index: 2; /* Higher z-index than connections */
    }

    .node.female {
      background-color: var(--node-female-bg-color, #DFD3FE);
    }

    .node.root {
      border: 4px solid var(--primary-color, #865AEE);
      box-shadow: 0 0 8px rgba(134, 90, 238, 0.5);
    }

    .node-image {
      width: 40px;
      height: 40px;
      background-color: #FFF;
      border-radius: 50%;
      overflow: hidden;
      display: flex;
      align-items: center;
      justify-content: center;
      margin-right: 8px;
      font-size: 20px;
    }

    .node-image img {
      width: 100%;
      height: 100%;
      object-fit: cover;
    }

    .node-details {
      display: flex;
      flex-direction: column;
      justify-content: center;
      overflow: hidden;
      flex: 1;
    }

    .node-name {
      font-weight: bold;
      color:  var(--primary-color, #865AEE);
      font-size: 14px;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    .node-date {
      font-size: 12px;
      color: #666;
    }

    /* Connection lines */
    .connector {
      position: absolute;
      background-color: var(--primary-color, #865AEE);
      z-index: 1;
      pointer-events: none;
    }

    /* Horizontal and vertical connector styles */
    .horizontal-connector {
      height: 2px;
    }

    .vertical-connector {
      width: 2px;
    }

    /* Marriage connector style */
    .marriage-connector {
      height: 2px;
      background-color: var(--primary-color, #865AEE);
      opacity: 0.9;
    }

    /* Sibling connector style */
    .sibling-connector {
      position: absolute;
      border-top: 2px dotted var(--primary-color, #865AEE);
      height: 0;
      background: none;
      opacity: 0.8;
      pointer-events: none;
      z-index: 1;
    }

    .empty-state {
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      height: 100vh;
      color: #865AEE;
      text-align: center;
      padding: 20px;
    }

    .empty-state .icon {
      font-size: 64px;
      margin-bottom: 20px;
    }

    .empty-state h2 {
      margin-bottom: 10px;
      font-size: 24px;
    }

    .empty-state p {
      color: #666;
      max-width: 80%;
    }

    /* Loading indicator */
    .loading-indicator {
      position: absolute;
      top: 50%;
      left: 50%;
      transform: translate(-50%, -50%);
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      color: #865AEE;
    }

    .spinner {
      width: 40px;
      height: 40px;
      border: 4px solid rgba(134, 90, 238, 0.2);
      border-radius: 50%;
      border-top-color: #865AEE;
      animation: spin 1s ease-in-out infinite;
      margin-bottom: 16px;
    }

    @keyframes spin {
      to { transform: rotate(360deg); }
    }

    /* Scale control overlay */
    .scale-info {
      position: fixed;
      bottom: 10px;
      right: 10px;
      background-color: rgba(255, 255, 255, 0.8);
      padding: 5px 10px;
      border-radius: 12px;
      font-size: 12px;
      color: #865AEE;
      z-index: 1000;
    }
  </style>
</head>
<body>
  <div id="tree-container">
    <div id="tree-content"></div>
    <div id="loading-indicator" class="loading-indicator">
      <div class="spinner"></div>
      <div>Generating Family Tree...</div>
    </div>
    <div id="scale-info" class="scale-info" style="display: none;">
      Zoom: 100%
    </div>
  </div>

  <script>
  
  let themeColors = {
      primaryColor: '#865AEE',
      lighterColor: '#EEE4FE',
      femaleColor: '#DFD3FE'
    };
  
    // Global variables
    let familyData = null;
    let currentLayout = 'vertical';
    let scale = 1.5;
    let rootNodeId = null;
    let treeContainer = document.getElementById('tree-container');
    let treeContent = document.getElementById('tree-content');
    let loadingIndicator = document.getElementById('loading-indicator');
    let scaleInfo = document.getElementById('scale-info');

    // Content position tracking
    let contentMidpointX = 10000; // Center of the content area
    let contentMidpointY = 10000;  // Center of the content area

    // Zoom and pan state variables
    let isPanning = false;
    let startX, startY;
    let lastScrollLeft, lastScrollTop;
    let initialScale = 1.0;

    // Touch variables
    let touchStartTime = 0;
    let hasMoved = false;
    let initialDistance = 0;
    let lastPinchCenter = { x: 0, y: 0 };
    let isTouchZooming = false;
    let activePointers = [];
    let zoomStartScrollLeft = 0;
    let zoomStartScrollTop = 0;
    let touchStartedOnNode = false;
    let longPressTimer = null;
    let dragThreshold = 10;

    // Track positions and relationships
    const nodeElements = {};
    const nodePositions = {};
    const nodeRelationships = {};
    const levelHeights = {};

    // Node and level tracking
    const nodeLevels = {};
    const nodeSubtrees = {};
    const levelNodes = {};

    // Family groups for better layout
    const familyGroups = {};

    // Processed nodes to avoid duplication
    const processedNodes = new Set();

    // Spacing constants
    const BASE_LEVEL_VERTICAL_SPACING = 120;
    const BASE_SIBLING_SPACING = 140;
    const BASE_SPOUSE_SPACING = 80;
    const BASE_CHILD_SPACING = 160;
    let LEVEL_VERTICAL_SPACING = BASE_LEVEL_VERTICAL_SPACING;
    let SIBLING_SPACING = BASE_SIBLING_SPACING;
    let SPOUSE_SPACING = BASE_SPOUSE_SPACING;
    let CHILD_SPACING = BASE_CHILD_SPACING;
    const NODE_WIDTH = 155;
    const NODE_HEIGHT = 65;

    // Map for node data lookup
    const nodeDataMap = {};

    // Debug logging function that sends logs to Flutter
    function debugLog(msg, data = null) {
      const logMessage = data !== null ?
        "DEBUG: " + msg + " " + JSON.stringify(data) :
    "DEBUG: " + msg;
      console.log(logMessage);

      if (window.Flutter) {
        Flutter.postMessage(JSON.stringify({
          type: 'debug',
          message: logMessage
        }));
      }
    }

    // Initialize tree with proper size and position
    function initializeTree() {
      // Set tree content to be large with midpoint at center
      treeContent.style.width = '20000px';
      treeContent.style.height = '20000px';

      // Set transform origin to top left for proper scaling
      treeContent.style.transformOrigin = '0 0';

      // Apply initial scale
      updateScale();

      // Set up handlers for gestures
      setupEventHandlers();
    }

    function updateThemeColors(primaryColor, lighterColor, femaleColor) {
      themeColors = {
        primaryColor: primaryColor,
        lighterColor: lighterColor,
        femaleColor: femaleColor
      };
      
      // Apply colors to CSS variables
      document.documentElement.style.setProperty('--primary-color', primaryColor);
      document.documentElement.style.setProperty('--node-bg-color', lighterColor);
      document.documentElement.style.setProperty('--node-female-bg-color', femaleColor);
      
      // If the tree is already built, redraw it with new colors
      if (familyData) {
        buildFamilyTree();
      }
    }
    
    
    // Set up gesture handlers with better touch handling
    function setupEventHandlers() {
  // Mouse handlers for panning
  treeContainer.addEventListener('mousedown', handleMouseDown);
  document.addEventListener('mousemove', handleMouseMove);
  document.addEventListener('mouseup', handleMouseUp);

  // Capture phase for touch events to intercept them before they reach nodes
  treeContainer.addEventListener('touchstart', handleTouchStart, { passive: false, capture: true });
  treeContainer.addEventListener('touchmove', handleTouchMove, { passive: false, capture: true });
  treeContainer.addEventListener('touchend', handleTouchEnd, { passive: false, capture: true });
  treeContainer.addEventListener('touchcancel', handleTouchEnd, { passive: false, capture: true });

  // Prevent default browser touch actions on the container
  treeContainer.style.touchAction = 'none';
  
  // Prevent double-tap zoom on mobile
  treeContainer.addEventListener('dblclick', function(e) {
    e.preventDefault();
  }, { passive: false });

  // Mouse wheel for zoom with smoother behavior
  treeContainer.addEventListener('wheel', handleWheel, { passive: false });
  
  // Add event listeners to all nodes to allow tap detection but prevent default behavior
  function updateNodeEventListeners() {
    const nodes = document.querySelectorAll('.node');
    nodes.forEach(node => {
      if (!node.hasAttribute('data-touch-listeners')) {
        node.setAttribute('data-touch-listeners', 'true');
        node.addEventListener('touchstart', function(e) {
          // Let the container's touchstart handler deal with it
          e.stopPropagation();
        }, { passive: false });
      }
    });
  }
  
  // Call this after building the tree
  const originalBuildFamilyTree = buildFamilyTree;
  buildFamilyTree = function() {
    originalBuildFamilyTree.apply(this, arguments);
    // Add slight delay to ensure DOM is updated
    setTimeout(updateNodeEventListeners, 100);
  };
}

    // Mouse event handlers
    function handleMouseDown(e) {
      // Don't start pan if clicking directly on a node
      if (e.target.closest('.node')) return;

      isPanning = true;
      startX = e.clientX;
      startY = e.clientY;
      lastScrollLeft = treeContainer.scrollLeft;
      lastScrollTop = treeContainer.scrollTop;
      e.preventDefault();
    }

    function handleMouseMove(e) {
      if (!isPanning) return;

      const dx = e.clientX - startX;
      const dy = e.clientY - startY;

      treeContainer.scrollLeft = lastScrollLeft - dx;
      treeContainer.scrollTop = lastScrollTop - dy;
      e.preventDefault();
    }

    function handleMouseUp(e) {
      isPanning = false;
    }

    // Touch event handlers - completely refactored for stability
    
function handleTouchStart(e) {
  e.preventDefault();
  
  // Clear any ongoing timers
  if (longPressTimer) {
    clearTimeout(longPressTimer);
  }

  // Record time and movement state
  touchStartTime = Date.now();
  hasMoved = false;

  // Only reset active pointers if we're starting a new gesture
  if (e.touches.length <= 1) {
    activePointers = [];
  }

  // Record pointer information
  for (let i = 0; i < e.changedTouches.length; i++) {
    const touch = e.changedTouches[i];
    // Check if this touch starts on a node
    const nodeElement = touch.target.closest('.node');
    const touchOnNode = nodeElement !== null;
    
    // If this is the first touch and it's on a node, record that fact
    if (activePointers.length === 0 && touchOnNode) {
      touchStartedOnNode = true;
    }
    
    // Track this touch point
    activePointers.push({
      id: touch.identifier,
      startX: touch.clientX,
      startY: touch.clientY,
      currentX: touch.clientX,
      currentY: touch.clientY,
      touchedNode: touchOnNode,
      nodeId: touchOnNode ? nodeElement.dataset.id : null
    });
  }

  // Two finger gesture - prepare for zooming
  if (activePointers.length === 2) {
    isPanning = false;
    isTouchZooming = true;
    initialScale = scale;
    initialDistance = getDistance(
      activePointers[0].currentX, activePointers[0].currentY,
      activePointers[1].currentX, activePointers[1].currentY
    );

    // Calculate pinch center
    lastPinchCenter = {
      x: (activePointers[0].currentX + activePointers[1].currentX) / 2,
      y: (activePointers[0].currentY + activePointers[1].currentY) / 2
    };
    
    // Store starting scroll position
    zoomStartScrollLeft = treeContainer.scrollLeft;
    zoomStartScrollTop = treeContainer.scrollTop;
  } 
  // Single touch - prepare for either panning or node interaction
  else if (activePointers.length === 1) {
    isPanning = true; // We'll assume panning until we confirm it's a tap
    isTouchZooming = false;
    startX = activePointers[0].startX;
    startY = activePointers[0].startY;
    lastScrollLeft = treeContainer.scrollLeft;
    lastScrollTop = treeContainer.scrollTop;
    
    // If touch is on a node, setup a long press timer for setting root
    if (activePointers[0].touchedNode) {
      const nodeId = activePointers[0].nodeId;
      longPressTimer = setTimeout(function() {
        if (!hasMoved && nodeId) {
          rootNodeId = parseInt(nodeId);
          buildFamilyTree();
          
          // Show visual feedback
          if (window.Flutter) {
            Flutter.postMessage(JSON.stringify({
              type: 'debug',
              message: 'Set new root node: ' + nodeId
            }));
          }
        }
      }, 800);
    }
  }
}

function handleTouchMove(e) {
  e.preventDefault();
  
  // Cancel long press timer on move
  if (longPressTimer) {
    clearTimeout(longPressTimer);
    longPressTimer = null;
  }
  
  // Update active pointers with current positions
  for (let i = 0; i < e.changedTouches.length; i++) {
    const touch = e.changedTouches[i];
    const pointerIndex = activePointers.findIndex(p => p.id === touch.identifier);
    
    if (pointerIndex !== -1) {
      const pointer = activePointers[pointerIndex];
      
      // Calculate absolute movement distance from start
      const totalDeltaX = touch.clientX - pointer.startX;
      const totalDeltaY = touch.clientY - pointer.startY;
      const totalDelta = Math.sqrt(totalDeltaX * totalDeltaX + totalDeltaY * totalDeltaY);
      
      // Mark as moved if movement exceeds threshold
      if (totalDelta > dragThreshold) {
        hasMoved = true;
      }
      
      // Update current position
      pointer.currentX = touch.clientX;
      pointer.currentY = touch.clientY;
    }
  }

  // Handle pinch zoom with two fingers
  if (activePointers.length === 2 && isTouchZooming) {
    performPinchZoom();
  }
  // Handle panning with one finger (even if started on a node)
  else if (activePointers.length === 1 && isPanning && hasMoved) {
    const dx = activePointers[0].currentX - activePointers[0].startX;
    const dy = activePointers[0].currentY - activePointers[0].startY;

    treeContainer.scrollLeft = lastScrollLeft - dx;
    treeContainer.scrollTop = lastScrollTop - dy;
  }
}

// Separated pinch zoom logic for better maintainability
function performPinchZoom() {
  if (activePointers.length !== 2) return;
  
  const currentDistance = getDistance(
    activePointers[0].currentX, activePointers[0].currentY,
    activePointers[1].currentX, activePointers[1].currentY
  );

  if (initialDistance <= 0) return;
  
  // Calculate pinch center in viewport coordinates
  const centerX = (activePointers[0].currentX + activePointers[1].currentX) / 2;
  const centerY = (activePointers[0].currentY + activePointers[1].currentY) / 2;
  
  // Get container dimensions and bounds
  const containerRect = treeContainer.getBoundingClientRect();
  
  // Calculate zoom point in content coordinates (pre-zoom)
  const contentX = (zoomStartScrollLeft + centerX - containerRect.left) / initialScale;
  const contentY = (zoomStartScrollTop + centerY - containerRect.top) / initialScale;
  
  // Calculate scale ratio with dampening for smoother zooming
  const scaleRatio = currentDistance / initialDistance;
  const dampening = 0.6; // Dampening factor - lower = smoother but less responsive
  const dampendScaleRatio = 1.0 + ((scaleRatio - 1.0) * dampening);
  
  // Calculate new scale with limits
  let newScale = initialScale * dampendScaleRatio;
  newScale = Math.min(Math.max(0.1, newScale), 5.0);
  
  // Apply new scale
  scale = newScale;
  updateScale();
  updateScaleInfo();
  
  // Calculate new scroll position to keep the same content point under the pinch center
  const newScrollLeft = contentX * scale - (centerX - containerRect.left);
  const newScrollTop = contentY * scale - (centerY - containerRect.top);
  
  // Update scroll position
  treeContainer.scrollLeft = newScrollLeft;
  treeContainer.scrollTop = newScrollTop;
}

function handleTouchEnd(e) {
  e.preventDefault();

  // Clear long press timer
  if (longPressTimer) {
    clearTimeout(longPressTimer);
    longPressTimer = null;
  }

  // Find the touches that are ending
  const endingTouches = [];
  for (let i = 0; i < e.changedTouches.length; i++) {
    const touch = e.changedTouches[i];
    const pointerIndex = activePointers.findIndex(p => p.id === touch.identifier);

    if (pointerIndex !== -1) {
      endingTouches.push({
        touch: touch,
        pointer: activePointers[pointerIndex]
      });
      activePointers.splice(pointerIndex, 1);
    }
  }

  // Handle tap detection for node clicks
  const touchDuration = Date.now() - touchStartTime;
  if (!hasMoved && touchDuration < 250) {
    // Find if we tapped on a node
    for (const endingTouch of endingTouches) {
      if (endingTouch.pointer.touchedNode) {
        const nodeId = endingTouch.pointer.nodeId;
        if (nodeId) {
          debugLog('Node tapped:', nodeId);
          if (window.Flutter) {
            Flutter.postMessage(JSON.stringify({
              type: 'nodeClick',
              id: nodeId
            }));
          }
        }
      }
    }
  }

  // Reset touch states
  if (activePointers.length === 0) {
    isPanning = false;
    isTouchZooming = false;
    initialDistance = 0;
    touchStartedOnNode = false;
  }
  // If we still have one pointer, switch to panning mode
  else if (activePointers.length === 1) {
    isTouchZooming = false;
    isPanning = true;
    // Reset start position for continued panning
    activePointers[0].startX = activePointers[0].currentX;
    activePointers[0].startY = activePointers[0].currentY;
    lastScrollLeft = treeContainer.scrollLeft;
    lastScrollTop = treeContainer.scrollTop;
  }
}

    // Calculate distance between two points
    function getDistance(x1, y1, x2, y2) {
      return Math.sqrt(Math.pow(x2 - x1, 2) + Math.pow(y2 - y1, 2));
    }

    // Handle mouse wheel for zoom
    function handleWheel(e) {
      e.preventDefault();

      // Determine the zoom direction
      const delta = e.deltaY < 0 ? 1.1 : 0.9;

      // Get position relative to viewport
      const rect = treeContainer.getBoundingClientRect();
      const mouseX = e.clientX - rect.left;
      const mouseY = e.clientY - rect.top;

      // Get scroll position before zoom
      const scrollX = treeContainer.scrollLeft;
      const scrollY = treeContainer.scrollTop;

      // Calculate content position under mouse
      const contentX = (scrollX + mouseX) / scale;
      const contentY = (scrollY + mouseY) / scale;

      // Calculate new scale with limits
      const newScale = Math.max(0.1, Math.min(5.0, scale * delta));

      // Update scale
      const scaleChange = newScale / scale;
      scale = newScale;
      updateScale();
      updateScaleInfo();

      // Calculate new scroll position to keep point under mouse
      treeContainer.scrollLeft = contentX * scale - mouseX;
      treeContainer.scrollTop = contentY * scale - mouseY;
    }

    // Update scale info display
    function updateScaleInfo() {
      scaleInfo.style.display = 'block';
      scaleInfo.innerText = "Zoom: " + Math.round(scale * 100) + "%";


      // Hide after 2 seconds
      setTimeout(() => {
        scaleInfo.style.display = 'none';
      }, 2000);
    }

    // Update scale transform
    function updateScale() {
      treeContent.style.transform = "scale(" + scale + ")";
    }

    // Log messages to console and Flutter
    function log(message, type = 'debug') {
      console.log(message);
      if (window.Flutter) {
        Flutter.postMessage(JSON.stringify({
          type: type,
          message: message
        }));
      }
    }

    // Handle errors
    function handleError(error) {
      console.error('Error:', error);
      if (window.Flutter) {
        Flutter.postMessage(JSON.stringify({
          type: 'error',
          message: 'Error: ' + (error.message || error)
        }));
      }
    }

    // Initialize family tree with data
    function initializeFamilyTree(dataStr) {
      try {
        showLoading(true);

        familyData = JSON.parse(dataStr);

        if (!familyData || !familyData.nodes || familyData.nodes.length === 0) {
          showEmptyState('No family members found. Add your first family member to begin.');
          return;
        }

        rootNodeId = familyData.rootId;

        // Create node data lookup map for quick access
        familyData.nodes.forEach(node => {
          nodeDataMap[node.id] = node;
        });

        // Set up tree structure
        initializeTree();

        // Build and render the tree
        setTimeout(() => {
          buildFamilyTree();
          showLoading(false);

          if (window.Flutter) {
            Flutter.postMessage(JSON.stringify({
              type: 'ready'
            }));
          }
        }, 100); // Small delay to ensure UI updates
      } catch (error) {
        handleError(error);
        showEmptyState('Error loading family tree: ' + error.message);
        showLoading(false);
      }
    }

    function showLoading(show) {
      loadingIndicator.style.display = show ? 'flex' : 'none';
    }

    // Show empty state
    function showEmptyState(customMessage) {
      var message = customMessage || 'Your family tree is empty. Add family members to get started.';

      treeContent.innerHTML =
        '<div class="empty-state">' +
        '<div class="icon">👪</div>' +
        '<h2>No Family Members Yet</h2>' +
        '<p>' + message + '</p>' +
        '</div>';

      showLoading(false);

      if (window.Flutter) {
        Flutter.postMessage(JSON.stringify({
          type: 'ready'
        }));
      }
    }

    // Calculate spacing based on node density
    function calculateAdaptiveSpacing() {
      // Get number of nodes in the tree
      const nodeCount = Object.keys(nodeDataMap).length;

      // Calculate density factor (more nodes = more spacing)
      let densityFactor = 1.0;

      if (nodeCount > 50) {
        densityFactor = 1.5;
      } else if (nodeCount > 30) {
        densityFactor = 1.3;
      } else if (nodeCount > 15) {
        densityFactor = 1.2;
      } else if (nodeCount > 8) {
        densityFactor = 1.1;
      }

      // Apply density factor to base spacing values
      LEVEL_VERTICAL_SPACING = BASE_LEVEL_VERTICAL_SPACING * densityFactor;
      SIBLING_SPACING = BASE_SIBLING_SPACING * densityFactor;
      SPOUSE_SPACING = BASE_SPOUSE_SPACING * densityFactor;
      CHILD_SPACING = BASE_CHILD_SPACING * densityFactor;
    }

    // Build the family tree
    function buildFamilyTree() {
      // Clear container
      treeContent.innerHTML = '';

      // Reset all tracking structures
      Object.keys(nodeElements).forEach(key => delete nodeElements[key]);
      Object.keys(nodePositions).forEach(key => delete nodePositions[key]);
      Object.keys(nodeRelationships).forEach(key => delete nodeRelationships[key]);
      Object.keys(levelHeights).forEach(key => delete levelHeights[key]);
      Object.keys(nodeLevels).forEach(key => delete nodeLevels[key]);
      Object.keys(nodeSubtrees).forEach(key => delete nodeSubtrees[key]);
      Object.keys(levelNodes).forEach(key => delete levelNodes[key]);
      Object.keys(familyGroups).forEach(key => delete familyGroups[key]);

      processedNodes.clear();

      // Calculate adaptive spacing based on node density
      calculateAdaptiveSpacing();

      // Process relationships from links and node data
      processRelationships();

      // Infer additional relationships to ensure consistency
      inferRelationships();

      // Assign generation levels to all nodes
      assignGenerationLevels();

      // Layout the tree starting from root with wider spacing
      layoutNodesFromRoot();

      // Draw connections between nodes
      drawConnections();

      // Center on root node with a slight delay for rendering
      setTimeout(() => {
        centerOnNode(rootNodeId);
      }, 100);
    }
    
    function processRelationships() {
  // Create basic relationship structure for all nodes
  familyData.nodes.forEach(node => {
    nodeRelationships[node.id] = {
      parents: [],
      children: [],
      spouses: [],
      siblings: []
    };

    // Initialize from node data if available
    if (node.data) {
      if (node.data.parents && Array.isArray(node.data.parents)) {
        nodeRelationships[node.id].parents = [...node.data.parents];
      }
      if (node.data.children && Array.isArray(node.data.children)) {
        nodeRelationships[node.id].children = [...node.data.children];
      }
      if (node.data.spouses && Array.isArray(node.data.spouses)) {
        nodeRelationships[node.id].spouses = [...node.data.spouses];
      }
      if (node.data.siblings && Array.isArray(node.data.siblings)) {
        nodeRelationships[node.id].siblings = [...node.data.siblings];
      }
    }
  });

  // Process relationships from links with additional validation
  familyData.links.forEach(link => {
    const sourceId = parseInt(link.source);
    const targetId = parseInt(link.target);

    // Skip if either node doesn't exist
    if (!nodeDataMap[sourceId] || !nodeDataMap[targetId]) return;

    if (link.type === 'parent-child') {
      // Add parent-child relationship
      if (!nodeRelationships[sourceId].children.includes(targetId)) {
        nodeRelationships[sourceId].children.push(targetId);
      }
      if (!nodeRelationships[targetId].parents.includes(sourceId)) {
        nodeRelationships[targetId].parents.push(sourceId);
      }
      
      // Critical: Ensure child is NOT marked as sibling of parent
      const siblingIndex = nodeRelationships[sourceId].siblings.indexOf(targetId);
      if (siblingIndex !== -1) {
        nodeRelationships[sourceId].siblings.splice(siblingIndex, 1);
      }
      
      const parentSiblingIndex = nodeRelationships[targetId].siblings.indexOf(sourceId);
      if (parentSiblingIndex !== -1) {
        nodeRelationships[targetId].siblings.splice(parentSiblingIndex, 1);
      }
    } else if (link.type === 'marriage') {
      // Add spouse relationship (bidirectional)
      if (!nodeRelationships[sourceId].spouses.includes(targetId)) {
        nodeRelationships[sourceId].spouses.push(targetId);
      }
      if (!nodeRelationships[targetId].spouses.includes(sourceId)) {
        nodeRelationships[targetId].spouses.push(sourceId);
      }
      
      // Critical: Ensure spouse is NOT marked as sibling
      const siblingIndex = nodeRelationships[sourceId].siblings.indexOf(targetId);
      if (siblingIndex !== -1) {
        nodeRelationships[sourceId].siblings.splice(siblingIndex, 1);
      }
      
      const spouseSiblingIndex = nodeRelationships[targetId].siblings.indexOf(sourceId);
      if (spouseSiblingIndex !== -1) {
        nodeRelationships[targetId].siblings.splice(spouseSiblingIndex, 1);
      }
    } else if (link.type === 'sibling') {
      // Add sibling relationship (bidirectional)
      if (!nodeRelationships[sourceId].siblings.includes(targetId)) {
        nodeRelationships[sourceId].siblings.push(targetId);
      }
      if (!nodeRelationships[targetId].siblings.includes(sourceId)) {
        nodeRelationships[targetId].siblings.push(sourceId);
      }
      
      // Critical: Ensure sibling is NOT marked as spouse or child/parent
      const spouseIndex = nodeRelationships[sourceId].spouses.indexOf(targetId);
      if (spouseIndex !== -1) {
        nodeRelationships[sourceId].spouses.splice(spouseIndex, 1);
      }
      
      const childIndex = nodeRelationships[sourceId].children.indexOf(targetId);
      if (childIndex !== -1) {
        nodeRelationships[sourceId].children.splice(childIndex, 1);
      }
      
      const parentIndex = nodeRelationships[sourceId].parents.indexOf(targetId);
      if (parentIndex !== -1) {
        nodeRelationships[sourceId].parents.splice(parentIndex, 1);
      }
    }
  });
}
    

    // Infer additional relationships for consistency
    function inferRelationships() {
      // Track changes to avoid infinite loops
      let changed = true;
      while (changed) {
        changed = false;

        // Infer parent relationships from spouses
        Object.keys(nodeRelationships).forEach(nodeId => {
          nodeId = parseInt(nodeId);
          const rels = nodeRelationships[nodeId];

          // For each child, ensure spouse is also a parent
          rels.children.forEach(childId => {
            const childRels = nodeRelationships[childId];
            if (!childRels) return;

            // Check each spouse
            rels.spouses.forEach(spouseId => {
              const spouseRels = nodeRelationships[spouseId];
              if (!spouseRels) return;

              // Add parent-child relationship if missing
              if (!spouseRels.children.includes(childId)) {
                spouseRels.children.push(childId);
                changed = true;
              }

              if (!childRels.parents.includes(spouseId)) {
                childRels.parents.push(spouseId);
                changed = true;
              }
            });
          });
        });

        // Infer sibling relationships from common parents
        Object.keys(nodeRelationships).forEach(nodeId => {
          nodeId = parseInt(nodeId);
          const rels = nodeRelationships[nodeId];

          // Get all parents
          const parents = [...rels.parents];

          parents.forEach(parentId => {
            const parentRels = nodeRelationships[parentId];
            if (!parentRels) return;

            // Get all other children of this parent
            parentRels.children.forEach(siblingId => {
              if (siblingId === nodeId) return; // Skip self

              // Add sibling relationship if missing
              if (!rels.siblings.includes(siblingId)) {
                rels.siblings.push(siblingId);
                changed = true;
              }

              // Ensure bidirectional relationship
              const siblingRels = nodeRelationships[siblingId];
              if (siblingRels && !siblingRels.siblings.includes(nodeId)) {
                siblingRels.siblings.push(nodeId);
                changed = true;
              }
            });
          });
        });

        // Connect siblings to both parents - the key fix for root siblings
        Object.keys(nodeRelationships).forEach(nodeId => {
          nodeId = parseInt(nodeId);
          const rels = nodeRelationships[nodeId];

          // For each sibling, check all parents
          rels.siblings.forEach(siblingId => {
            const siblingRels = nodeRelationships[siblingId];
            if (!siblingRels) return;

            // Get all parents from both sides
            const allParents = new Set([...rels.parents, ...siblingRels.parents]);

            // Ensure both share all parents
            allParents.forEach(parentId => {
              const parentRels = nodeRelationships[parentId];
              if (!parentRels) return;

              // Add parent-child relationship if missing for node
              if (!rels.parents.includes(parentId)) {
                rels.parents.push(parentId);
                changed = true;
              }

              // Add child to parent if missing
              if (!parentRels.children.includes(parseInt(nodeId))) {
                parentRels.children.push(parseInt(nodeId));
                changed = true;
              }

              // Add parent-child relationship if missing for sibling
              if (!siblingRels.parents.includes(parentId)) {
                siblingRels.parents.push(parentId);
                changed = true;
              }

              // Add sibling to parent if missing
              if (!parentRels.children.includes(parseInt(siblingId))) {
                parentRels.children.push(parseInt(siblingId));
                changed = true;
              }
            });
          });
        });
      }
    }

    // Assign generation levels to all nodes
    function assignGenerationLevels() {
      // Start with the root node at level 0
      nodeLevels[rootNodeId] = 0;

      // Set up queue for breadth-first traversal
      const queue = [{ id: rootNodeId, level: 0 }];
      const visited = new Set([rootNodeId]);

      // Process all connected nodes
      while (queue.length > 0) {
        const { id, level } = queue.shift();
        const rels = nodeRelationships[id];

        if (!rels) continue;

        // Add to level tracking
        if (!levelNodes[level]) {
          levelNodes[level] = [];
        }
        levelNodes[level].push(id);

        // Process parents (level - 1)
        rels.parents.forEach(parentId => {
          if (!visited.has(parentId)) {
            nodeLevels[parentId] = level - 1;
            visited.add(parentId);
            queue.push({ id: parentId, level: level - 1 });
          }
        });

        // Process spouses (same level)
        rels.spouses.forEach(spouseId => {
          if (!visited.has(spouseId)) {
            nodeLevels[spouseId] = level;
            visited.add(spouseId);
            queue.push({ id: spouseId, level });
          }
        });

        // Process siblings (same level)
        rels.siblings.forEach(siblingId => {
          if (!visited.has(siblingId)) {
            nodeLevels[siblingId] = level;
            visited.add(siblingId);
            queue.push({ id: siblingId, level });
          }
        });

        // Process children (level + 1) - ensure they're always one level down
        rels.children.forEach(childId => {
          // Always set children one level below parent, regardless of previous assignments
          nodeLevels[childId] = level + 1;

          // Only add to queue if not already visited
          if (!visited.has(childId)) {
            visited.add(childId);
            queue.push({ id: childId, level: level + 1 });
          }
        });
      }

      // Find min and max levels to normalize
      const levels = Object.values(nodeLevels);
      const minLevel = Math.min(...levels);
      const maxLevel = Math.max(...levels);

      // Calculate vertical positions for each level
      for (let level = minLevel; level <= maxLevel; level++) {
        // Position levels evenly with LEVEL_VERTICAL_SPACING between them
        levelHeights[level] = contentMidpointY + (level - Math.floor((minLevel + maxLevel) / 2)) * LEVEL_VERTICAL_SPACING;
      }
    }

    // Layout nodes starting from the root
    function layoutNodesFromRoot() {
      // Position the root node at the center
      const rootX = contentMidpointX - NODE_WIDTH / 2;
      const rootY = levelHeights[nodeLevels[rootNodeId]];

      // Create the root node
      createNodeElement(rootNodeId, rootX, rootY);

      // Track used horizontal space per level to avoid overlaps
      const horizontalSpaceByLevel = {};

      // First layout spouse nodes near the root
      layoutSpouses(rootNodeId, horizontalSpaceByLevel);

      // Then layout sibling nodes
      layoutSiblings(rootNodeId, horizontalSpaceByLevel);

      // Layout parent nodes
      layoutParents(rootNodeId, horizontalSpaceByLevel);

      // Finally layout children and their descendants
      layoutDescendants(rootNodeId, horizontalSpaceByLevel);
    }

    // Layout spouses of a node with reduced spacing
    function layoutSpouses(nodeId, horizontalSpaceByLevel) {
  if (!nodePositions[nodeId]) return;

  const rels = nodeRelationships[nodeId];
  if (!rels || !rels.spouses || rels.spouses.length === 0) return;

  const level = nodeLevels[nodeId];
  const nodePos = nodePositions[nodeId];

  // Initialize level tracking if needed
  if (!horizontalSpaceByLevel[level]) {
    horizontalSpaceByLevel[level] = [];
  }

  // Add current node position to used space
  horizontalSpaceByLevel[level].push({
    start: nodePos.x,
    end: nodePos.x + NODE_WIDTH,
    id: nodeId
  });

  // Determine placement direction based on position relative to root
  let placementDirection = "right"; // Default direction
  
  if (nodePositions[rootNodeId]) {
    // If node is to the left of the root, place spouses on the left
    if (nodePos.x < nodePositions[rootNodeId].x) {
      placementDirection = "left";
    }
  }
  
  // Get unpositioned spouses while maintaining original order
  const unpositionedSpouses = rels.spouses.filter(id => !nodePositions[id]);
  
  if (unpositionedSpouses.length === 0) return;
  
  // Always start positioning from the current node
  let lastPositionedNodeId = nodeId;
  let lastPositionedNodePos = nodePos;
  
  // Position spouses in their original sequence
  if (placementDirection === "left") {
    // Position spouses to the left
    let nextX = lastPositionedNodePos.x - NODE_WIDTH - SPOUSE_SPACING + 10;
    
    // Reverse the array to maintain proper sequence when going left
    unpositionedSpouses.reverse().forEach(spouseId => {
      // Check for overlaps
      while (isPositionOverlapping(nextX, NODE_WIDTH, horizontalSpaceByLevel[level])) {
        nextX -= NODE_WIDTH + (SPOUSE_SPACING / 2);
      }
      
      // Position the spouse
      createNodeElement(spouseId, nextX, nodePos.y);
      
      // Add to used space
      horizontalSpaceByLevel[level].push({
        start: nextX,
        end: nextX + NODE_WIDTH,
        id: spouseId
      });
      
      // Update last positioned node for chain
      lastPositionedNodeId = spouseId;
      lastPositionedNodePos = nodePositions[spouseId];
      
      // Move left for next spouse
      nextX = lastPositionedNodePos.x - NODE_WIDTH - SPOUSE_SPACING + 10;
    });
  } else {
    // Position spouses to the right in sequence
    let nextX = lastPositionedNodePos.x + NODE_WIDTH + SPOUSE_SPACING - 10;
    
    unpositionedSpouses.forEach(spouseId => {
      // Check for overlaps
      while (isPositionOverlapping(nextX, NODE_WIDTH, horizontalSpaceByLevel[level])) {
        nextX += NODE_WIDTH + (SPOUSE_SPACING / 2);
      }
      
      // Position the spouse
      createNodeElement(spouseId, nextX, nodePos.y);
      
      // Add to used space
      horizontalSpaceByLevel[level].push({
        start: nextX,
        end: nextX + NODE_WIDTH,
        id: spouseId
      });
      
      // Update last positioned node for chain
      lastPositionedNodeId = spouseId;
      lastPositionedNodePos = nodePositions[spouseId];
      
      // Move right for next spouse
      nextX = lastPositionedNodePos.x + NODE_WIDTH + SPOUSE_SPACING - 10;
    });
  }
}

  function layoutSiblings(nodeId, horizontalSpaceByLevel) {
  if (!nodePositions[nodeId]) return;

  const rels = nodeRelationships[nodeId];
  if (!rels || !rels.siblings || rels.siblings.length === 0) return;

  const level = nodeLevels[nodeId];
  const nodePos = nodePositions[nodeId];

  // Initialize level tracking if needed
  if (!horizontalSpaceByLevel[level]) {
    horizontalSpaceByLevel[level] = [];
  }

  // Process siblings to the left and right
  const unpositionedSiblings = rels.siblings.filter(id => !nodePositions[id]);

  if (unpositionedSiblings.length === 0) return;

  // Sort siblings by their IDs to ensure consistent layout
  unpositionedSiblings.sort((a, b) => a - b);

  // Special handling for root node siblings
  if (nodeId === rootNodeId) {
    // Initialize positions for alternating placement
    let leftX = nodePos.x - SIBLING_SPACING - NODE_WIDTH;
    let rightX = nodePos.x + NODE_WIDTH + SIBLING_SPACING;
    
    // Track siblings added to each side
    let leftSiblings = [];
    let rightSiblings = [];
    
    // Place siblings in alternating pattern: left, right, far-left, far-right, etc.
    for (let i = 0; i < unpositionedSiblings.length; i++) {
      const siblingId = unpositionedSiblings[i];
      
      // Skip if already positioned (e.g., as spouse)
      if (nodePositions[siblingId]) continue;
      
      if (i % 2 === 0) {
        // Even indices go to the left side (0th, 2nd, 4th, etc.)
        // Find position to the left of previous left sibling or the current node
        while (isPositionOverlapping(leftX, NODE_WIDTH, horizontalSpaceByLevel[level])) {
          leftX -= (NODE_WIDTH + (SIBLING_SPACING / 2));
        }
        
        // Position the sibling
        createNodeElement(siblingId, leftX, nodePos.y);
        
        // Add to used space
        horizontalSpaceByLevel[level].push({
          start: leftX,
          end: leftX + NODE_WIDTH,
          id: siblingId
        });
        
        // Track this sibling for recursive child layout
        leftSiblings.push(siblingId);
        
        // Update leftX for next left sibling
        leftX -= (NODE_WIDTH + SIBLING_SPACING);
      } else {
        // Odd indices go to the right side (1st, 3rd, 5th, etc.)
        // Find position to the right of previous right sibling or the current node
        while (isPositionOverlapping(rightX, NODE_WIDTH, horizontalSpaceByLevel[level])) {
          rightX += (NODE_WIDTH + (SIBLING_SPACING / 2));
        }
        
        // Position the sibling
        createNodeElement(siblingId, rightX, nodePos.y);
        
        // Add to used space
        horizontalSpaceByLevel[level].push({
          start: rightX,
          end: rightX + NODE_WIDTH,
          id: siblingId
        });
        
        // Track this sibling for recursive child layout
        rightSiblings.push(siblingId);
        
        // Update rightX for next right sibling
        rightX += (NODE_WIDTH + SIBLING_SPACING);
      }
      
      // Process this sibling's spouses immediately after positioning the sibling
      layoutSpouses(siblingId, horizontalSpaceByLevel);
    }
    
    // After positioning all siblings, now recursively position their children
    // Process in reverse order for left siblings to avoid overlap
    leftSiblings.reverse().forEach(siblingId => {
      layoutDescendants(siblingId, horizontalSpaceByLevel);
    });
    
    // Process right siblings normally
    rightSiblings.forEach(siblingId => {
      layoutDescendants(siblingId, horizontalSpaceByLevel);
    });
  } else {
    // Non-root node sibling handling - THIS IS THE KEY PART FOR UNCLES
    // We need to position siblings of parent nodes (uncles) correctly
    
    // Determine placement direction based on node's position
    const isLeftOfRoot = rootNodeId && nodePositions[rootNodeId] && 
                        nodePos.x < nodePositions[rootNodeId].x;
    
    // Default to placing siblings to the right unless explicitly on left side
    const placementDirection = isLeftOfRoot ? "left" : "right";
    
    if (placementDirection === "left") {
      // Position siblings to the left
      let nextX = nodePos.x - NODE_WIDTH - SIBLING_SPACING;
      
      for (const siblingId of unpositionedSiblings) {
        // Skip if already positioned
        if (nodePositions[siblingId]) continue;
        
        // Find non-overlapping position
        while (isPositionOverlapping(nextX, NODE_WIDTH, horizontalSpaceByLevel[level])) {
          nextX -= NODE_WIDTH + SIBLING_SPACING/2;
        }
        
        // Position the sibling
        createNodeElement(siblingId, nextX, nodePos.y);
        
        // Add to used space
        horizontalSpaceByLevel[level].push({
          start: nextX,
          end: nextX + NODE_WIDTH,
          id: siblingId
        });
        
        // Process this sibling's relationships immediately
        layoutSpouses(siblingId, horizontalSpaceByLevel);
        layoutDescendants(siblingId, horizontalSpaceByLevel);
        
        // Move left for next sibling
        nextX -= NODE_WIDTH + SIBLING_SPACING;
      }
    } else {
      // Position siblings to the right
      let nextX = nodePos.x + NODE_WIDTH + SIBLING_SPACING;
      
      for (const siblingId of unpositionedSiblings) {
        // Skip if already positioned
        if (nodePositions[siblingId]) continue;
        
        // Find non-overlapping position
        while (isPositionOverlapping(nextX, NODE_WIDTH, horizontalSpaceByLevel[level])) {
          nextX += NODE_WIDTH + SIBLING_SPACING/2;
        }
        
        // Position the sibling
        createNodeElement(siblingId, nextX, nodePos.y);
        
        // Add to used space
        horizontalSpaceByLevel[level].push({
          start: nextX,
          end: nextX + NODE_WIDTH,
          id: siblingId
        });
        
        // Process this sibling's relationships immediately
        layoutSpouses(siblingId, horizontalSpaceByLevel);
        layoutDescendants(siblingId, horizontalSpaceByLevel);
        
        // Move right for next sibling
        nextX += NODE_WIDTH + SIBLING_SPACING;
      }
    }
  }
}

    // Handle spouse placement for siblings based on direction
    function layoutSpousesForSibling(siblingId, horizontalSpaceByLevel, direction) {
      if (!nodePositions[siblingId]) return;

      const rels = nodeRelationships[siblingId];
      if (!rels || !rels.spouses || rels.spouses.length === 0) return;

      const level = nodeLevels[siblingId];
      const siblingPos = nodePositions[siblingId];

      // Initialize level tracking if needed
      if (!horizontalSpaceByLevel[level]) {
        horizontalSpaceByLevel[level] = [];
      }

      // Add current node position to used space if not already added
      const spaceIndex = horizontalSpaceByLevel[level].findIndex(space => space.id === siblingId);
      if (spaceIndex === -1) {
        horizontalSpaceByLevel[level].push({
          start: siblingPos.x,
          end: siblingPos.x + NODE_WIDTH,
          id: siblingId
        });
      }

      // Position spouses based on direction
      let spouseX;

      if (direction === "left") {
        // Position spouses to the left of the sibling
        spouseX = siblingPos.x - NODE_WIDTH - SPOUSE_SPACING + 10;

        for (let i = rels.spouses.length - 1; i >= 0; i--) {
          const spouseId = rels.spouses[i];
          if (nodePositions[spouseId]) continue; // Skip if already positioned

          // Check if this position overlaps
          while (isPositionOverlapping(spouseX, NODE_WIDTH, horizontalSpaceByLevel[level])) {
            // Increase spacing if overlap detected
            spouseX -= (NODE_WIDTH + (SPOUSE_SPACING / 2));
          }

          // Position the spouse
          createNodeElement(spouseId, spouseX, siblingPos.y);

          // Add to used space
          horizontalSpaceByLevel[level].push({
            start: spouseX,
            end: spouseX + NODE_WIDTH,
            id: spouseId
          });

          // Move left for next spouse
          spouseX -= (NODE_WIDTH + SPOUSE_SPACING);
        }
      } else {
        // Position spouses to the right of the sibling
        spouseX = siblingPos.x + NODE_WIDTH + SPOUSE_SPACING - 10;

        for (let i = 0; i < rels.spouses.length; i++) {
          const spouseId = rels.spouses[i];
          if (nodePositions[spouseId]) continue; // Skip if already positioned

          // Check if this position overlaps
          while (isPositionOverlapping(spouseX, NODE_WIDTH, horizontalSpaceByLevel[level])) {
            // Increase spacing if overlap detected
            spouseX += (NODE_WIDTH + (SPOUSE_SPACING / 2));
          }

          // Position the spouse
          createNodeElement(spouseId, spouseX, siblingPos.y);

          // Add to used space
          horizontalSpaceByLevel[level].push({
            start: spouseX,
            end: spouseX + NODE_WIDTH,
            id: spouseId
          });

          // Move right for next spouse
          spouseX += (NODE_WIDTH + SPOUSE_SPACING);
        }
      }
    }

    // Layout parent nodes with adaptive spacing - enhanced for root siblings
    function layoutParents(nodeId, horizontalSpaceByLevel) {
      if (!nodePositions[nodeId]) return;

      const rels = nodeRelationships[nodeId];
      if (!rels || !rels.parents || rels.parents.length === 0) return;

      const nodePos = nodePositions[nodeId];
      const level = nodeLevels[nodeId] - 1; // Parents are one level up

      // Initialize level tracking if needed
      if (!horizontalSpaceByLevel[level]) {
        horizontalSpaceByLevel[level] = [];
      }

      // Identify unpositioned parents
      const parents = rels.parents.filter(id => !nodePositions[id]);
      if (parents.length === 0) return;

      // Get all siblings of this node - important for parent positioning
      const siblings = rels.siblings || [];
      const positionedSiblings = siblings.filter(id => nodePositions[id]);

      // Calculate the extended range that includes siblings
      let leftmostX = nodePos.x;
      let rightmostX = nodePos.x + NODE_WIDTH;

      // Include positioned siblings in the range calculation
      positionedSiblings.forEach(sibId => {
        const sibPos = nodePositions[sibId];
        if (sibPos) {
          leftmostX = Math.min(leftmostX, sibPos.x);
          rightmostX = Math.max(rightmostX, sibPos.x + NODE_WIDTH);
        }
      });

      // Center point for positioning parents
      const centerX = leftmostX + (rightmostX - leftmostX) / 2;
      const parentY = levelHeights[level];

      // For a single parent, place above the center of the range
      if (parents.length === 1) {
        const parentId = parents[0];
        const parentX = centerX - NODE_WIDTH / 2;

        // Check for overlaps
        let finalX = findNonOverlappingPosition(parentX, NODE_WIDTH, horizontalSpaceByLevel[level]);

        // Position the parent
        createNodeElement(parentId, finalX, parentY);

        // Add to used space
        horizontalSpaceByLevel[level].push({
          start: finalX,
          end: finalX + NODE_WIDTH,
          id: parentId
        });

        // Handle parent's spouses
        layoutSpouses(parentId, horizontalSpaceByLevel);

        // Layout parent's siblings
        layoutSiblings(parentId, horizontalSpaceByLevel);

        // Layout parent's parents recursively
        layoutParents(parentId, horizontalSpaceByLevel);
      }
      // For multiple parents, distribute across the center
      else {
        // Calculate total width needed
        const totalWidth = parents.length * NODE_WIDTH + (parents.length - 1) * SPOUSE_SPACING;
        let startX = centerX - totalWidth / 2;

        parents.forEach(parentId => {
          // Find non-overlapping position
          let finalX = findNonOverlappingPosition(startX, NODE_WIDTH, horizontalSpaceByLevel[level]);

          // Position the parent
          createNodeElement(parentId, finalX, parentY);

          // Add to used space
          horizontalSpaceByLevel[level].push({
            start: finalX,
            end: finalX + NODE_WIDTH,
            id: parentId
          });

          // Layout parent's spouses
          layoutSpouses(parentId, horizontalSpaceByLevel);

          // Layout parent's siblings
          layoutSiblings(parentId, horizontalSpaceByLevel);

          // Layout parent's parents recursively
          layoutParents(parentId, horizontalSpaceByLevel);

          // Move right for next parent
          startX = finalX + NODE_WIDTH + SPOUSE_SPACING;
        });
      }
    }


function layoutDescendants(nodeId, horizontalSpaceByLevel) {
  if (!nodePositions[nodeId]) return;

  const rels = nodeRelationships[nodeId];
  if (!rels || !rels.children || rels.children.length === 0) return;

  // Get spouse IDs to find shared children
  const spouseIds = rels.spouses || [];

  // Group children by whether they're shared with spouses
  const childGroups = {};

  // Initialize with all children assigned to this node
  childGroups[nodeId] = [...rels.children];

  // For each spouse that shares children, create separate groups
  spouseIds.forEach(spouseId => {
    if (!nodePositions[spouseId]) return;

    const spouseRels = nodeRelationships[spouseId];
    if (!spouseRels || !spouseRels.children) return;

    // Find shared children
    const sharedChildren = childGroups[nodeId].filter(childId =>
      spouseRels.children.includes(childId)
    );

    if (sharedChildren.length > 0) {
      // Create a parent pair group
      const pairKey = [nodeId, spouseId].sort().join('-');
      childGroups[pairKey] = sharedChildren;

      // Remove shared children from individual parent groups
      childGroups[nodeId] = childGroups[nodeId].filter(childId =>
        !sharedChildren.includes(childId)
      );
    }
  });

  // Now layout each child group
  Object.keys(childGroups).forEach(groupKey => {
    const children = childGroups[groupKey].filter(id => !nodePositions[id]);
    if (children.length === 0) return;

    // Determine parent node(s) positions
    let parentCenterX, parentPositions;

    // Key part: Get the correct center point, especially for spouse pairs
    if (groupKey.includes('-')) {
      // This is a parent pair group
      const parentIds = groupKey.split('-').map(id => parseInt(id));
      parentPositions = parentIds.map(id => nodePositions[id]).filter(Boolean);

      if (parentPositions.length === 0) return;

      // Calculate center point between parents
      const leftParent = parentPositions.reduce((left, pos) =>
        pos.x < left.x ? pos : left, parentPositions[0]
      );

      const rightParent = parentPositions.reduce((right, pos) =>
        pos.x > right.x ? pos : right, parentPositions[0]
      );

      // THIS IS THE KEY CHANGE: Calculate the true center between parent nodes
      parentCenterX = leftParent.x + (rightParent.x + NODE_WIDTH - leftParent.x) / 2;
    } else {
      // Single parent
      const parsedId = parseInt(groupKey);
      if (!nodePositions[parsedId]) return;

      parentPositions = [nodePositions[parsedId]];
      parentCenterX = parentPositions[0].x + NODE_WIDTH / 2;
    }

    // Get the first parent ID from the group key
    const firstParentId = groupKey.includes('-') ?
      parseInt(groupKey.split('-')[0]) : parseInt(groupKey);

    // Calculate child level - ALWAYS one level below the parent
    const childLevel = nodeLevels[firstParentId] + 1;
    const childY = levelHeights[childLevel];

    // Initialize level tracking if needed
    if (!horizontalSpaceByLevel[childLevel]) {
      horizontalSpaceByLevel[childLevel] = [];
    }

    // For a single child, center under parent
    if (children.length === 1) {
      const childId = children[0];
      // Use parentCenterX for proper alignment with either single parent or parent pair
      const idealX = parentCenterX - NODE_WIDTH / 2;
      
      // Find non-overlapping position
      let finalX = findNonOverlappingPosition(idealX, NODE_WIDTH, horizontalSpaceByLevel[childLevel]);
      
      // Position the child
      createNodeElement(childId, finalX, childY);
      
      // Add to used space
      horizontalSpaceByLevel[childLevel].push({
        start: finalX,
        end: finalX + NODE_WIDTH,
        id: childId
      });
      
      // Process this child's relationships
      layoutSpouses(childId, horizontalSpaceByLevel);
      layoutSiblings(childId, horizontalSpaceByLevel);
      layoutDescendants(childId, horizontalSpaceByLevel);
    }
    // KEY FIX: For exactly two children, position them symmetrically around parent center
    else if (children.length === 2) {
      // Calculate offset from parent center
      const offset = CHILD_SPACING/2 + NODE_WIDTH/2;
      
      // Place first child on the left
      const child1 = children[0];
      let leftX = parentCenterX - offset - NODE_WIDTH/2;
      
      // Find non-overlapping position
      while (isPositionOverlapping(leftX, NODE_WIDTH, horizontalSpaceByLevel[childLevel])) {
        leftX -= CHILD_SPACING/4;
      }
      
      // Position left child
      createNodeElement(child1, leftX, childY);
      horizontalSpaceByLevel[childLevel].push({
        start: leftX,
        end: leftX + NODE_WIDTH,
        id: child1
      });
      
      // Place second child on the right
      const child2 = children[1];
      let rightX = parentCenterX + offset - NODE_WIDTH/2;
      
      // Find non-overlapping position
      while (isPositionOverlapping(rightX, NODE_WIDTH, horizontalSpaceByLevel[childLevel])) {
        rightX += CHILD_SPACING/4;
      }
      
      // Position right child
      createNodeElement(child2, rightX, childY);
      horizontalSpaceByLevel[childLevel].push({
        start: rightX,
        end: rightX + NODE_WIDTH,
        id: child2
      });
      
      // Process relationships for both children
      [child1, child2].forEach(childId => {
        layoutSpouses(childId, horizontalSpaceByLevel);
        layoutSiblings(childId, horizontalSpaceByLevel);
        layoutDescendants(childId, horizontalSpaceByLevel);
      });
    }
    // For three or more children, distribute evenly around parent center
    else {
      // Calculate total width needed for all children
      const totalWidth = children.length * NODE_WIDTH + (children.length - 1) * CHILD_SPACING;
      
      // Start position - center aligned under parent
      const startX = parentCenterX - totalWidth / 2;
      
      // Position all children in sequence
      let currentX = startX;
      children.forEach(childId => {
        // Find non-overlapping position
        let finalX = findNonOverlappingPosition(currentX, NODE_WIDTH, horizontalSpaceByLevel[childLevel]);
        
        // Position the child
        createNodeElement(childId, finalX, childY);
        
        // Add to used space
        horizontalSpaceByLevel[childLevel].push({
          start: finalX,
          end: finalX + NODE_WIDTH,
          id: childId
        });
        
        // Process this child's relationships
        layoutSpouses(childId, horizontalSpaceByLevel);
        layoutSiblings(childId, horizontalSpaceByLevel);
        layoutDescendants(childId, horizontalSpaceByLevel);
        
        // Move right for next child
        currentX = finalX + NODE_WIDTH + CHILD_SPACING;
      });
    }
  });
}


    // Find a position that doesn't overlap with existing nodes
    // Find a position that doesn't overlap with existing nodes
function findNonOverlappingPosition(desiredX, width, usedPositions) {
  if (!usedPositions || usedPositions.length === 0) return desiredX;

  // Check if desired position is available
  if (!isPositionOverlapping(desiredX, width, usedPositions)) {
    return desiredX;
  }

  // Start with small offsets and gradually increase
  const initialOffset = SIBLING_SPACING / 2;
  let leftOffset = initialOffset;
  let rightOffset = initialOffset;
  
  // Try positions on both sides, with preference to positions closer to desired
  for (let i = 0; i < 20; i++) {
    // Try right side first (usually looks better)
    const rightPos = desiredX + rightOffset;
    if (!isPositionOverlapping(rightPos, width, usedPositions)) {
      return rightPos;
    }
    
    // Then try left side
    const leftPos = desiredX - leftOffset;
    if (!isPositionOverlapping(leftPos, width, usedPositions)) {
      return leftPos;
    }
    
    // Increase offsets - increase more on right to favor that side
    rightOffset += initialOffset * 1.2;
    leftOffset += initialOffset;
  }
  
  // If we still haven't found a position, return a position far to the right
  // This ensures we at least have a visible node
  return desiredX + SIBLING_SPACING * 5;
}

    // Check if a position overlaps with any used positions
    function isPositionOverlapping(x, width, usedPositions) {
  if (!usedPositions || usedPositions.length === 0) return false;

  const end = x + width;
  const buffer = 2; // Small buffer to allow nodes to be closer

  return usedPositions.some(pos => {
    // Check for overlap with buffer
    return (x < pos.end + buffer && end > pos.start - buffer);
  });
}

    // Create a node element
    function createNodeElement(nodeId, x, y) {
      // Prevent duplicate node creation
      if (nodePositions[nodeId] || nodeElements[nodeId]) return null;
      const node = nodeDataMap[nodeId];
      if (!node) return null;

      const nodeElement = document.createElement('div');
      nodeElement.className = 'node';
      if (node.gender === 'female') {
        nodeElement.classList.add('female');
      }
      if (nodeId == rootNodeId) {
        nodeElement.classList.add('root');
      }
      nodeElement.id = 'node-' + nodeId;
      nodeElement.dataset.id = nodeId;

      // Position the node
      nodeElement.style.left = x + 'px';
      nodeElement.style.top = y + 'px';

      // Create image container
      const imageDiv = document.createElement('div');
      imageDiv.className = 'node-image';

      if (node.image) {
        const img = document.createElement('img');
        img.alt = node.name;
        img.src = node.image;
        img.crossOrigin = "anonymous";

        // Process image URL
        let imgUrl = node.image;

        // Add proper protocol and domain if needed
        if (imgUrl.startsWith('//')) {
          imgUrl = 'https:' + imgUrl;
        } else if (imgUrl.startsWith('/')) {
          imgUrl = 'https://ec2-13-203-180-35.ap-south-1.compute.amazonaws.com:7000' + imgUrl;
        }

        img.crossOrigin = "anonymous";
        img.src = imgUrl;

        // Handle image load errors
        img.onerror = function() {
          console.error('Failed to load image:', imgUrl);
          imageDiv.innerHTML = node.gender === 'female' ? '👩' : '👨';
        };
        imageDiv.appendChild(img);
      } else {
        // Default emoji based on gender
        imageDiv.innerHTML = node.gender === 'female' ? '👩' : '👨';
      }

      // Create details container
      const detailsDiv = document.createElement('div');
      detailsDiv.className = 'node-details';

      const nameDiv = document.createElement('div');
      nameDiv.className = 'node-name';
      nameDiv.textContent = node.name;
      nameDiv.title = node.name;

      const dateDiv = document.createElement('div');
      dateDiv.className = 'node-date';
      dateDiv.textContent = node.data?.birthDate || 'No birth date';

      detailsDiv.appendChild(nameDiv);
      detailsDiv.appendChild(dateDiv);

      nodeElement.appendChild(imageDiv);
      nodeElement.appendChild(detailsDiv);

      // Add click handler
      nodeElement.addEventListener('click', function(event) {
        if (window.Flutter) {
          Flutter.postMessage(JSON.stringify({
            type: 'nodeClick',
            id: node.id
          }));
        }
        event.stopPropagation();
      });

      // Add long-press and right-click to set as root
      let timer;

      nodeElement.addEventListener('contextmenu', function(event) {
        event.preventDefault();
        rootNodeId = node.id;
        buildFamilyTree();
      });

      nodeElement.addEventListener('touchstart', function(event) {
        timer = setTimeout(function() {
          rootNodeId = node.id;
          buildFamilyTree();
        }, 800);
      });

      nodeElement.addEventListener('touchend', function() {
        clearTimeout(timer);
      });

      nodeElement.addEventListener('touchmove', function() {
        clearTimeout(timer);
      });

      // Add to tree and cache
      treeContent.appendChild(nodeElement);
      nodeElements[nodeId] = nodeElement;
      nodePositions[nodeId] = { x, y };

      return nodeElement;
    }

    // Draw connections between nodes
    function drawConnections() {
      // Track processed connections to avoid duplicates
      const processedSpouseConnections = new Set();
      const processedParentChildConnections = new Set();
      const processedSiblingConnections = new Set();

      // Process spouse connections - horizontal lines between spouses in a chain
      Object.keys(nodeRelationships).forEach(nodeId => {
        nodeId = parseInt(nodeId);
        if (!nodePositions[nodeId]) return;

        const rels = nodeRelationships[nodeId];
        if (!rels || !rels.spouses || rels.spouses.length === 0) return;

        // Sort spouses by horizontal position for proper chaining
        const spouses = rels.spouses
          .filter(id => nodePositions[id])
          .sort((a, b) => nodePositions[a].x - nodePositions[b].x);

        if (spouses.length === 0) return;

        // Draw chain-like connections between spouses
        let previousId = nodeId;

        spouses.forEach(spouseId => {
          // Ensure consistent processing order
          const marriagePair = [previousId, spouseId].sort();
          const marriageKey = marriagePair.join('-');

          if (processedSpouseConnections.has(marriageKey)) return;
          processedSpouseConnections.add(marriageKey);

          // Get positions
          const personPos = nodePositions[previousId];
          const spousePos = nodePositions[spouseId];

          // Calculate connection points with proper edge-to-edge connection
          let leftNode, rightNode;

          if (personPos.x < spousePos.x) {
            leftNode = { id: previousId, pos: personPos };
            rightNode = { id: spouseId, pos: spousePos };
          } else {
            leftNode = { id: spouseId, pos: spousePos };
            rightNode = { id: previousId, pos: personPos };
          }

          // Draw spouse connection line
          const connector = document.createElement('div');
          connector.className = 'connector marriage-connector';

          // Position from right edge of left node to left edge of right node
          connector.style.left = (leftNode.pos.x + NODE_WIDTH) + 'px';
          connector.style.top = (leftNode.pos.y + NODE_HEIGHT / 2) + 'px';
          connector.style.width = (rightNode.pos.x - (leftNode.pos.x + NODE_WIDTH)) + 'px';

          treeContent.appendChild(connector);

          // Update previous ID for chaining
          previousId = spouseId;
        });
      });

      // Process parent-child connections with specific handling for siblings and their parents
      Object.keys(nodePositions).forEach(parentId => {
        parentId = parseInt(parentId);
        const rels = nodeRelationships[parentId];
        if (!rels || !rels.children || rels.children.length === 0) return;

        // Get positioned children
        const children = rels.children.filter(id => nodePositions[id]);
        if (children.length === 0) return;

        // Check for spouse pairs (parents who share children)
        const spouses = rels.spouses.filter(id => nodePositions[id]);

        // For each spouse, find shared children and draw connections
        spouses.forEach(spouseId => {
          const spouseRels = nodeRelationships[spouseId];
          if (!spouseRels || !spouseRels.children) return;

          // Find shared children between both parents
          const sharedChildren = children.filter(id => spouseRels.children.includes(id));
          if (sharedChildren.length === 0) return;

          // Create a unique key for this parent pair
          const pairKey = [parentId, spouseId].sort().join('-');
          if (processedParentChildConnections.has(pairKey)) return;
          processedParentChildConnections.add(pairKey);

          // Draw connections from parent pair to children
          drawParentPairToChildrenConnections(parentId, spouseId, sharedChildren);
        });

        // Process children not shared with any spouse
        const nonSharedChildren = children.filter(childId => {
          return !spouses.some(spouseId => {
            const pairKey = [parentId, spouseId].sort().join('-');
            return processedParentChildConnections.has(pairKey) &&
                  nodeRelationships[spouseId]?.children.includes(childId);
          });
        });

        if (nonSharedChildren.length > 0) {
          // Draw connections from single parent to children
          drawParentToChildrenConnections(parentId, nonSharedChildren);
        }
      });

      // Process sibling connections with dotted lines
      Object.keys(nodeRelationships).forEach(nodeId => {
        nodeId = parseInt(nodeId);
        if (!nodePositions[nodeId]) return;

        const rels = nodeRelationships[nodeId];
        if (!rels || !rels.siblings || rels.siblings.length === 0) return;

        const siblings = rels.siblings.filter(id => nodePositions[id]);

        // For each sibling pair (especially for root and siblings), ensure parent connections are drawn
        if (nodeId === rootNodeId) {
          siblings.forEach(siblingId => {
            // Get common parents between root and sibling
            const siblingRels = nodeRelationships[siblingId];
            if (!siblingRels) return;

            // Find common parents
            const rootParents = rels.parents || [];
            const siblingParents = siblingRels.parents || [];

            // Create parent-child connections for all parents to root and siblings
            const allParents = [...new Set([...rootParents, ...siblingParents])];

            allParents.forEach(parentId => {
              if (!nodePositions[parentId]) return;

              // Make sure parent-child connection exists for root and sibling
              const parentChildConnectionRoot = parentId + "-" + rootNodeId;
              const parentChildConnectionSibling = parentId + "-" + siblingId;

              if (!processedParentChildConnections.has(parentChildConnectionRoot) &&
                !processedParentChildConnections.has(rootNodeId + "-" + parentId)) {
              // Draw connection from parent to root
                const children = [rootNodeId];
                drawParentToChildrenConnections(parentId, children);
              processedParentChildConnections.add(parentChildConnectionRoot);
}

if (!processedParentChildConnections.has(parentChildConnectionSibling) &&
    !processedParentChildConnections.has(siblingId + "-" + parentId)) {
  // Draw connection from parent to sibling
  const children = [siblingId];
  drawParentToChildrenConnections(parentId, children);
  processedParentChildConnections.add(parentChildConnectionSibling);
}
            });
          });
        }

        // Draw sibling connections
        siblings.forEach(siblingId => {
          // Ensure consistent processing order
          const siblingPair = [nodeId, siblingId].sort();
          const siblingKey = siblingPair.join('-');

          // Skip if already processed
          if (processedSiblingConnections.has(siblingKey)) return;
          processedSiblingConnections.add(siblingKey);

          // Draw sibling connection
          drawSiblingConnection(nodeId, siblingId);
        });
      });
    }

    // Draw connections from a parent pair to their shared children
    function drawParentPairToChildrenConnections(parentId, spouseId, childrenIds) {
  if (!nodePositions[parentId] || !nodePositions[spouseId]) return;

  const parentPos = nodePositions[parentId];
  const spousePos = nodePositions[spouseId];

  // Find midpoint between parents (this part is correct, keep it)
  const leftParentX = Math.min(parentPos.x, spousePos.x);
  const rightParentX = Math.max(parentPos.x + NODE_WIDTH, spousePos.x + NODE_WIDTH);
  const parentMidX = leftParentX + (rightParentX - leftParentX) / 2;

  // Get parent bottom and calculate midpoint
  const parentBottom = parentPos.y + NODE_HEIGHT/2;

  // Get all child positions, sorted by x position
  const sortedChildren = childrenIds
    .map(id => ({ id, pos: nodePositions[id] }))
    .filter(child => child.pos) // Ensure position exists
    .sort((a, b) => a.pos.x - b.pos.x);

  if (sortedChildren.length === 0) return;

  // Get leftmost and rightmost child positions
  const leftChild = sortedChildren[0];
  const rightChild = sortedChildren[sortedChildren.length - 1];

  // Calculate horizontal span of all children
  const leftChildMidX = leftChild.pos.x + NODE_WIDTH / 2;
  const rightChildMidX = rightChild.pos.x + NODE_WIDTH / 2;

  // Get top of children level
  const childrenTop = Math.min(...sortedChildren.map(child => child.pos.y));

  // Calculate vertical midpoint between parents and children
  const verticalMidY = parentBottom + (childrenTop - parentBottom) / 2;

  // Draw vertical line down from parent midpoint
  const verticalLine = document.createElement('div');
  verticalLine.className = 'connector vertical-connector';
  verticalLine.style.left = parentMidX + 'px';
  verticalLine.style.top = parentBottom + 'px';
  verticalLine.style.height = (verticalMidY - parentBottom) + 'px';
  treeContent.appendChild(verticalLine);

  // For multiple children, draw horizontal bar connecting them
  if (sortedChildren.length > 1) {
    // Create horizontal connector
    const horizontalLine = document.createElement('div');
    horizontalLine.className = 'connector horizontal-connector';
    horizontalLine.style.left = leftChildMidX + 'px';
    horizontalLine.style.top = verticalMidY + 'px';
    horizontalLine.style.width = (rightChildMidX - leftChildMidX) + 'px';
    treeContent.appendChild(horizontalLine);

    // Draw vertical lines down to each child
    sortedChildren.forEach(child => {
      const childMidX = child.pos.x + NODE_WIDTH / 2;

      const childLine = document.createElement('div');
      childLine.className = 'connector vertical-connector';
      childLine.style.left = childMidX + 'px';
      childLine.style.top = verticalMidY + 'px';
      childLine.style.height = (child.pos.y - verticalMidY) + 'px';
      treeContent.appendChild(childLine);
    });
  } else {
    // For a single child, determine if it's directly below the parent midpoint
    const childMidX = leftChild.pos.x + NODE_WIDTH / 2;

    if (Math.abs(parentMidX - childMidX) < 5) {
      // Child is directly below - just extend the vertical line
      verticalLine.style.height = (childrenTop - parentBottom) + 'px';
    } else {
      // Child is offset - create an orthogonal connection (L-shape)
      const horizontalLine = document.createElement('div');
      horizontalLine.className = 'connector horizontal-connector';
      horizontalLine.style.left = Math.min(parentMidX, childMidX) + 'px';
      horizontalLine.style.top = verticalMidY + 'px';
      horizontalLine.style.width = Math.abs(parentMidX - childMidX) + 'px';
      treeContent.appendChild(horizontalLine);

      const childLine = document.createElement('div');
      childLine.className = 'connector vertical-connector';
      childLine.style.left = childMidX + 'px';
      childLine.style.top = verticalMidY + 'px';
      childLine.style.height = (childrenTop - verticalMidY) + 'px';
      treeContent.appendChild(childLine);
    }
  }
}

    function drawParentToChildrenConnections(parentId, childrenIds) {
  const parentPos = nodePositions[parentId];
  if (!parentPos) return;

  // Calculate parent's middle bottom point
  const parentMidX = parentPos.x + NODE_WIDTH / 2;
  const parentBottom = parentPos.y + NODE_HEIGHT;

  // Get child positions sorted by x-coordinate
  const sortedChildren = childrenIds
    .map(id => ({ id, pos: nodePositions[id] }))
    .filter(child => child.pos) // Ensure position exists
    .sort((a, b) => a.pos.x - b.pos.x);

  if (sortedChildren.length === 0) return;

  // Get leftmost and rightmost child positions
  const leftChild = sortedChildren[0];
  const rightChild = sortedChildren[sortedChildren.length - 1];

  // Calculate horizontal span of all children
  const leftChildMidX = leftChild.pos.x + NODE_WIDTH / 2;
  const rightChildMidX = rightChild.pos.x + NODE_WIDTH / 2;

  // Get top of children level
  const childrenTop = Math.min(...sortedChildren.map(child => child.pos.y));

  // Calculate vertical midpoint between parent and children
  const verticalMidY = parentBottom + (childrenTop - parentBottom) / 2;

  // Draw vertical line down from parent center
  const verticalLine = document.createElement('div');
  verticalLine.className = 'connector vertical-connector';
  verticalLine.style.left = parentMidX + 'px';
  verticalLine.style.top = parentBottom + 'px';

  // For multiple children, draw horizontal bar connecting all children
  if (sortedChildren.length > 1) {
    verticalLine.style.height = (verticalMidY - parentBottom) + 'px';
    treeContent.appendChild(verticalLine);

    // Create horizontal connector between leftmost and rightmost child
    const horizontalLine = document.createElement('div');
    horizontalLine.className = 'connector horizontal-connector';
    horizontalLine.style.left = leftChildMidX + 'px';
    horizontalLine.style.top = verticalMidY + 'px';
    horizontalLine.style.width = (rightChildMidX - leftChildMidX) + 'px';
    treeContent.appendChild(horizontalLine);

    // Draw vertical lines to each child
    sortedChildren.forEach(child => {
      const childMidX = child.pos.x + NODE_WIDTH / 2;

      const childLine = document.createElement('div');
      childLine.className = 'connector vertical-connector';
      childLine.style.left = childMidX + 'px';
      childLine.style.top = verticalMidY + 'px';
      childLine.style.height = (child.pos.y - verticalMidY) + 'px';
      treeContent.appendChild(childLine);
    });
  } else {
    // For single child, check if it's directly below the parent
    const childMidX = leftChild.pos.x + NODE_WIDTH / 2;

    if (Math.abs(parentMidX - childMidX) < 5) {
      // Direct vertical connection
      verticalLine.style.height = (childrenTop - parentBottom) + 'px';
      treeContent.appendChild(verticalLine);
    } else {
      // L-shaped connection with horizontal component
      verticalLine.style.height = (verticalMidY - parentBottom) + 'px';
      treeContent.appendChild(verticalLine);

      const horizontalLine = document.createElement('div');
      horizontalLine.className = 'connector horizontal-connector';
      horizontalLine.style.left = Math.min(parentMidX, childMidX) + 'px';
      horizontalLine.style.top = verticalMidY + 'px';
      horizontalLine.style.width = Math.abs(parentMidX - childMidX) + 'px';
      treeContent.appendChild(horizontalLine);

      const childLine = document.createElement('div');
      childLine.className = 'connector vertical-connector';
      childLine.style.left = childMidX + 'px';
      childLine.style.top = verticalMidY + 'px';
      childLine.style.height = (childrenTop - verticalMidY) + 'px';
      treeContent.appendChild(childLine);
    }
  }
}

    // Draw a sibling connection with dotted line
    function drawSiblingConnection(personId, siblingId) {
      const personPos = nodePositions[personId];
      const siblingPos = nodePositions[siblingId];

      if (!personPos || !siblingPos) return;

      // Calculate midpoints
      const personMidX = personPos.x + NODE_WIDTH / 2;
      const siblingMidX = siblingPos.x + NODE_WIDTH / 2;
      const midY = personPos.y + NODE_HEIGHT / 2; // Same level, so Y is the same

      // Create sibling connector with dotted style
      const siblingLine = document.createElement('div');
      siblingLine.className = 'sibling-connector';

      // Position horizontally between siblings
      siblingLine.style.left = Math.min(personMidX, siblingMidX) + 'px';
      siblingLine.style.top = midY + 'px';
      siblingLine.style.width = Math.abs(siblingMidX - personMidX) + 'px';

      treeContent.appendChild(siblingLine);
    }

    // Center on a specific node
    function centerOnNode(nodeId) {
      const nodeElement = nodeElements[nodeId];
      if (!nodeElement) return;

      const nodePos = nodePositions[nodeId];

      // Calculate the center position of the node in scaled coordinates
      const centerX = (nodePos.x + NODE_WIDTH / 2) * scale;
      const centerY = (nodePos.y + NODE_HEIGHT / 2) * scale;

      // Calculate scroll position to center the node
      const containerWidth = treeContainer.clientWidth;
      const containerHeight = treeContainer.clientHeight;

      const scrollX = centerX - containerWidth / 2;
      const scrollY = centerY - containerHeight / 2;

      // Smooth scroll to center on the node
      treeContainer.scrollTo({
        left: scrollX,
        top: scrollY,
        behavior: 'smooth'
      });
    }

    // Export the tree as an image
    function exportSVG() {
  try {
    console.log("Starting tree image export...");

    // First, attempt to fit the entire tree
    const zoomLevel = fitTreeForExport();

    // Wait for layout to stabilize
    setTimeout(async () => {
      // Set a high pixel ratio for better quality
      const basePixelRatio = window.devicePixelRatio || 3;
      // Use a higher pixel ratio for exports to ensure clarity
      const exportPixelRatio = Math.max(basePixelRatio * 2, 6); 

      // Calculate bounds of all nodes
      let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;

      Object.values(nodePositions).forEach(pos => {
        minX = Math.min(minX, pos.x);
        minY = Math.min(minY, pos.y);
        maxX = Math.max(maxX, pos.x + NODE_WIDTH);
        maxY = Math.max(maxY, pos.y + NODE_HEIGHT);
      });

      // Add padding
      const padding = 100;
      minX -= padding;
      minY -= padding;
      maxX += padding;
      maxY += padding;

      const width = maxX - minX;
      const height = maxY - minY;

      // Create offscreen canvas
      const canvas = document.createElement('canvas');
      canvas.width = width * exportPixelRatio;
      canvas.height = height * exportPixelRatio;
      const ctx = canvas.getContext('2d');

      // Set high-quality rendering
      ctx.scale(exportPixelRatio, exportPixelRatio);
      ctx.imageSmoothingEnabled = true;
      ctx.imageSmoothingQuality = 'high';

      // White background
      ctx.fillStyle = 'white';
      ctx.fillRect(0, 0, width, height);

      // Draw all connections first
      drawConnectionsOnCanvas(ctx, minX, minY);

      // Then draw all nodes and wait for completion
      await drawNodesOnCanvas(ctx, minX, minY);

      // Convert to data URL and send to Flutter
      const dataUrl = canvas.toDataURL('image/png', 1.0);

      if (window.Flutter) {
        Flutter.postMessage(JSON.stringify({
          type: 'exportImage',
          data: dataUrl
        }));
      }

      // Restore original zoom if needed
      if (zoomLevel !== scale) {
        scale = zoomLevel;
        updateScale();
        centerOnNode(rootNodeId);
      }
    }, 500); // Delay to ensure layout is complete
  } catch (error) {
    console.error("Export error:", error);
    if (window.Flutter) {
      Flutter.postMessage(JSON.stringify({
        type: 'error',
        message: 'Error exporting image: ' + error.message
      }));
    }
  }
}

    // Fit tree for export and return original scale
    function fitTreeForExport() {
  const originalScale = scale;

  // Always fit tree for export to ensure all nodes are visible
  fitTree();

  return originalScale;
}

    // Draw connections on canvas for export
    function drawConnectionsOnCanvas(ctx, offsetX, offsetY) {
      // Track processed connections
      const processedSpouseConnections = new Set();
      const processedParentChildConnections = new Set();
      const processedSiblingConnections = new Set();

      // Set style for regular connections
      ctx.strokeStyle = themeColors.primaryColor;
      ctx.lineWidth = 2;
      ctx.setLineDash([]);

      // Draw parent-child connections
      Object.keys(nodeRelationships).forEach(parentId => {
        parentId = parseInt(parentId);
        if (!nodePositions[parentId]) return;

        const rels = nodeRelationships[parentId];
        if (!rels || !rels.children || rels.children.length === 0) return;

        // Get children
        const children = rels.children.filter(id => nodePositions[id]);
        if (children.length === 0) return;

        // Check for spouse pairs with shared children
        const spouses = rels.spouses.filter(id => nodePositions[id]);

        spouses.forEach(spouseId => {
          const spouseRels = nodeRelationships[spouseId];
          if (!spouseRels || !spouseRels.children) return;

          // Find shared children
          const sharedChildren = children.filter(id => spouseRels.children.includes(id));
          if (sharedChildren.length === 0) return;

          // Create a unique key for this parent pair
          const pairKey = [parentId, spouseId].sort().join('-');
          if (processedParentChildConnections.has(pairKey)) return;
          processedParentChildConnections.add(pairKey);

          // Draw connections from parent pair to children
          drawParentPairToChildrenConnectionsOnCanvas(ctx, parentId, spouseId, sharedChildren, offsetX, offsetY);
        });

        // Process children not shared with any spouse
        const nonSharedChildren = children.filter(childId => {
          return !spouses.some(spouseId => {
            const pairKey = [parentId, spouseId].sort().join('-');
            return processedParentChildConnections.has(pairKey) &&
                  nodeRelationships[spouseId]?.children.includes(childId);
          });
        });

        if (nonSharedChildren.length > 0) {
          // Draw connections from single parent to children
          drawParentToChildrenConnectionsOnCanvas(ctx, parentId, nonSharedChildren, offsetX, offsetY);
        }
      });

      // Draw spouse connections
      Object.keys(nodeRelationships).forEach(personId => {
        personId = parseInt(personId);
        if (!nodePositions[personId]) return;

        const rels = nodeRelationships[personId];
        if (!rels || !rels.spouses || rels.spouses.length === 0) return;

        // Sort spouses by position
        const spouses = rels.spouses
          .filter(id => nodePositions[id])
          .sort((a, b) => nodePositions[a].x - nodePositions[b].x);

        if (spouses.length === 0) return;

        // Draw chain-like connections
        let previousId = personId;

        spouses.forEach(spouseId => {
          // Create unique key for this marriage
          const marriagePair = [previousId, spouseId].sort();
          const marriageKey = marriagePair.join('-');

          if (processedSpouseConnections.has(marriageKey)) return;
          processedSpouseConnections.add(marriageKey);

          // Draw marriage connector
          drawSpouseConnectionOnCanvas(ctx, previousId, spouseId, offsetX, offsetY);

          // Update for next in chain
          previousId = spouseId;
        });
      });

      // Draw sibling connections with dotted line
      ctx.setLineDash([5, 3]);

      Object.keys(nodeRelationships).forEach(personId => {
        personId = parseInt(personId);
        if (!nodePositions[personId]) return;

        const rels = nodeRelationships[personId];
        if (!rels || !rels.siblings || rels.siblings.length === 0) return;

        const siblings = rels.siblings.filter(id => nodePositions[id]);

        siblings.forEach(siblingId => {
          // Only process each sibling pair once
          const siblingPair = [personId, siblingId].sort();
          const siblingKey = siblingPair.join('-');

          if (processedSiblingConnections.has(siblingKey)) return;
          processedSiblingConnections.add(siblingKey);

          // Draw sibling connector
          drawSiblingConnectionOnCanvas(ctx, personId, siblingId, offsetX, offsetY);
        });
      });

      // Reset dash pattern
      ctx.setLineDash([]);
    }

    // Draw parent-pair to children connections on canvas
    function drawParentPairToChildrenConnectionsOnCanvas(ctx, parentId, spouseId, childrenIds, offsetX, offsetY) {
      // Get node positions adjusted for offsets
      const parentPos = {
        x: nodePositions[parentId].x - offsetX,
        y: nodePositions[parentId].y - offsetY
      };

      const spousePos = {
        x: nodePositions[spouseId].x - offsetX,
        y: nodePositions[spouseId].y - offsetY
      };

      // Find midpoint between parents
      const leftParentX = Math.min(parentPos.x, spousePos.x);
      const rightParentX = Math.max(parentPos.x + NODE_WIDTH, spousePos.x + NODE_WIDTH);
      const parentMidX = leftParentX + (rightParentX - leftParentX) / 2;

      // Get parent bottom and calculate midpoint
      const parentBottom = parentPos.y + NODE_HEIGHT/2;

      // Get all child positions, sorted by x position
      const childPositions = childrenIds
        .map(id => ({
          id,
          x: nodePositions[id].x - offsetX,
          y: nodePositions[id].y - offsetY,
          centerX: (nodePositions[id].x - offsetX) + NODE_WIDTH / 2
        }))
        .sort((a, b) => a.x - b.x);

      if (childPositions.length === 0) return;

      // Get leftmost and rightmost children
      const leftChild = childPositions[0];
      const rightChild = childPositions[childPositions.length - 1];

      // Calculate vertical midpoint
      const childrenTop = Math.min(...childPositions.map(child => child.y));
      const verticalMidY = parentBottom + (childrenTop - parentBottom) / 2;

      // Draw vertical line from parent midpoint to the vertical midpoint
      ctx.beginPath();
      ctx.moveTo(parentMidX, parentBottom);
      ctx.lineTo(parentMidX, verticalMidY);
      ctx.stroke();

      // For multiple children, draw horizontal connector
      if (childPositions.length > 1) {
        ctx.beginPath();
        ctx.moveTo(leftChild.centerX, verticalMidY);
        ctx.lineTo(rightChild.centerX, verticalMidY);
        ctx.stroke();

        // Draw vertical lines to each child
        childPositions.forEach(child => {
          ctx.beginPath();
          ctx.moveTo(child.centerX, verticalMidY);
          ctx.lineTo(child.centerX, child.y);
          ctx.stroke();
        });
      } else {
        // For single child
        const childMidX = leftChild.centerX;

        if (Math.abs(parentMidX - childMidX) < 5) {
          // Direct connection if aligned
          ctx.beginPath();
          ctx.moveTo(parentMidX, verticalMidY);
          ctx.lineTo(parentMidX, childrenTop);
          ctx.stroke();
        } else {
          // L-shaped connection if offset
          ctx.beginPath();
          ctx.moveTo(parentMidX, verticalMidY);
          ctx.lineTo(childMidX, verticalMidY);
          ctx.stroke();

          ctx.beginPath();
          ctx.moveTo(childMidX, verticalMidY);
          ctx.lineTo(childMidX, childrenTop);
          ctx.stroke();
        }
      }
    }

    // Draw parent to children connections on canvas
    function drawParentToChildrenConnectionsOnCanvas(ctx, parentId, childrenIds, offsetX, offsetY) {
      // Get adjusted parent position
      const parentPos = {
        x: nodePositions[parentId].x - offsetX,
        y: nodePositions[parentId].y - offsetY
      };

      const parentMidX = parentPos.x + NODE_WIDTH / 2;
      const parentBottom = parentPos.y + NODE_HEIGHT;

      // Get adjusted child positions
      const childPositions = childrenIds
        .map(id => ({
          id,
          x: nodePositions[id].x - offsetX,
          y: nodePositions[id].y - offsetY,
          centerX: (nodePositions[id].x - offsetX) + NODE_WIDTH / 2
        }))
        .sort((a, b) => a.x - b.x);

      if (childPositions.length === 0) return;

      // Get leftmost and rightmost children
      const leftChild = childPositions[0];
      const rightChild = childPositions[childPositions.length - 1];

      // Calculate vertical midpoint
      const childrenTop = Math.min(...childPositions.map(child => child.y));
      const verticalMidY = parentBottom + (childrenTop - parentBottom) / 2;

      // Draw vertical line from parent
      ctx.beginPath();
      ctx.moveTo(parentMidX, parentBottom);

      // For multiple children, draw connector
      if (childPositions.length > 1) {
        ctx.lineTo(parentMidX, verticalMidY);
        ctx.stroke();

        // Draw horizontal connector
        ctx.beginPath();
        ctx.moveTo(leftChild.centerX, verticalMidY);
        ctx.lineTo(rightChild.centerX, verticalMidY);
        ctx.stroke();

        // Draw vertical lines to each child
        childPositions.forEach(child => {
          ctx.beginPath();
          ctx.moveTo(child.centerX, verticalMidY);
          ctx.lineTo(child.centerX, child.y);
          ctx.stroke();
        });
      } else {
        // For single child
        const childMidX = leftChild.centerX;

        if (Math.abs(parentMidX - childMidX) < 5) {
          // Direct connection if aligned
          ctx.lineTo(parentMidX, childrenTop);
          ctx.stroke();
        } else {
          // L-shaped connection if offset
          ctx.lineTo(parentMidX, verticalMidY);
          ctx.stroke();

          ctx.beginPath();
          ctx.moveTo(parentMidX, verticalMidY);
          ctx.lineTo(childMidX, verticalMidY);
          ctx.stroke();

          ctx.beginPath();
          ctx.moveTo(childMidX, verticalMidY);
          ctx.lineTo(childMidX, childrenTop);
          ctx.stroke();
        }
      }
    }

    // Draw spouse connection on canvas
    function drawSpouseConnectionOnCanvas(ctx, personId, spouseId, offsetX, offsetY) {
      const personPos = {
        x: nodePositions[personId].x - offsetX,
        y: nodePositions[personId].y - offsetY
      };

      const spousePos = {
        x: nodePositions[spouseId].x - offsetX,
        y: nodePositions[spouseId].y - offsetY
      };

      // Determine left and right positions
      let leftX, rightX;

      if (personPos.x < spousePos.x) {
        leftX = personPos.x + NODE_WIDTH;
        rightX = spousePos.x;
      } else {
        leftX = spousePos.x + NODE_WIDTH;
        rightX = personPos.x;
      }

      // Draw horizontal line at middle height
      const midY = personPos.y + NODE_HEIGHT / 2;

      ctx.beginPath();
      ctx.moveTo(leftX, midY);
      ctx.lineTo(rightX, midY);
      ctx.stroke();
    }

    // Draw sibling connection on canvas
    function drawSiblingConnectionOnCanvas(ctx, personId, siblingId, offsetX, offsetY) {
      const personPos = {
        x: nodePositions[personId].x - offsetX,
        y: nodePositions[personId].y - offsetY
      };

      const siblingPos = {
        x: nodePositions[siblingId].x - offsetX,
        y: nodePositions[siblingId].y - offsetY
      };

      // Calculate midpoints
      const personMidX = personPos.x + NODE_WIDTH / 2;
      const siblingMidX = siblingPos.x + NODE_WIDTH / 2;
      const midY = personPos.y + NODE_HEIGHT / 2;

      // Draw dotted line
      ctx.beginPath();
      ctx.moveTo(personMidX, midY);
      ctx.lineTo(siblingMidX, midY);
      ctx.stroke();
    }

    // Draw nodes on canvas for export
    function drawNodesOnCanvas(ctx, offsetX, offsetY) {
  // Sort node IDs to ensure consistent rendering
  const sortedNodeIds = Object.keys(nodeElements).map(id => parseInt(id)).sort();

  // Create a map to store loaded images
  const loadedImages = {};

  // Function to load an image
  function loadImage(url) {
    return new Promise((resolve, reject) => {
      if (loadedImages[url]) {
        resolve(loadedImages[url]);
        return;
      }
      const img = new Image();
      img.crossOrigin = 'Anonymous';
      img.onload = () => {
        console.log('Successfully loaded image:', url);
        loadedImages[url] = img;
        resolve(img);
      };
      img.onerror = (error) => {
        console.error('Failed to load image:', url, error);
        resolve(null);
      };
      // Set a timeout to prevent hanging on image load
      setTimeout(() => {
        if (!loadedImages[url]) {
          console.warn('Image load timeout:', url);
          resolve(null);
        }
      }, 3000);
      img.src = url;
    });
  }

      // Function to draw a single node
      async function drawNode(nodeId) {
    const node = nodeDataMap[nodeId];
    if (!node) return;

    const pos = {
      x: nodePositions[nodeId].x - offsetX,
      y: nodePositions[nodeId].y - offsetY
    };

    // Draw node background
    ctx.fillStyle = node.gender === 'female' ? 
      themeColors.femaleColor : themeColors.lighterColor;
    ctx.beginPath();
    roundRect(ctx, pos.x, pos.y, NODE_WIDTH, NODE_HEIGHT, 8);
    ctx.fill();

    // Draw border for root node
    if (nodeId == rootNodeId) {
      ctx.strokeStyle = themeColors.primaryColor;
      ctx.lineWidth = 2;
      ctx.stroke();
    }

    // Draw image circle with white background
    ctx.fillStyle = '#FFFFFF';
    ctx.beginPath();
    ctx.arc(pos.x + 25, pos.y + 30, 20, 0, Math.PI * 2);
    ctx.fill();

    // Try to load and draw profile image
    if (node.image) {
      try {
        const img = await loadImage(node.image);
        if (img) {
          // Save the current context state
          ctx.save();
          
          // Create a clipping path for the circle
          ctx.beginPath();
          ctx.arc(pos.x + 25, pos.y + 30, 20, 0, Math.PI * 2);
          ctx.clip();
          
          // Draw the image
          ctx.drawImage(img, pos.x + 5, pos.y + 10, 40, 40);
          
          // Restore the context state
          ctx.restore();
        } else {
          // If image fails to load, draw default emoji
          drawDefaultEmoji(ctx, pos, node.gender);
        }
      } catch (e) {
        console.error('Error drawing profile image for node:', nodeId, e);
        drawDefaultEmoji(ctx, pos, node.gender);
      }
    } else {
      // No profile image, draw default emoji
      drawDefaultEmoji(ctx, pos, node.gender);
    }

    // Enhance text rendering
    // Draw name with slightly enhanced font rendering
    ctx.fillStyle = themeColors.primaryColor;
    ctx.font = 'bold 14px Arial';
    ctx.textAlign = 'left';
    // Apply a subtle shadow to make text more readable
    ctx.shadowColor = 'rgba(255, 255, 255, 0.5)';
    ctx.shadowBlur = 2;
    ctx.fillText(node.name, pos.x + 50, pos.y + 25, 90);

    // Draw date
    ctx.fillStyle = '#666666';
    ctx.font = '12px Arial';
    ctx.fillText(node.data?.birthDate || 'No birth date', pos.x + 50, pos.y + 45, 90);
    
    // Reset shadow
    ctx.shadowColor = 'transparent';
    ctx.shadowBlur = 0;
  }

  // Draw all nodes sequentially
  return Promise.all(sortedNodeIds.map(drawNode));
}

    // Helper function to draw default emoji
    function drawDefaultEmoji(ctx, pos, gender) {
  ctx.font = '20px Arial';
  ctx.textAlign = 'center';
  ctx.fillStyle = '#000000';
  ctx.fillText(gender === 'female' ? '👩' : '👨', pos.x + 25, pos.y + 37);
}

    // Helper function to draw rounded rectangles
    function roundRect(ctx, x, y, width, height, radius) {
  if (typeof radius === 'undefined') {
    radius = 5;
  }

  ctx.beginPath();
  ctx.moveTo(x + radius, y);
  ctx.lineTo(x + width - radius, y);
  ctx.quadraticCurveTo(x + width, y, x + width, y + radius);
  ctx.lineTo(x + width, y + height - radius);
  ctx.quadraticCurveTo(x + width, y + height, x + width - radius, y + height);
  ctx.lineTo(x + radius, y + height);
  ctx.quadraticCurveTo(x, y + height, x, y + height - radius);
  ctx.lineTo(x, y + radius);
  ctx.quadraticCurveTo(x, y, x + radius, y);
  ctx.closePath();
}

    // Fit tree to screen
    function fitTree() {
      try {
        // Get dimensions of tree content
        const bounds = calculateTreeBounds();

        // Get container dimensions
        const containerWidth = treeContainer.clientWidth;
        const containerHeight = treeContainer.clientHeight;

        // Calculate scale needed to fit
        const scaleX = containerWidth / (bounds.width + 200);
        const scaleY = containerHeight / (bounds.height + 200);

        // Use smaller scale to ensure it fits completely
        let newScale = Math.min(scaleX, scaleY, 1.0);

        // Apply scale with limits
        scale = Math.max(0.1, Math.min(newScale, 3.0));
        updateScale();

        // Center content
        const centerX = bounds.minX + bounds.width / 2;
        const centerY = bounds.minY + bounds.height / 2;

        // Calculate new scroll position to center the tree
        const newScrollX = centerX * scale - containerWidth / 2;
        const newScrollY = centerY * scale - containerHeight / 2;

        // Apply scroll position
        treeContainer.scrollLeft = newScrollX;
        treeContainer.scrollTop = newScrollY;

        return true;
      } catch (error) {
        console.error('Error fitting tree:', error);
        return false;
      }
    }

    // Calculate the bounds of the entire tree
    function calculateTreeBounds() {
      let minX = Infinity, minY = Infinity;
      let maxX = -Infinity, maxY = -Infinity;

      // Find min/max positions of all nodes
      Object.values(nodePositions).forEach(pos => {
        minX = Math.min(minX, pos.x);
        minY = Math.min(minY, pos.y);
        maxX = Math.max(maxX, pos.x + NODE_WIDTH);
        maxY = Math.max(maxY, pos.y + NODE_HEIGHT);
      });

      // Calculate dimensions
      const width = maxX - minX;
      const height = maxY - minY;

      return { minX, minY, maxX, maxY, width, height };
    }

    // Change layout orientation
    function changeLayout(layout) {
      currentLayout = layout;
      buildFamilyTree();
    }

    // Initialize on document load
    document.addEventListener('DOMContentLoaded', function() {
      // Apply initial theme colors
      document.documentElement.style.setProperty('--primary-color', themeColors.primaryColor);
      document.documentElement.style.setProperty('--node-bg-color', themeColors.lighterColor);
      document.documentElement.style.setProperty('--node-female-bg-color', themeColors.femaleColor);
      
      if (window.Flutter) {
        Flutter.postMessage(JSON.stringify({
          type: 'ready'
        }));
      }
    });
  </script>
</body>
</html>
''';
  }

  String _getHorizontalFamilyTreeHtml() {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=0.5, maximum-scale=5.0, user-scalable=yes">
  <title>Horizontal Family Tree</title>
  <style>
    body, html {
      margin: 0;
      padding: 0;
      width: 100%;
      height: 100%;
      font-family: Arial, sans-serif;
      overflow: hidden;
      background-color: #ffffff;
      touch-action: none; /* Prevent browser default touch actions */
    }

    #tree-container {
      width: 100%;
      height: 100%;
      overflow: hidden;
      position: relative;
    }

    #tree-content {
      position: absolute;
      top: 0;
      left: 0;
      width: 20000px;  /* Larger width to allow expansion */
      height: 20000px; /* Larger height to allow expansion */
      transform-origin: 0 0;
      will-change: transform; /* Optimization for better performance */
    }

    .node {
      width: 145px;
      height: 60px;
      margin: 0 15px;
      background-color: var(--node-bg-color, #EEE4FE);
      border-radius: 8px;
      box-shadow: 0 2px 4px rgba(0,0,0,0.1);
      display: flex;
      align-items: center;
      padding: 6px;
      box-sizing: border-box;
      cursor: pointer;
      position: absolute;
      z-index: 2; /* Higher z-index than connections */
    }

    .node.female {
      background-color: var(--node-female-bg-color, #DFD3FE);
    }

    .node.root {
      border: 4px solid var(--primary-color, #865AEE);
      box-shadow: 0 0 8px rgba(134, 90, 238, 0.5);
    }

    .node-image {
      width: 40px;
      height: 40px;
      background-color: #FFF;
      border-radius: 50%;
      overflow: hidden;
      display: flex;
      align-items: center;
      justify-content: center;
      margin-right: 8px;
      font-size: 20px;
    }

    .node-image img {
      width: 100%;
      height: 100%;
      object-fit: cover;
    }

    .node-details {
      display: flex;
      flex-direction: column;
      justify-content: center;
      overflow: hidden;
      flex: 1;
    }

    .node-name {
      font-weight: bold;
      color:  var(--primary-color, #865AEE);
      font-size: 14px;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    .node-date {
      font-size: 12px;
      color: #666;
    }

    /* Connection lines */
    .connector {
      position: absolute;
      background-color: var(--primary-color, #865AEE);
      z-index: 1;
      pointer-events: none;
    }

    /* Horizontal and vertical connector styles */
    .horizontal-connector {
      height: 2px;
    }

    .vertical-connector {
      width: 2px;
    }

    /* Marriage connector style */
    .marriage-connector {
      height: 2px;
      background-color: var(--primary-color, #865AEE);
      opacity: 0.9;
    }

    /* Sibling connector style */
    .sibling-connector {
      position: absolute;
      border-top: 2px dotted var(--primary-color, #865AEE);
      height: 0;
      background: none;
      opacity: 0.8;
      pointer-events: none;
      z-index: 1;
    }

    .empty-state {
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      height: 100vh;
      color: #865AEE;
      text-align: center;
      padding: 20px;
    }

    .empty-state .icon {
      font-size: 64px;
      margin-bottom: 20px;
    }

    .empty-state h2 {
      margin-bottom: 10px;
      font-size: 24px;
    }

    .empty-state p {
      color: #666;
      max-width: 80%;
    }

    /* Loading indicator */
    .loading-indicator {
      position: absolute;
      top: 50%;
      left: 50%;
      transform: translate(-50%, -50%);
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      color: #865AEE;
    }

    .spinner {
      width: 40px;
      height: 40px;
      border: 4px solid rgba(134, 90, 238, 0.2);
      border-radius: 50%;
      border-top-color: #865AEE;
      animation: spin 1s ease-in-out infinite;
      margin-bottom: 16px;
    }

    @keyframes spin {
      to { transform: rotate(360deg); }
    }

    /* Scale control overlay */
    .scale-info {
      position: fixed;
      bottom: 10px;
      right: 10px;
      background-color: rgba(255, 255, 255, 0.8);
      padding: 5px 10px;
      border-radius: 12px;
      font-size: 12px;
      color: #865AEE;
      z-index: 1000;
    }
  </style>
</head>
<body>
  <div id="tree-container">
    <div id="tree-content"></div>
    <div id="loading-indicator" class="loading-indicator">
      <div class="spinner"></div>
      <div>Generating Family Tree...</div>
    </div>
    <div id="scale-info" class="scale-info" style="display: none;">
      Zoom: 100%
    </div>
  </div>

  <script>
  // Your horizontal-specific JavaScript implementation goes here
  // Much of this can be adapted from your existing vertical layout
  
  let themeColors = {
      primaryColor: '#865AEE',
      lighterColor: '#EEE4FE',
      femaleColor: '#DFD3FE'
    };
  
    // Global variables
    let familyData = null;
    let scale = 1.5;
    let rootNodeId = null;
    let treeContainer = document.getElementById('tree-container');
    let treeContent = document.getElementById('tree-content');
    let loadingIndicator = document.getElementById('loading-indicator');
    let scaleInfo = document.getElementById('scale-info');

    // Content position tracking
    let contentMidpointX = 10000; // Center of the content area
    let contentMidpointY = 10000;  // Center of the content area

    // Zoom and pan state variables
    let isPanning = false;
    let startX, startY;
    let lastScrollLeft, lastScrollTop;
    let initialScale = 1.0;

    // Touch variables
    let touchStartTime = 0;
    let hasMoved = false;
    let initialDistance = 0;
    let lastPinchCenter = { x: 0, y: 0 };
    let isTouchZooming = false;
    let activePointers = [];
    let zoomStartScrollLeft = 0;
    let zoomStartScrollTop = 0;
    let touchStartedOnNode = false;
    let longPressTimer = null;
    let dragThreshold = 10;

    // Track positions and relationships
    const nodeElements = {};
    const nodePositions = {};
    const nodeRelationships = {};
    const levelHeights = {};

    // Node and level tracking
    const nodeLevels = {};
    const nodeSubtrees = {};
    const levelNodes = {};

    // Family groups for better layout
    const familyGroups = {};

    // Processed nodes to avoid duplication
    const processedNodes = new Set();

    // Spacing constants
    const BASE_LEVEL_VERTICAL_SPACING = 120;
    const BASE_SIBLING_SPACING = 140;
    const BASE_SPOUSE_SPACING = 80;
    const BASE_CHILD_SPACING = 160;
    let LEVEL_VERTICAL_SPACING = BASE_LEVEL_VERTICAL_SPACING;
    let SIBLING_SPACING = BASE_SIBLING_SPACING;
    let SPOUSE_SPACING = BASE_SPOUSE_SPACING;
    let CHILD_SPACING = BASE_CHILD_SPACING;
    const NODE_WIDTH = 155;
    const NODE_HEIGHT = 65;

    // Map for node data lookup
    const nodeDataMap = {};

    // Debug logging function that sends logs to Flutter
    function debugLog(msg, data = null) {
      const logMessage = data !== null ?
        "DEBUG: " + msg + " " + JSON.stringify(data) :
    "DEBUG: " + msg;
      console.log(logMessage);

      if (window.Flutter) {
        Flutter.postMessage(JSON.stringify({
          type: 'debug',
          message: logMessage
        }));
      }
    }

    // Initialize tree with proper size and position
    function initializeTree() {
      // Set tree content to be large with midpoint at center
      treeContent.style.width = '20000px';
      treeContent.style.height = '20000px';

      // Set transform origin to top left for proper scaling
      treeContent.style.transformOrigin = '0 0';

      // Apply initial scale
      updateScale();

      // Set up handlers for gestures
      setupEventHandlers();
    }

    function updateThemeColors(primaryColor, lighterColor, femaleColor) {
      themeColors = {
        primaryColor: primaryColor,
        lighterColor: lighterColor,
        femaleColor: femaleColor
      };
      
      // Apply colors to CSS variables
      document.documentElement.style.setProperty('--primary-color', primaryColor);
      document.documentElement.style.setProperty('--node-bg-color', lighterColor);
      document.documentElement.style.setProperty('--node-female-bg-color', femaleColor);
      
      // If the tree is already built, redraw it with new colors
      if (familyData) {
        buildFamilyTree();
      }
    }
    
    // Set up gesture handlers with better touch handling
    function setupEventHandlers() {
      // Mouse handlers for panning
      treeContainer.addEventListener('mousedown', handleMouseDown);
      document.addEventListener('mousemove', handleMouseMove);
      document.addEventListener('mouseup', handleMouseUp);
    
      // Capture phase for touch events to intercept them before they reach nodes
      treeContainer.addEventListener('touchstart', handleTouchStart, { passive: false, capture: true });
      treeContainer.addEventListener('touchmove', handleTouchMove, { passive: false, capture: true });
      treeContainer.addEventListener('touchend', handleTouchEnd, { passive: false, capture: true });
      treeContainer.addEventListener('touchcancel', handleTouchEnd, { passive: false, capture: true });
    
      // Prevent default browser touch actions on the container
      treeContainer.style.touchAction = 'none';
      
      // Prevent double-tap zoom on mobile
      treeContainer.addEventListener('dblclick', function(e) {
        e.preventDefault();
      }, { passive: false });
    
      // Mouse wheel for zoom with smoother behavior
      treeContainer.addEventListener('wheel', handleWheel, { passive: false });
      
      // Add event listeners to all nodes to allow tap detection but prevent default behavior
      function updateNodeEventListeners() {
        const nodes = document.querySelectorAll('.node');
        nodes.forEach(node => {
          if (!node.hasAttribute('data-touch-listeners')) {
            node.setAttribute('data-touch-listeners', 'true');
            node.addEventListener('touchstart', function(e) {
              // Let the container's touchstart handler deal with it
              e.stopPropagation();
            }, { passive: false });
          }
        });
      }
      
      // Call this after building the tree
      const originalBuildFamilyTree = buildFamilyTree;
      buildFamilyTree = function() {
        originalBuildFamilyTree.apply(this, arguments);
        // Add slight delay to ensure DOM is updated
        setTimeout(updateNodeEventListeners, 100);
      };
    }

    // Mouse event handlers
    function handleMouseDown(e) {
      // Don't start pan if clicking directly on a node
      if (e.target.closest('.node')) return;

      isPanning = true;
      startX = e.clientX;
      startY = e.clientY;
      lastScrollLeft = treeContainer.scrollLeft;
      lastScrollTop = treeContainer.scrollTop;
      e.preventDefault();
    }

    function handleMouseMove(e) {
      if (!isPanning) return;

      const dx = e.clientX - startX;
      const dy = e.clientY - startY;

      treeContainer.scrollLeft = lastScrollLeft - dx;
      treeContainer.scrollTop = lastScrollTop - dy;
      e.preventDefault();
    }

    function handleMouseUp(e) {
      isPanning = false;
    }
    
    // Touch event handlers with proper zooming and panning
    function handleTouchStart(e) {
      // Similar to your existing code
      e.preventDefault();
      
      // Clear any ongoing timers
      if (longPressTimer) {
        clearTimeout(longPressTimer);
      }
    
      touchStartTime = Date.now();
      hasMoved = false;
    
      if (e.touches.length <= 1) {
        activePointers = [];
      }
    
      for (let i = 0; i < e.changedTouches.length; i++) {
        const touch = e.changedTouches[i];
        const nodeElement = touch.target.closest('.node');
        const touchOnNode = nodeElement !== null;
        
        if (activePointers.length === 0 && touchOnNode) {
          touchStartedOnNode = true;
        }
        
        activePointers.push({
          id: touch.identifier,
          startX: touch.clientX,
          startY: touch.clientY,
          currentX: touch.clientX,
          currentY: touch.clientY,
          touchedNode: touchOnNode,
          nodeId: touchOnNode ? nodeElement.dataset.id : null
        });
      }
    
      if (activePointers.length === 2) {
        isPanning = false;
        isTouchZooming = true;
        initialScale = scale;
        initialDistance = getDistance(
          activePointers[0].currentX, activePointers[0].currentY,
          activePointers[1].currentX, activePointers[1].currentY
        );
        lastPinchCenter = {
          x: (activePointers[0].currentX + activePointers[1].currentX) / 2,
          y: (activePointers[0].currentY + activePointers[1].currentY) / 2
        };
        zoomStartScrollLeft = treeContainer.scrollLeft;
        zoomStartScrollTop = treeContainer.scrollTop;
      } 
      else if (activePointers.length === 1) {
        isPanning = true;
        isTouchZooming = false;
        startX = activePointers[0].startX;
        startY = activePointers[0].startY;
        lastScrollLeft = treeContainer.scrollLeft;
        lastScrollTop = treeContainer.scrollTop;
        
        if (activePointers[0].touchedNode) {
          const nodeId = activePointers[0].nodeId;
          longPressTimer = setTimeout(function() {
            if (!hasMoved && nodeId) {
              rootNodeId = parseInt(nodeId);
              buildFamilyTree();
              
              if (window.Flutter) {
                Flutter.postMessage(JSON.stringify({
                  type: 'debug',
                  message: 'Set new root node: ' + nodeId
                }));
              }
            }
          }, 800);
        }
      }
    }
    
    function handleTouchMove(e) {
      // Similar to your existing code
      e.preventDefault();
      
      if (longPressTimer) {
        clearTimeout(longPressTimer);
        longPressTimer = null;
      }
      
      for (let i = 0; i < e.changedTouches.length; i++) {
        const touch = e.changedTouches[i];
        const pointerIndex = activePointers.findIndex(p => p.id === touch.identifier);
        
        if (pointerIndex !== -1) {
          const pointer = activePointers[pointerIndex];
          
          const totalDeltaX = touch.clientX - pointer.startX;
          const totalDeltaY = touch.clientY - pointer.startY;
          const totalDelta = Math.sqrt(totalDeltaX * totalDeltaX + totalDeltaY * totalDeltaY);
          
          if (totalDelta > dragThreshold) {
            hasMoved = true;
          }
          
          pointer.currentX = touch.clientX;
          pointer.currentY = touch.clientY;
        }
      }
    
      if (activePointers.length === 2 && isTouchZooming) {
        performPinchZoom();
      }
      else if (activePointers.length === 1 && isPanning && hasMoved) {
        const dx = activePointers[0].currentX - activePointers[0].startX;
        const dy = activePointers[0].currentY - activePointers[0].startY;
    
        treeContainer.scrollLeft = lastScrollLeft - dx;
        treeContainer.scrollTop = lastScrollTop - dy;
      }
    }
    
    function handleTouchEnd(e) {
      // Similar to your existing code
      e.preventDefault();
    
      if (longPressTimer) {
        clearTimeout(longPressTimer);
        longPressTimer = null;
      }
    
      const endingTouches = [];
      for (let i = 0; i < e.changedTouches.length; i++) {
        const touch = e.changedTouches[i];
        const pointerIndex = activePointers.findIndex(p => p.id === touch.identifier);
    
        if (pointerIndex !== -1) {
          endingTouches.push({
            touch: touch,
            pointer: activePointers[pointerIndex]
          });
          activePointers.splice(pointerIndex, 1);
        }
      }
    
      const touchDuration = Date.now() - touchStartTime;
      if (!hasMoved && touchDuration < 250) {
        for (const endingTouch of endingTouches) {
          if (endingTouch.pointer.touchedNode) {
            const nodeId = endingTouch.pointer.nodeId;
            if (nodeId) {
              debugLog('Node tapped:', nodeId);
              if (window.Flutter) {
                Flutter.postMessage(JSON.stringify({
                  type: 'nodeClick',
                  id: nodeId
                }));
              }
            }
          }
        }
      }
    
      if (activePointers.length === 0) {
        isPanning = false;
        isTouchZooming = false;
        initialDistance = 0;
        touchStartedOnNode = false;
      }
      else if (activePointers.length === 1) {
        isTouchZooming = false;
        isPanning = true;
        activePointers[0].startX = activePointers[0].currentX;
        activePointers[0].startY = activePointers[0].currentY;
        lastScrollLeft = treeContainer.scrollLeft;
        lastScrollTop = treeContainer.scrollTop;
      }
    }
    
    // Pinch zoom implementation
    function performPinchZoom() {
      if (activePointers.length !== 2) return;
      
      const currentDistance = getDistance(
        activePointers[0].currentX, activePointers[0].currentY,
        activePointers[1].currentX, activePointers[1].currentY
      );
    
      if (initialDistance <= 0) return;
      
      const centerX = (activePointers[0].currentX + activePointers[1].currentX) / 2;
      const centerY = (activePointers[0].currentY + activePointers[1].currentY) / 2;
      
      const containerRect = treeContainer.getBoundingClientRect();
      
      const contentX = (zoomStartScrollLeft + centerX - containerRect.left) / initialScale;
      const contentY = (zoomStartScrollTop + centerY - containerRect.top) / initialScale;
      
      const scaleRatio = currentDistance / initialDistance;
      const dampening = 0.6;
      const dampendScaleRatio = 1.0 + ((scaleRatio - 1.0) * dampening);
      
      let newScale = initialScale * dampendScaleRatio;
      newScale = Math.min(Math.max(0.1, newScale), 5.0);
      
      scale = newScale;
      updateScale();
      updateScaleInfo();
      
      const newScrollLeft = contentX * scale - (centerX - containerRect.left);
      const newScrollTop = contentY * scale - (centerY - containerRect.top);
      
      treeContainer.scrollLeft = newScrollLeft;
      treeContainer.scrollTop = newScrollTop;
    }

    // Calculate distance between two points
    function getDistance(x1, y1, x2, y2) {
      return Math.sqrt(Math.pow(x2 - x1, 2) + Math.pow(y2 - y1, 2));
    }

    // Handle mouse wheel for zoom
    function handleWheel(e) {
      e.preventDefault();

      // Determine the zoom direction
      const delta = e.deltaY < 0 ? 1.1 : 0.9;

      // Get position relative to viewport
      const rect = treeContainer.getBoundingClientRect();
      const mouseX = e.clientX - rect.left;
      const mouseY = e.clientY - rect.top;

      // Get scroll position before zoom
      const scrollX = treeContainer.scrollLeft;
      const scrollY = treeContainer.scrollTop;

      // Calculate content position under mouse
      const contentX = (scrollX + mouseX) / scale;
      const contentY = (scrollY + mouseY) / scale;

      // Calculate new scale with limits
      const newScale = Math.max(0.1, Math.min(5.0, scale * delta));

      // Update scale
      const scaleChange = newScale / scale;
      scale = newScale;
      updateScale();
      updateScaleInfo();

      // Calculate new scroll position to keep point under mouse
      treeContainer.scrollLeft = contentX * scale - mouseX;
      treeContainer.scrollTop = contentY * scale - mouseY;
    }

    // Update scale info display
    function updateScaleInfo() {
      scaleInfo.style.display = 'block';
      scaleInfo.innerText = "Zoom: " + Math.round(scale * 100) + "%";

      // Hide after 2 seconds
      setTimeout(() => {
        scaleInfo.style.display = 'none';
      }, 2000);
    }

    // Update scale transform
    function updateScale() {
      treeContent.style.transform = "scale(" + scale + ")";
    }

    // Initialize family tree with data
    function initializeFamilyTree(dataStr) {
      try {
        showLoading(true);

        familyData = JSON.parse(dataStr);

        if (!familyData || !familyData.nodes || familyData.nodes.length === 0) {
          showEmptyState('No family members found. Add your first family member to begin.');
          return;
        }

        rootNodeId = familyData.rootId;

        // Create node data lookup map for quick access
        familyData.nodes.forEach(node => {
          nodeDataMap[node.id] = node;
        });

        // Set up tree structure
        initializeTree();

        // Build and render the tree
        setTimeout(() => {
          buildFamilyTree();
          showLoading(false);

          if (window.Flutter) {
            Flutter.postMessage(JSON.stringify({
              type: 'ready'
            }));
          }
        }, 100); // Small delay to ensure UI updates
      } catch (error) {
        handleError(error);
        showEmptyState('Error loading family tree: ' + error.message);
        showLoading(false);
      }
    }

    function showLoading(show) {
      loadingIndicator.style.display = show ? 'flex' : 'none';
    }

    // Show empty state
    function showEmptyState(customMessage) {
      var message = customMessage || 'Your family tree is empty. Add family members to get started.';

      treeContent.innerHTML =
        '<div class="empty-state">' +
        '<div class="icon">👪</div>' +
        '<h2>No Family Members Yet</h2>' +
        '<p>' + message + '</p>' +
        '</div>';

      showLoading(false);

      if (window.Flutter) {
        Flutter.postMessage(JSON.stringify({
          type: 'ready'
        }));
      }
    }

    // Handle errors
    function handleError(error) {
      console.error('Error:', error);
      if (window.Flutter) {
        Flutter.postMessage(JSON.stringify({
          type: 'error',
          message: 'Error: ' + (error.message || error)
        }));
      }
    }

    // Calculate spacing based on node density
    function calculateAdaptiveSpacing() {
      // Get number of nodes in the tree
      const nodeCount = Object.keys(nodeDataMap).length;

      // Calculate density factor (more nodes = more spacing)
      let densityFactor = 1.0;

      if (nodeCount > 50) {
        densityFactor = 1.5;
      } else if (nodeCount > 30) {
        densityFactor = 1.3;
      } else if (nodeCount > 15) {
        densityFactor = 1.2;
      } else if (nodeCount > 8) {
        densityFactor = 1.1;
      }

      // Apply density factor to base spacing values
      LEVEL_VERTICAL_SPACING = BASE_LEVEL_VERTICAL_SPACING * densityFactor;
      SIBLING_SPACING = BASE_SIBLING_SPACING * densityFactor;
      SPOUSE_SPACING = BASE_SPOUSE_SPACING * densityFactor;
      CHILD_SPACING = BASE_CHILD_SPACING * densityFactor;
    }
    
    function buildFamilyTree() {
     // Clear container
     treeContent.innerHTML = '';

     // Reset all tracking structures
     Object.keys(nodeElements).forEach(key => delete nodeElements[key]);
     Object.keys(nodePositions).forEach(key => delete nodePositions[key]);
     Object.keys(nodeRelationships).forEach(key => delete nodeRelationships[key]);
     Object.keys(levelHeights).forEach(key => delete levelHeights[key]);
     Object.keys(nodeLevels).forEach(key => delete nodeLevels[key]);
     Object.keys(nodeSubtrees).forEach(key => delete nodeSubtrees[key]);
     Object.keys(levelNodes).forEach(key => delete levelNodes[key]);
     Object.keys(familyGroups).forEach(key => delete familyGroups[key]);

     processedNodes.clear();

     // Calculate adaptive spacing based on node density
     calculateAdaptiveSpacing();

     // Process relationships from links and node data
     processRelationships();

     // Infer additional relationships to ensure consistency
     inferRelationships();

     // Assign generation levels to all nodes
     assignGenerationLevels();

     // Layout the tree - horizontal specific implementation
     layoutNodesHorizontally();

     // Draw connections between nodes - horizontal specific
     drawHorizontalConnections();

     // Center on root node with a slight delay for rendering
     setTimeout(() => {
       centerOnNode(rootNodeId);
     }, 100);
   }

   // Process relationships - exact same code as vertical layout 
   function processRelationships() {
     // Create basic relationship structure for all nodes
     familyData.nodes.forEach(node => {
       nodeRelationships[node.id] = {
         parents: [],
         children: [],
         spouses: [],
         siblings: []
       };

       // Initialize from node data if available
       if (node.data) {
         if (node.data.parents && Array.isArray(node.data.parents)) {
           nodeRelationships[node.id].parents = [...node.data.parents];
         }
         if (node.data.children && Array.isArray(node.data.children)) {
           nodeRelationships[node.id].children = [...node.data.children];
         }
         if (node.data.spouses && Array.isArray(node.data.spouses)) {
           nodeRelationships[node.id].spouses = [...node.data.spouses];
         }
         if (node.data.siblings && Array.isArray(node.data.siblings)) {
           nodeRelationships[node.id].siblings = [...node.data.siblings];
         }
       }
     });

     // Process relationships from links with additional validation
     familyData.links.forEach(link => {
       const sourceId = parseInt(link.source);
       const targetId = parseInt(link.target);

       // Skip if either node doesn't exist
       if (!nodeDataMap[sourceId] || !nodeDataMap[targetId]) return;

       if (link.type === 'parent-child') {
         // Add parent-child relationship
         if (!nodeRelationships[sourceId].children.includes(targetId)) {
           nodeRelationships[sourceId].children.push(targetId);
         }
         if (!nodeRelationships[targetId].parents.includes(sourceId)) {
           nodeRelationships[targetId].parents.push(sourceId);
         }
         
         // Critical: Ensure child is NOT marked as sibling of parent
         const siblingIndex = nodeRelationships[sourceId].siblings.indexOf(targetId);
         if (siblingIndex !== -1) {
           nodeRelationships[sourceId].siblings.splice(siblingIndex, 1);
         }
         
         const parentSiblingIndex = nodeRelationships[targetId].siblings.indexOf(sourceId);
         if (parentSiblingIndex !== -1) {
           nodeRelationships[targetId].siblings.splice(parentSiblingIndex, 1);
         }
       } else if (link.type === 'marriage') {
         // Add spouse relationship (bidirectional)
         if (!nodeRelationships[sourceId].spouses.includes(targetId)) {
           nodeRelationships[sourceId].spouses.push(targetId);
         }
         if (!nodeRelationships[targetId].spouses.includes(sourceId)) {
           nodeRelationships[targetId].spouses.push(sourceId);
         }
         
         // Critical: Ensure spouse is NOT marked as sibling
         const siblingIndex = nodeRelationships[sourceId].siblings.indexOf(targetId);
         if (siblingIndex !== -1) {
           nodeRelationships[sourceId].siblings.splice(siblingIndex, 1);
         }
         
         const spouseSiblingIndex = nodeRelationships[targetId].siblings.indexOf(sourceId);
         if (spouseSiblingIndex !== -1) {
           nodeRelationships[targetId].siblings.splice(spouseSiblingIndex, 1);
         }
       } else if (link.type === 'sibling') {
         // Add sibling relationship (bidirectional)
         if (!nodeRelationships[sourceId].siblings.includes(targetId)) {
           nodeRelationships[sourceId].siblings.push(targetId);
         }
         if (!nodeRelationships[targetId].siblings.includes(sourceId)) {
           nodeRelationships[targetId].siblings.push(sourceId);
         }
         
         // Critical: Ensure sibling is NOT marked as spouse or child/parent
         const spouseIndex = nodeRelationships[sourceId].spouses.indexOf(targetId);
         if (spouseIndex !== -1) {
           nodeRelationships[sourceId].spouses.splice(spouseIndex, 1);
         }
         
         const childIndex = nodeRelationships[sourceId].children.indexOf(targetId);
         if (childIndex !== -1) {
           nodeRelationships[sourceId].children.splice(childIndex, 1);
         }
         
         const parentIndex = nodeRelationships[sourceId].parents.indexOf(targetId);
         if (parentIndex !== -1) {
           nodeRelationships[sourceId].parents.splice(parentIndex, 1);
         }
       }
     });
   }

   // Infer additional relationships - exact same code as vertical layout
   function inferRelationships() {
     // Track changes to avoid infinite loops
     let changed = true;
     while (changed) {
       changed = false;

       // Infer parent relationships from spouses
       Object.keys(nodeRelationships).forEach(nodeId => {
         nodeId = parseInt(nodeId);
         const rels = nodeRelationships[nodeId];

         // For each child, ensure spouse is also a parent
         rels.children.forEach(childId => {
           const childRels = nodeRelationships[childId];
           if (!childRels) return;

           // Check each spouse
           rels.spouses.forEach(spouseId => {
             const spouseRels = nodeRelationships[spouseId];
             if (!spouseRels) return;

             // Add parent-child relationship if missing
             if (!spouseRels.children.includes(childId)) {
               spouseRels.children.push(childId);
               changed = true;
             }

             if (!childRels.parents.includes(spouseId)) {
               childRels.parents.push(spouseId);
               changed = true;
             }
           });
         });
       });

       // Infer sibling relationships from common parents
       Object.keys(nodeRelationships).forEach(nodeId => {
         nodeId = parseInt(nodeId);
         const rels = nodeRelationships[nodeId];

         // Get all parents
         const parents = [...rels.parents];

         parents.forEach(parentId => {
           const parentRels = nodeRelationships[parentId];
           if (!parentRels) return;

           // Get all other children of this parent
           parentRels.children.forEach(siblingId => {
             if (siblingId === nodeId) return; // Skip self

             // Add sibling relationship if missing
             if (!rels.siblings.includes(siblingId)) {
               rels.siblings.push(siblingId);
               changed = true;
             }

             // Ensure bidirectional relationship
             const siblingRels = nodeRelationships[siblingId];
             if (siblingRels && !siblingRels.siblings.includes(nodeId)) {
               siblingRels.siblings.push(nodeId);
               changed = true;
             }
           });
         });
       });

       // Connect siblings to both parents
       Object.keys(nodeRelationships).forEach(nodeId => {
         nodeId = parseInt(nodeId);
         const rels = nodeRelationships[nodeId];

         // For each sibling, check all parents
         rels.siblings.forEach(siblingId => {
           const siblingRels = nodeRelationships[siblingId];
           if (!siblingRels) return;

           // Get all parents from both sides
           const allParents = new Set([...rels.parents, ...siblingRels.parents]);

           // Ensure both share all parents
           allParents.forEach(parentId => {
             const parentRels = nodeRelationships[parentId];
             if (!parentRels) return;

             // Add parent-child relationship if missing for node
             if (!rels.parents.includes(parentId)) {
               rels.parents.push(parentId);
               changed = true;
             }

             // Add child to parent if missing
             if (!parentRels.children.includes(parseInt(nodeId))) {
               parentRels.children.push(parseInt(nodeId));
               changed = true;
             }

             // Add parent-child relationship if missing for sibling
             if (!siblingRels.parents.includes(parentId)) {
               siblingRels.parents.push(parentId);
               changed = true;
             }

             // Add sibling to parent if missing
             if (!parentRels.children.includes(parseInt(siblingId))) {
               parentRels.children.push(parseInt(siblingId));
               changed = true;
             }
           });
         });
       });
     }
   }

   // Assign generation levels - same concept but need to track vertical position
   function assignGenerationLevels() {
     // Start with the root node at level 0
     nodeLevels[rootNodeId] = 0;

     // Set up queue for breadth-first traversal
     const queue = [{ id: rootNodeId, level: 0 }];
     const visited = new Set([rootNodeId]);

     // Process all connected nodes
     while (queue.length > 0) {
       const { id, level } = queue.shift();
       const rels = nodeRelationships[id];

       if (!rels) continue;

       // Add to level tracking
       if (!levelNodes[level]) {
         levelNodes[level] = [];
       }
       levelNodes[level].push(id);

       // Process parents (level - 1) - to the left in horizontal layout
       rels.parents.forEach(parentId => {
         if (!visited.has(parentId)) {
           nodeLevels[parentId] = level - 1;
           visited.add(parentId);
           queue.push({ id: parentId, level: level - 1 });
         }
       });

       // Process spouses (same level)
       rels.spouses.forEach(spouseId => {
         if (!visited.has(spouseId)) {
           nodeLevels[spouseId] = level;
           visited.add(spouseId);
           queue.push({ id: spouseId, level });
         }
       });

       // Process siblings (same level)
       rels.siblings.forEach(siblingId => {
         if (!visited.has(siblingId)) {
           nodeLevels[siblingId] = level;
           visited.add(siblingId);
           queue.push({ id: siblingId, level });
         }
       });

       // Process children (level + 1) - to the right in horizontal layout
       rels.children.forEach(childId => {
         // Always set children one level below parent
         nodeLevels[childId] = level + 1;

         // Only add to queue if not already visited
         if (!visited.has(childId)) {
           visited.add(childId);
           queue.push({ id: childId, level: level + 1 });
         }
       });
     }

     // Find min and max levels to normalize
     const levels = Object.values(nodeLevels);
     const minLevel = Math.min(...levels);
     const maxLevel = Math.max(...levels);

     // Calculate horizontal positions for each level in horizontal layout
     for (let level = minLevel; level <= maxLevel; level++) {
       // Position levels evenly with spacing between them
       levelHeights[level] = 300 + (level - minLevel) * CHILD_SPACING * 1.5;
     }
   }

   // Layout nodes horizontally - completely different from vertical layout
   function layoutNodesHorizontally() {
     // Position the root node
     const rootX = levelHeights[nodeLevels[rootNodeId]];
     const rootY = contentMidpointY - NODE_HEIGHT / 2;
     
     // Create the root node
     createNodeElement(rootNodeId, rootX, rootY);
     
     // Track used vertical space per level to avoid overlaps
     const verticalSpaceByLevel = {};
     
     // First layout spouse nodes below the root
     layoutHorizontalSpouses(rootNodeId, verticalSpaceByLevel);
     
     // Layout siblings above and below the root
     layoutHorizontalSiblings(rootNodeId, verticalSpaceByLevel);
     
     // Layout parent nodes to the left
     layoutHorizontalParents(rootNodeId, verticalSpaceByLevel);
     
     // Layout children to the right
     layoutHorizontalDescendants(rootNodeId, verticalSpaceByLevel);
   }

   // Layout spouses vertically below node in horizontal layout
   function layoutHorizontalSpouses(nodeId, verticalSpaceByLevel) {
     if (!nodePositions[nodeId]) return;
     
     const rels = nodeRelationships[nodeId];
     if (!rels || !rels.spouses || rels.spouses.length === 0) return;
     
     const level = nodeLevels[nodeId];
     const nodePos = nodePositions[nodeId];
     
     // Initialize level tracking if needed
     if (!verticalSpaceByLevel[level]) {
       verticalSpaceByLevel[level] = [];
     }
     
     // Add current node position to used space
     verticalSpaceByLevel[level].push({
       start: nodePos.y,
       end: nodePos.y + NODE_HEIGHT,
       id: nodeId
     });
     
     // Get unpositioned spouses 
     const unpositionedSpouses = rels.spouses.filter(id => !nodePositions[id]);
     if (unpositionedSpouses.length === 0) return;
     
     // Position spouses below the node
     let nextY = nodePos.y + NODE_HEIGHT + SPOUSE_SPACING;
     
     // Position spouses in sequence
     unpositionedSpouses.forEach(spouseId => {
       // Check for overlaps
       while (isVerticalPositionOverlapping(nextY, NODE_HEIGHT, verticalSpaceByLevel[level])) {
         nextY += NODE_HEIGHT + (SPOUSE_SPACING / 2);
       }
       
       // Position the spouse at same X but below
       createNodeElement(spouseId, nodePos.x, nextY);
       
       // Add to used space
       verticalSpaceByLevel[level].push({
         start: nextY,
         end: nextY + NODE_HEIGHT,
         id: spouseId
       });
       
       // Move down for next spouse
       nextY += NODE_HEIGHT + SPOUSE_SPACING;
     });
   }

   // Layout siblings above and below node in horizontal layout
   function layoutHorizontalSiblings(nodeId, verticalSpaceByLevel) {
     if (!nodePositions[nodeId]) return;
     
     const rels = nodeRelationships[nodeId];
     if (!rels || !rels.siblings || rels.siblings.length === 0) return;
     
     const level = nodeLevels[nodeId];
     const nodePos = nodePositions[nodeId];
     
     // Initialize level tracking if needed
     if (!verticalSpaceByLevel[level]) {
       verticalSpaceByLevel[level] = [];
     }
     
     // Get unpositioned siblings
     const unpositionedSiblings = rels.siblings.filter(id => !nodePositions[id]);
     if (unpositionedSiblings.length === 0) return;
     
     // Sort siblings by ID for consistent layout
     unpositionedSiblings.sort((a, b) => a - b);
     
     // Initialize positions for alternating above/below placement
     let topY = nodePos.y - SIBLING_SPACING - NODE_HEIGHT;
     let bottomY = nodePos.y + NODE_HEIGHT + SIBLING_SPACING;
     
     // Root node gets special handling - alternating siblings
     if (nodeId === rootNodeId) {
       // Track siblings for recursive processing
       const topSiblings = [];
       const bottomSiblings = [];
       
       // Alternate siblings above and below
       for (let i = 0; i < unpositionedSiblings.length; i++) {
         const siblingId = unpositionedSiblings[i];
         
         // Skip if already positioned
         if (nodePositions[siblingId]) continue;
         
         if (i % 2 === 0) {
           // Even indices go above
           while (isVerticalPositionOverlapping(topY, NODE_HEIGHT, verticalSpaceByLevel[level])) {
             topY -= NODE_HEIGHT + (SIBLING_SPACING / 2);
           }
           
           // Create at same X, above
           createNodeElement(siblingId, nodePos.x, topY);
           
           // Add to used space
           verticalSpaceByLevel[level].push({
             start: topY,
             end: topY + NODE_HEIGHT,
             id: siblingId
           });
           
           topSiblings.push(siblingId);
           
           // Move up for next top sibling
           topY -= NODE_HEIGHT + SIBLING_SPACING;
         } else {
           // Odd indices go below
           while (isVerticalPositionOverlapping(bottomY, NODE_HEIGHT, verticalSpaceByLevel[level])) {
             bottomY += NODE_HEIGHT + (SIBLING_SPACING / 2);
           }
           
           // Create at same X, below
           createNodeElement(siblingId, nodePos.x, bottomY);
           
           // Add to used space
           verticalSpaceByLevel[level].push({
             start: bottomY,
             end: bottomY + NODE_HEIGHT,
             id: siblingId
           });
           
           bottomSiblings.push(siblingId);
           
           // Move down for next bottom sibling
           bottomY += NODE_HEIGHT + SIBLING_SPACING;
         }
       }
       
       // Process relationships for positioned siblings
       [...topSiblings, ...bottomSiblings].forEach(siblingId => {
         // Process this sibling's spouses
         layoutHorizontalSpouses(siblingId, verticalSpaceByLevel);
         
         // Layout sibling's children
         layoutHorizontalDescendants(siblingId, verticalSpaceByLevel);
         
         // Layout sibling's parents if needed (usually uncommon)
         layoutHorizontalParents(siblingId, verticalSpaceByLevel);
       });
     } 
     // For non-root nodes, just place siblings in available space
     else {
       // Check how much space is available above vs below
       const spaceAbove = nodePos.y; 
       const spaceBelow = 20000 - (nodePos.y + NODE_HEIGHT);
       
       // Choose direction with more space
       let nextY = spaceBelow > spaceAbove ? bottomY : topY;
       const increment = spaceBelow > spaceAbove ? 1 : -1; // 1 for down, -1 for up
       
       unpositionedSiblings.forEach(siblingId => {
         // Check for overlaps
         while (isVerticalPositionOverlapping(nextY, NODE_HEIGHT, verticalSpaceByLevel[level])) {
           nextY += (NODE_HEIGHT + SIBLING_SPACING/2) * increment;
         }
         
         // Create node at same X, different Y
         createNodeElement(siblingId, nodePos.x, nextY);
         
         // Add to used space
         verticalSpaceByLevel[level].push({
           start: nextY,
           end: nextY + NODE_HEIGHT,
           id: siblingId
         });
         
         // Process relationships
         layoutHorizontalSpouses(siblingId, verticalSpaceByLevel);
         layoutHorizontalDescendants(siblingId, verticalSpaceByLevel);
         layoutHorizontalParents(siblingId, verticalSpaceByLevel);
         
         // Move for next sibling
         nextY += (NODE_HEIGHT + SIBLING_SPACING) * increment;
       });
     }
   }

   // Layout parents to the left in horizontal layout
   function layoutHorizontalParents(nodeId, verticalSpaceByLevel) {
     if (!nodePositions[nodeId]) return;
     
     const rels = nodeRelationships[nodeId];
     if (!rels || !rels.parents || rels.parents.length === 0) return;
     
     const nodePos = nodePositions[nodeId];
     
     // Parents are at a lower (more negative) level for horizontal layout
     const level = nodeLevels[nodeId] - 1;
     
     // Initialize level tracking if needed
     if (!verticalSpaceByLevel[level]) {
       verticalSpaceByLevel[level] = [];
     }
     
     // Get parents that need positioning
     const parents = rels.parents.filter(id => !nodePositions[id]);
     if (parents.length === 0) return;
     
     // Calculate parent X position (to the left)
     const parentX = levelHeights[level];
     
     // For a single parent, center vertically with child
     if (parents.length === 1) {
       const parentId = parents[0];
       
       // Position the parent 
       createNodeElement(parentId, parentX, nodePos.y);
       
       // Add to used space
       verticalSpaceByLevel[level].push({
         start: nodePos.y,
         end: nodePos.y + NODE_HEIGHT,
         id: parentId
       });
       
       // Layout parent's relationships
       layoutHorizontalSpouses(parentId, verticalSpaceByLevel);
       layoutHorizontalSiblings(parentId, verticalSpaceByLevel);
       layoutHorizontalParents(parentId, verticalSpaceByLevel);
     }
     // For multiple parents, distribute them vertically
     else {
       // Calculate total height needed
       const totalHeight = parents.length * NODE_HEIGHT + (parents.length - 1) * SPOUSE_SPACING;
       
       // Center point to distribute parents around
       const centerY = nodePos.y + NODE_HEIGHT / 2;
       let startY = centerY - totalHeight / 2;
       
       // Position each parent
       parents.forEach(parentId => {
         // Check for overlaps
         while (isVerticalPositionOverlapping(startY, NODE_HEIGHT, verticalSpaceByLevel[level])) {
           startY += NODE_HEIGHT / 2;
         }
         
         // Create the parent node
         createNodeElement(parentId, parentX, startY);
         
         // Add to used space
         verticalSpaceByLevel[level].push({
           start: startY,
           end: startY + NODE_HEIGHT,
           id: parentId
         });
         
         // Layout parent's relationships
         layoutHorizontalSpouses(parentId, verticalSpaceByLevel);
         layoutHorizontalSiblings(parentId, verticalSpaceByLevel);
         layoutHorizontalParents(parentId, verticalSpaceByLevel);
         
         // Move down for next parent
         startY += NODE_HEIGHT + SPOUSE_SPACING;
       });
     }
   }

   // Layout children to the right in horizontal layout
   function layoutHorizontalDescendants(nodeId, verticalSpaceByLevel) {
     if (!nodePositions[nodeId]) return;
     
     const rels = nodeRelationships[nodeId];
     if (!rels || !rels.children || rels.children.length === 0) return;
     
     // Get spouse IDs to find shared children
     const spouseIds = rels.spouses || [];
     
     // Group children by whether they're shared with spouses
     const childGroups = {};
     
     // Initialize with all children assigned to this node
     childGroups[nodeId] = [...rels.children];
     
     // For each spouse that shares children, create separate groups
     spouseIds.forEach(spouseId => {
       if (!nodePositions[spouseId]) return;
       
       const spouseRels = nodeRelationships[spouseId];
       if (!spouseRels || !spouseRels.children) return;
       
       // Find shared children
       const sharedChildren = childGroups[nodeId].filter(childId =>
         spouseRels.children.includes(childId)
       );
       
       if (sharedChildren.length > 0) {
         // Create a parent pair group
         const pairKey = [nodeId, spouseId].sort().join('-');
         childGroups[pairKey] = sharedChildren;
         
         // Remove shared children from individual parent groups
         childGroups[nodeId] = childGroups[nodeId].filter(childId =>
           !sharedChildren.includes(childId)
         );
       }
     });
     
     // Now layout each child group
     Object.keys(childGroups).forEach(groupKey => {
       const children = childGroups[groupKey].filter(id => !nodePositions[id]);
       if (children.length === 0) return;
       
       // Determine parent node(s) positions
       let parentCenterY, parentPositions;
       const nodePos = nodePositions[nodeId];
       
       if (groupKey.includes('-')) {
         // This is a parent pair group - need to find center between spouses
         const parentIds = groupKey.split('-').map(id => parseInt(id));
         parentPositions = parentIds.map(id => nodePositions[id]).filter(Boolean);
         
         if (parentPositions.length === 0) return;
         
         // Calculate center point between vertically arranged parents
         const topParent = parentPositions.reduce((top, pos) =>
           pos.y < top.y ? pos : top, parentPositions[0]
         );
         
         const bottomParent = parentPositions.reduce((bottom, pos) =>
           pos.y > bottom.y ? pos : bottom, parentPositions[0]
         );
         
         parentCenterY = topParent.y + (bottomParent.y + NODE_HEIGHT - topParent.y) / 2;
       } else {
         // Single parent
         parentCenterY = nodePos.y + NODE_HEIGHT / 2;
       }
       
       // Get the first parent ID from the group key
       const firstParentId = groupKey.includes('-') ?
         parseInt(groupKey.split('-')[0]) : parseInt(groupKey);
       
       // Children are at a higher level
       const childLevel = nodeLevels[firstParentId] + 1;
       const childX = levelHeights[childLevel];
       
       // Initialize level tracking if needed
       if (!verticalSpaceByLevel[childLevel]) {
         verticalSpaceByLevel[childLevel] = [];
       }
       
       // For a single child, center vertically with parent
       if (children.length === 1) {
         const childId = children[0];
         const childY = parentCenterY - NODE_HEIGHT / 2;
         
         // Check for overlap
         let finalY = childY;
         while (isVerticalPositionOverlapping(finalY, NODE_HEIGHT, verticalSpaceByLevel[childLevel])) {
           finalY += NODE_HEIGHT / 2;
         }
         
         // Position the child
         createNodeElement(childId, childX, finalY);
         
         // Add to used space
         verticalSpaceByLevel[childLevel].push({
           start: finalY,
           end: finalY + NODE_HEIGHT,
           id: childId
         });
         
         // Process child's relationships
         layoutHorizontalSpouses(childId, verticalSpaceByLevel);
         layoutHorizontalSiblings(childId, verticalSpaceByLevel);
         layoutHorizontalDescendants(childId, verticalSpaceByLevel);
       }
       // For multiple children, distribute vertically
       else {
         // Calculate total height needed
         const totalHeight = children.length * NODE_HEIGHT + (children.length - 1) * SIBLING_SPACING;
         
         // Start position to center children around parent
         let startY = parentCenterY - totalHeight / 2;
         
         // Position each child
         children.forEach(childId => {
           // Check for overlaps
           while (isVerticalPositionOverlapping(startY, NODE_HEIGHT, verticalSpaceByLevel[childLevel])) {
             startY += NODE_HEIGHT / 2;
           }
           
           // Create the child node
           createNodeElement(childId, childX, startY);
           
           // Add to used space
           verticalSpaceByLevel[childLevel].push({
             start: startY,
             end: startY + NODE_HEIGHT,
             id: childId
           });
           
           // Process child's relationships
           layoutHorizontalSpouses(childId, verticalSpaceByLevel);
           layoutHorizontalSiblings(childId, verticalSpaceByLevel);
           layoutHorizontalDescendants(childId, verticalSpaceByLevel);
           
           // Move down for next child
           startY += NODE_HEIGHT + SIBLING_SPACING;
         });
       }
     });
   }

   // Check for vertical position overlaps
   function isVerticalPositionOverlapping(y, height, usedPositions) {
     if (!usedPositions || usedPositions.length === 0) return false;
     
     const end = y + height;
     
     // Add small buffer for spacing
     return usedPositions.some(pos => {
       return (y < pos.end + 2 && end > pos.start - 2);
     });
   }

   // Create a node element - same as vertical layout but used for horizontal layout too
   function createNodeElement(nodeId, x, y) {
     // Prevent duplicate node creation
     if (nodePositions[nodeId] || nodeElements[nodeId]) return null;
     const node = nodeDataMap[nodeId];
     if (!node) return null;

     const nodeElement = document.createElement('div');
     nodeElement.className = 'node';
     if (node.gender === 'female') {
       nodeElement.classList.add('female');
     }
     if (nodeId == rootNodeId) {
       nodeElement.classList.add('root');
     }
     nodeElement.id = 'node-' + nodeId;
     nodeElement.dataset.id = nodeId;

     // Position the node
     nodeElement.style.left = x + 'px';
     nodeElement.style.top = y + 'px';

     // Create image container
     const imageDiv = document.createElement('div');
     imageDiv.className = 'node-image';

     if (node.image) {
       const img = document.createElement('img');
       img.alt = node.name;
       img.src = node.image;
       img.crossOrigin = "anonymous";

       // Process image URL
       let imgUrl = node.image;

       // Add proper protocol and domain if needed
       if (imgUrl.startsWith('//')) {
         imgUrl = 'https:' + imgUrl;
       } else if (imgUrl.startsWith('/')) {
       imgUrl = 'https://ec2-13-203-180-35.ap-south-1.compute.amazonaws.com:7000' + imgUrl;
       }

       img.crossOrigin = "anonymous";
       img.src = imgUrl;

       // Handle image load errors
       img.onerror = function() {
         console.error('Failed to load image:', imgUrl);
         imageDiv.innerHTML = node.gender === 'female' ? '👩' : '👨';
       };
       imageDiv.appendChild(img);
     } else {
       // Default emoji based on gender
       imageDiv.innerHTML = node.gender === 'female' ? '👩' : '👨';
     }

     // Create details container
     const detailsDiv = document.createElement('div');
     detailsDiv.className = 'node-details';

     const nameDiv = document.createElement('div');
     nameDiv.className = 'node-name';
     nameDiv.textContent = node.name;
     nameDiv.title = node.name;

     const dateDiv = document.createElement('div');
     dateDiv.className = 'node-date';
     dateDiv.textContent = node.data?.birthDate || 'No birth date';

     detailsDiv.appendChild(nameDiv);
     detailsDiv.appendChild(dateDiv);

     nodeElement.appendChild(imageDiv);
     nodeElement.appendChild(detailsDiv);

     // Add click handler
     nodeElement.addEventListener('click', function(event) {
       if (window.Flutter) {
         Flutter.postMessage(JSON.stringify({
           type: 'nodeClick',
           id: node.id
         }));
       }
       event.stopPropagation();
     });

     // Add long-press and right-click to set as root
     let timer;

     nodeElement.addEventListener('contextmenu', function(event) {
       event.preventDefault();
       rootNodeId = node.id;
       buildFamilyTree();
     });

     nodeElement.addEventListener('touchstart', function(event) {
       timer = setTimeout(function() {
         rootNodeId = node.id;
         buildFamilyTree();
       }, 800);
     });

     nodeElement.addEventListener('touchend', function() {
       clearTimeout(timer);
     });

     nodeElement.addEventListener('touchmove', function() {
       clearTimeout(timer);
     });

     // Add to tree and cache
     treeContent.appendChild(nodeElement);
     nodeElements[nodeId] = nodeElement;
     nodePositions[nodeId] = { x, y };

     return nodeElement;
   }

   // Draw connections for horizontal layout
   function drawHorizontalConnections() {
     // Track processed connections to avoid duplicates
     const processedSpouseConnections = new Set();
     const processedParentChildConnections = new Set();
     const processedSiblingConnections = new Set();
     
     // Process parent-child connections
     Object.keys(nodePositions).forEach(parentId => {
       parentId = parseInt(parentId);
       const rels = nodeRelationships[parentId];
       if (!rels || !rels.children || rels.children.length === 0) return;
       
       // Get positioned children
       const children = rels.children.filter(id => nodePositions[id]);
       if (children.length === 0) return;
       
       // Check for spouse pairs with shared children
       const spouses = rels.spouses.filter(id => nodePositions[id]);
       
       // For each spouse, find shared children and draw connections
       spouses.forEach(spouseId => {
         const spouseRels = nodeRelationships[spouseId];
         if (!spouseRels || !spouseRels.children) return;
         
         // Find shared children between both parents
         const sharedChildren = children.filter(id => spouseRels.children.includes(id));
         if (sharedChildren.length === 0) return;
         
         // Create a unique key for this parent pair
         const pairKey = [parentId, spouseId].sort().join('-');
         if (processedParentChildConnections.has(pairKey)) return;
         processedParentChildConnections.add(pairKey);
         
         // Draw connections from parent pair to children
         drawHorizontalParentPairToChildrenConnections(parentId, spouseId, sharedChildren);
       });
       
       // Process children not shared with any spouse
       const nonSharedChildren = children.filter(childId => {
         return !spouses.some(spouseId => {
           const pairKey = [parentId, spouseId].sort().join('-');
           return processedParentChildConnections.has(pairKey) &&
                  nodeRelationships[spouseId]?.children.includes(childId);
         });
       });
       
       if (nonSharedChildren.length > 0) {
         // Draw connections from single parent to children
         drawHorizontalParentToChildrenConnections(parentId, nonSharedChildren);
       }
     });
     
     // Process spouse connections (vertical in horizontal layout)
     Object.keys(nodePositions).forEach(nodeId => {
       nodeId = parseInt(nodeId);
       if (!nodePositions[nodeId]) return;
       
       const rels = nodeRelationships[nodeId];
       if (!rels || !rels.spouses || rels.spouses.length === 0) return;
       
       // Sort spouses by vertical position
       const spouses = rels.spouses
         .filter(id => nodePositions[id])
         .sort((a, b) => nodePositions[a].y - nodePositions[b].y);
       
       if (spouses.length === 0) return;
       
       // Draw vertical connections between spouses
       let previousId = nodeId;
       
       spouses.forEach(spouseId => {
         const marriagePair = [previousId, spouseId].sort();
         const marriageKey = marriagePair.join('-');
         
         if (processedSpouseConnections.has(marriageKey)) return;
         processedSpouseConnections.add(marriageKey);
         
         // Draw vertical spouse connector
         drawHorizontalSpouseConnection(previousId, spouseId);
         
         // Update for chaining multiple spouses
         previousId = spouseId;
       });
     });
     
     // Process sibling connections with dotted lines
     Object.keys(nodePositions).forEach(nodeId => {
       nodeId = parseInt(nodeId);
       if (!nodePositions[nodeId]) return;
       
       const rels = nodeRelationships[nodeId];
       if (!rels || !rels.siblings || rels.siblings.length === 0) return;
       
       const siblings = rels.siblings.filter(id => nodePositions[id]);
       
       // Draw sibling connections
       siblings.forEach(siblingId => {
         // Ensure consistent processing order
         const siblingPair = [nodeId, siblingId].sort();
         const siblingKey = siblingPair.join('-');
         
         // Skip if already processed
         if (processedSiblingConnections.has(siblingKey)) return;
         processedSiblingConnections.add(siblingKey);
         
         // Draw sibling connection (vertical dotted line in horizontal layout)
         drawHorizontalSiblingConnection(nodeId, siblingId);
       });
     });
   }

   // Draw connections from parent pair to children in horizontal layout
   function drawHorizontalParentPairToChildrenConnections(parentId, spouseId, childrenIds) {
     if (!nodePositions[parentId] || !nodePositions[spouseId]) return;
     
     const parentPos = nodePositions[parentId];
     const spousePos = nodePositions[spouseId];
     
     // Get right edge of parent node
     const parentRight = parentPos.x + NODE_WIDTH;
     
     // Calculate vertical midpoint between parents
     const topParent = parentPos.y < spousePos.y ? parentPos : spousePos;
     const bottomParent = parentPos.y >= spousePos.y ? parentPos : spousePos;
     const parentMidY = topParent.y + (bottomParent.y + NODE_HEIGHT - topParent.y) / 2;
     
     // Get positioned children, sorted by vertical position
     const sortedChildren = childrenIds
       .map(id => ({ id, pos: nodePositions[id] }))
       .filter(child => child.pos) // Ensure position exists
       .sort((a, b) => a.pos.y - b.pos.y);
     
     if (sortedChildren.length === 0) return;
     
     // Get topmost and bottommost children
     const topChild = sortedChildren[0];
     const bottomChild = sortedChildren[sortedChildren.length - 1];
     
     // Get dimensions
     const childLeft = Math.min(...sortedChildren.map(child => child.pos.x));
     const topChildMidY = topChild.pos.y + NODE_HEIGHT / 2;
     const bottomChildMidY = bottomChild.pos.y + NODE_HEIGHT / 2;
     
     // Calculate horizontal midpoint for connection
     const horizontalMidX = parentRight + (childLeft - parentRight) / 2;
     
     // Draw horizontal connector from parent to midpoint
     const horizontalConnector = document.createElement('div');
     horizontalConnector.className = 'connector horizontal-connector';
     horizontalConnector.style.left = parentRight + 'px';
     horizontalConnector.style.top = parentMidY + 'px';
     horizontalConnector.style.width = (horizontalMidX - parentRight) + 'px';
     treeContent.appendChild(horizontalConnector);
     
     // For multiple children, need a vertical connector
     if (sortedChildren.length > 1) {
       // Draw vertical connector connecting all children
       const verticalConnector = document.createElement('div');
       verticalConnector.className = 'connector vertical-connector';
       verticalConnector.style.left = horizontalMidX + 'px';
       verticalConnector.style.top = topChildMidY + 'px';
       verticalConnector.style.height = (bottomChildMidY - topChildMidY) + 'px';
       treeContent.appendChild(verticalConnector);
       
       // Draw horizontal lines to each child
       sortedChildren.forEach(child => {
         const childMidY = child.pos.y + NODE_HEIGHT / 2;
         
         const childConnector = document.createElement('div');
         childConnector.className = 'connector horizontal-connector';
         childConnector.style.left = horizontalMidX + 'px';
         childConnector.style.top = childMidY + 'px';
         childConnector.style.width = (child.pos.x - horizontalMidX) + 'px';
         treeContent.appendChild(childConnector);
       });
     } else {
       // For single child, check if we need a vertical offset
       const childMidY = topChild.pos.y + NODE_HEIGHT / 2;
       
       if (Math.abs(parentMidY - childMidY) < 5) {
         // Child is aligned with parent midpoint, just extend horizontal line
         horizontalConnector.style.width = (childLeft - parentRight) + 'px';
       } else {
         // Child is offset vertically, draw L-shaped connection
         const verticalConnector = document.createElement('div');
         verticalConnector.className = 'connector vertical-connector';
         verticalConnector.style.left = horizontalMidX + 'px';
         verticalConnector.style.top = Math.min(parentMidY, childMidY) + 'px';
         verticalConnector.style.height = Math.abs(parentMidY - childMidY) + 'px';
         treeContent.appendChild(verticalConnector);
         
         const childConnector = document.createElement('div');
         childConnector.className = 'connector horizontal-connector';
         childConnector.style.left = horizontalMidX + 'px';
         childConnector.style.top = childMidY + 'px';
         childConnector.style.width = (childLeft - horizontalMidX) + 'px';
         treeContent.appendChild(childConnector);
       }
     }
   }

   // Draw connections from a single parent to children in horizontal layout
   function drawHorizontalParentToChildrenConnections(parentId, childrenIds) {
     const parentPos = nodePositions[parentId];
     if (!parentPos) return;
     
     // Calculate parent's right center
     const parentMidY = parentPos.y + NODE_HEIGHT / 2;
     const parentRight = parentPos.x + NODE_WIDTH;
     
     // Get child positions, sorted by y-coordinate
     const sortedChildren = childrenIds
       .map(id => ({ id, pos: nodePositions[id] }))
       .filter(child => child.pos) // Ensure position exists
       .sort((a, b) => a.pos.y - b.pos.y);
     
     if (sortedChildren.length === 0) return;
     
     // Get dimensions
     const childLeft = Math.min(...sortedChildren.map(child => child.pos.x));
     const topChild = sortedChildren[0];
     const bottomChild = sortedChildren[sortedChildren.length - 1];
     const topChildMidY = topChild.pos.y + NODE_HEIGHT / 2;
     const bottomChildMidY = bottomChild.pos.y + NODE_HEIGHT / 2;
     
     // Calculate horizontal midpoint
     const horizontalMidX = parentRight + (childLeft - parentRight) / 2;
     
     // Draw horizontal connector from parent
     const horizontalConnector = document.createElement('div');
     horizontalConnector.className = 'connector horizontal-connector';
     horizontalConnector.style.left = parentRight + 'px';
     horizontalConnector.style.top = parentMidY + 'px';
     
     // For multiple children, draw vertical connector
     if (sortedChildren.length > 1) {
       horizontalConnector.style.width = (horizontalMidX - parentRight) + 'px';
       treeContent.appendChild(horizontalConnector);
       
       // Draw vertical connector connecting all children
       const verticalConnector = document.createElement('div');
       verticalConnector.className = 'connector vertical-connector';
       verticalConnector.style.left = horizontalMidX + 'px';
       verticalConnector.style.top = topChildMidY + 'px';
       verticalConnector.style.height = (bottomChildMidY - topChildMidY) + 'px';
       treeContent.appendChild(verticalConnector);
       
       // Draw horizontal lines to each child
       sortedChildren.forEach(child => {
         const childMidY = child.pos.y + NODE_HEIGHT / 2;
         
         const childConnector = document.createElement('div');
         childConnector.className = 'connector horizontal-connector';
         childConnector.style.left = horizontalMidX + 'px';
         childConnector.style.top = childMidY + 'px';
         childConnector.style.width = (child.pos.x - horizontalMidX) + 'px';
         treeContent.appendChild(childConnector);
       });
     } else {
       // For single child, check if we need a vertical offset
       const childMidY = topChild.pos.y + NODE_HEIGHT / 2;
       
       if (Math.abs(parentMidY - childMidY) < 5) {
         // Direct horizontal connection
         horizontalConnector.style.width = (childLeft - parentRight) + 'px';
         treeContent.appendChild(horizontalConnector);
       } else {
         // L-shaped connection
         horizontalConnector.style.width = (horizontalMidX - parentRight) + 'px';
         treeContent.appendChild(horizontalConnector);
         
         const verticalConnector = document.createElement('div');
         verticalConnector.className = 'connector vertical-connector';
         verticalConnector.style.left = horizontalMidX + 'px';
         verticalConnector.style.top = Math.min(parentMidY, childMidY) + 'px';
         verticalConnector.style.height = Math.abs(parentMidY - childMidY) + 'px';
         treeContent.appendChild(verticalConnector);
         
         const childConnector = document.createElement('div');
         childConnector.className = 'connector horizontal-connector';
         childConnector.style.left = horizontalMidX + 'px';
         childConnector.style.top = childMidY + 'px';
         childConnector.style.width = (child.pos.x - horizontalMidX) + 'px';
         treeContent.appendChild(childConnector);
       }
     }
   }

   // Draw spouse connections (vertical in horizontal layout)
   function drawHorizontalSpouseConnection(personId, spouseId) {
     const personPos = nodePositions[personId];
     const spousePos = nodePositions[spouseId];
     
     if (!personPos || !spousePos) return;
     
     // Determine top and bottom nodes
     let topNode, bottomNode;
     
     if (personPos.y < spousePos.y) {
       topNode = { id: personId, pos: personPos };
       bottomNode = { id: spouseId, pos: spousePos };
     } else {
       topNode = { id: spouseId, pos: spousePos };
       bottomNode = { id: personId, pos: personPos };
     }
     
     // Calculate midpoints
     const topMidX = topNode.pos.x + NODE_WIDTH / 2;
     const bottomMidX = bottomNode.pos.x + NODE_WIDTH / 2;
     
     // Draw vertical connector at middle X if aligned, otherwise draw with a horizontal segment
     if (Math.abs(topMidX - bottomMidX) < 5) {
       // Vertically aligned - straight line
       const connector = document.createElement('div');
       connector.className = 'connector marriage-connector vertical-connector';
       connector.style.left = topMidX + 'px';
       connector.style.top = (topNode.pos.y + NODE_HEIGHT) + 'px';
       connector.style.height = (bottomNode.pos.y - (topNode.pos.y + NODE_HEIGHT)) + 'px';
       treeContent.appendChild(connector);
     } else {
       // Not aligned - T-shape with horizontal connector
       const midY = topNode.pos.y + NODE_HEIGHT + (bottomNode.pos.y - (topNode.pos.y + NODE_HEIGHT)) / 2;
       
       // Top vertical segment
       const topConnector = document.createElement('div');
       topConnector.className = 'connector vertical-connector';
       topConnector.style.left = topMidX + 'px';
       topConnector.style.top = (topNode.pos.y + NODE_HEIGHT) + 'px';
       topConnector.style.height = (midY - (topNode.pos.y + NODE_HEIGHT)) + 'px';
       treeContent.appendChild(topConnector);
       
       // Horizontal segment
       const horizConnector = document.createElement('div');
       horizConnector.className = 'connector horizontal-connector';
       horizConnector.style.left = Math.min(topMidX, bottomMidX) + 'px';
       horizConnector.style.top = midY + 'px';
       horizConnector.style.width = Math.abs(topMidX - bottomMidX) + 'px';
       treeContent.appendChild(horizConnector);
       
       // Bottom vertical segment
       const bottomConnector = document.createElement('div');
       bottomConnector.className = 'connector vertical-connector';
       bottomConnector.style.left = bottomMidX + 'px';
       bottomConnector.style.top = midY + 'px';
       bottomConnector.style.height = (bottomNode.pos.y - midY) + 'px';
       treeContent.appendChild(bottomConnector);
     }
   }

   // Draw sibling connections (vertical dotted line in horizontal layout)
   function drawHorizontalSiblingConnection(personId, siblingId) {
     const personPos = nodePositions[personId];
     const siblingPos = nodePositions[siblingId];
     
     if (!personPos || !siblingPos) return;
     
     // Determine top and bottom siblings
     let topNode, bottomNode;
     
     if (personPos.y < siblingPos.y) {
       topNode = { id: personId, pos: personPos };
       bottomNode = { id: siblingId, pos: siblingPos };
     } else {
       topNode = { id: siblingId, pos: siblingPos };
       bottomNode = { id: personId, pos: personPos };
     }
     
     // Only draw if siblings are at same X position (horizontally aligned)
     if (Math.abs(personPos.x - siblingPos.x) < 5) {
       // Create vertical dotted connector
       const connector = document.createElement('div');
       connector.className = 'sibling-connector vertical-connector';
       
       // Override default style for vertical sibling connector
       connector.style.border = 'none';
       connector.style.borderLeft = "2px dotted " + themeColors.primaryColor;
       connector.style.width = '0';
       connector.style.height = (bottomNode.pos.y - (topNode.pos.y + NODE_HEIGHT)) + 'px';
       
       // Position the connector
       connector.style.left = (topNode.pos.x + NODE_WIDTH / 2) + 'px';
       connector.style.top = (topNode.pos.y + NODE_HEIGHT) + 'px';
       
       treeContent.appendChild(connector);
     } else {
       // If siblings are at different X positions, draw a more complex path
       const midY = topNode.pos.y + NODE_HEIGHT + (bottomNode.pos.y - (topNode.pos.y + NODE_HEIGHT)) / 2;
       
       // Top vertical segment (dotted)
       const topConnector = document.createElement('div');
       topConnector.className = 'connector vertical-connector';
       topConnector.style.border = 'none';
       topConnector.style.borderLeft = "2px dotted " + themeColors.primaryColor;
       topConnector.style.width = '0';
       topConnector.style.left = (topNode.pos.x + NODE_WIDTH / 2) + 'px';
       topConnector.style.top = (topNode.pos.y + NODE_HEIGHT) + 'px';
       topConnector.style.height = (midY - (topNode.pos.y + NODE_HEIGHT)) + 'px';
       treeContent.appendChild(topConnector);
       
       // Horizontal segment (dotted)
       const horizConnector = document.createElement('div');
       horizConnector.className = 'sibling-connector';
       horizConnector.style.left = Math.min(topNode.pos.x + NODE_WIDTH / 2, bottomNode.pos.x + NODE_WIDTH / 2) + 'px';
       horizConnector.style.top = midY + 'px';
       horizConnector.style.width = Math.abs((topNode.pos.x + NODE_WIDTH / 2) - (bottomNode.pos.x + NODE_WIDTH / 2)) + 'px';
       treeContent.appendChild(horizConnector);
       
       // Bottom vertical segment (dotted)
       const bottomConnector = document.createElement('div');
       bottomConnector.className = 'connector vertical-connector';
       bottomConnector.style.border = 'none';
       bottomConnector.style.borderLeft = "2px dotted " + themeColors.primaryColor;
       bottomConnector.style.width = '0';
       bottomConnector.style.left = (bottomNode.pos.x + NODE_WIDTH / 2) + 'px';
       bottomConnector.style.top = midY + 'px';
       bottomConnector.style.height = (bottomNode.pos.y - midY) + 'px';
       treeContent.appendChild(bottomConnector);
     }
   }

   // Center on a specific node
   function centerOnNode(nodeId) {
     const nodeElement = nodeElements[nodeId];
     if (!nodeElement) return;

     const nodePos = nodePositions[nodeId];

     // Calculate the center position of the node in scaled coordinates
     const centerX = (nodePos.x + NODE_WIDTH / 2) * scale;
     const centerY = (nodePos.y + NODE_HEIGHT / 2) * scale;

     // Calculate scroll position to center the node
     const containerWidth = treeContainer.clientWidth;
     const containerHeight = treeContainer.clientHeight;

     const scrollX = centerX - containerWidth / 2;
     const scrollY = centerY - containerHeight / 2;

     // Smooth scroll to center on the node
     treeContainer.scrollTo({
       left: scrollX,
       top: scrollY,
       behavior: 'smooth'
     });
   }
   
   // Export the tree as an image - identical to vertical layout
   function exportSVG() {
     try {
       console.log("Starting tree image export...");

       // First, attempt to fit the entire tree
       const zoomLevel = fitTreeForExport();

       // Wait for layout to stabilize
       setTimeout(async () => {
         // Set a high pixel ratio for better quality
         const pixelRatio = window.devicePixelRatio || 3;

         // Calculate bounds of all nodes
         let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;

         Object.values(nodePositions).forEach(pos => {
           minX = Math.min(minX, pos.x);
           minY = Math.min(minY, pos.y);
           maxX = Math.max(maxX, pos.x + NODE_WIDTH);
           maxY = Math.max(maxY, pos.y + NODE_HEIGHT);
         });

         // Add padding
         const padding = 100;
         minX -= padding;
         minY -= padding;
         maxX += padding;
         maxY += padding;

         const width = maxX - minX;
         const height = maxY - minY;

         // Create offscreen canvas
         const canvas = document.createElement('canvas');
         canvas.width = width * pixelRatio;
         canvas.height = height * pixelRatio;
         const ctx = canvas.getContext('2d');

         // Set high-quality rendering
         ctx.scale(pixelRatio, pixelRatio);
         ctx.imageSmoothingEnabled = true;
         ctx.imageSmoothingQuality = 'high';

         // White background
         ctx.fillStyle = 'white';
         ctx.fillRect(0, 0, width, height);

         // Draw all connections first
         drawConnectionsOnCanvas(ctx, minX, minY);

         // Then draw all nodes and wait for completion
         await drawNodesOnCanvas(ctx, minX, minY);

         // Convert to data URL and send to Flutter
         const dataUrl = canvas.toDataURL('image/png', 1.0);

         if (window.Flutter) {
           Flutter.postMessage(JSON.stringify({
             type: 'exportImage',
             data: dataUrl
           }));
         }

         // Restore original zoom if needed
         if (zoomLevel !== scale) {
           scale = zoomLevel;
           updateScale();
           centerOnNode(rootNodeId);
         }
       }, 500); // Delay to ensure layout is complete
     } catch (error) {
       console.error("Export error:", error);
       if (window.Flutter) {
         Flutter.postMessage(JSON.stringify({
           type: 'error',
           message: 'Error exporting image: ' + error.message
         }));
       }
     }
   }



    // Fit tree for export and return original scale
    function fitTreeForExport() {
      const originalScale = scale;

      // Only fit if we have a very large tree
      if (Object.keys(nodePositions).length > 50) {
        fitTree();
      }

      return originalScale;
    }

    // Draw connections on canvas for export
    function drawConnectionsOnCanvas(ctx, offsetX, offsetY) {
      // Track processed connections
      const processedSpouseConnections = new Set();
      const processedParentChildConnections = new Set();
      const processedSiblingConnections = new Set();

      // Set style for regular connections
      ctx.strokeStyle = themeColors.primaryColor;
      ctx.lineWidth = 2;
      ctx.setLineDash([]);

      // Draw parent-child connections
      Object.keys(nodeRelationships).forEach(parentId => {
        parentId = parseInt(parentId);
        if (!nodePositions[parentId]) return;

        const rels = nodeRelationships[parentId];
        if (!rels || !rels.children || rels.children.length === 0) return;

        // Get children
        const children = rels.children.filter(id => nodePositions[id]);
        if (children.length === 0) return;

        // Check for spouse pairs with shared children
        const spouses = rels.spouses.filter(id => nodePositions[id]);

        spouses.forEach(spouseId => {
          const spouseRels = nodeRelationships[spouseId];
          if (!spouseRels || !spouseRels.children) return;

          // Find shared children
          const sharedChildren = children.filter(id => spouseRels.children.includes(id));
          if (sharedChildren.length === 0) return;

          // Create a unique key for this parent pair
          const pairKey = [parentId, spouseId].sort().join('-');
          if (processedParentChildConnections.has(pairKey)) return;
          processedParentChildConnections.add(pairKey);

          // Draw connections from parent pair to children
          drawParentPairToChildrenConnectionsOnCanvas(ctx, parentId, spouseId, sharedChildren, offsetX, offsetY);
        });

        // Process children not shared with any spouse
        const nonSharedChildren = children.filter(childId => {
          return !spouses.some(spouseId => {
            const pairKey = [parentId, spouseId].sort().join('-');
            return processedParentChildConnections.has(pairKey) &&
                  nodeRelationships[spouseId]?.children.includes(childId);
          });
        });

        if (nonSharedChildren.length > 0) {
          // Draw connections from single parent to children
          drawParentToChildrenConnectionsOnCanvas(ctx, parentId, nonSharedChildren, offsetX, offsetY);
        }
      });

      // Draw spouse connections
      Object.keys(nodeRelationships).forEach(personId => {
        personId = parseInt(personId);
        if (!nodePositions[personId]) return;

        const rels = nodeRelationships[personId];
        if (!rels || !rels.spouses || rels.spouses.length === 0) return;

        // Sort spouses by position
        const spouses = rels.spouses
          .filter(id => nodePositions[id])
          .sort((a, b) => nodePositions[a].x - nodePositions[b].x);

        if (spouses.length === 0) return;

        // Draw chain-like connections
        let previousId = personId;

        spouses.forEach(spouseId => {
          // Create unique key for this marriage
          const marriagePair = [previousId, spouseId].sort();
          const marriageKey = marriagePair.join('-');

          if (processedSpouseConnections.has(marriageKey)) return;
          processedSpouseConnections.add(marriageKey);

          // Draw marriage connector
          drawSpouseConnectionOnCanvas(ctx, previousId, spouseId, offsetX, offsetY);

          // Update for next in chain
          previousId = spouseId;
        });
      });

      // Draw sibling connections with dotted line
      ctx.setLineDash([5, 3]);

      Object.keys(nodeRelationships).forEach(personId => {
        personId = parseInt(personId);
        if (!nodePositions[personId]) return;

        const rels = nodeRelationships[personId];
        if (!rels || !rels.siblings || rels.siblings.length === 0) return;

        const siblings = rels.siblings.filter(id => nodePositions[id]);

        siblings.forEach(siblingId => {
          // Only process each sibling pair once
          const siblingPair = [personId, siblingId].sort();
          const siblingKey = siblingPair.join('-');

          if (processedSiblingConnections.has(siblingKey)) return;
          processedSiblingConnections.add(siblingKey);

          // Draw sibling connector
          drawSiblingConnectionOnCanvas(ctx, personId, siblingId, offsetX, offsetY);
        });
      });

      // Reset dash pattern
      ctx.setLineDash([]);
    }

    // Draw parent-pair to children connections on canvas
    function drawParentPairToChildrenConnectionsOnCanvas(ctx, parentId, spouseId, childrenIds, offsetX, offsetY) {
      // Get node positions adjusted for offsets
      const parentPos = {
        x: nodePositions[parentId].x - offsetX,
        y: nodePositions[parentId].y - offsetY
      };

      const spousePos = {
        x: nodePositions[spouseId].x - offsetX,
        y: nodePositions[spouseId].y - offsetY
      };

      // Find midpoint between parents
      const leftParentX = Math.min(parentPos.x, spousePos.x);
      const rightParentX = Math.max(parentPos.x + NODE_WIDTH, spousePos.x + NODE_WIDTH);
      const parentMidX = leftParentX + (rightParentX - leftParentX) / 2;

      // Get parent bottom and calculate midpoint
      const parentBottom = parentPos.y + NODE_HEIGHT/2;

      // Get all child positions, sorted by x position
      const childPositions = childrenIds
        .map(id => ({
          id,
          x: nodePositions[id].x - offsetX,
          y: nodePositions[id].y - offsetY,
          centerX: (nodePositions[id].x - offsetX) + NODE_WIDTH / 2
        }))
        .sort((a, b) => a.x - b.x);

      if (childPositions.length === 0) return;

      // Get leftmost and rightmost children
      const leftChild = childPositions[0];
      const rightChild = childPositions[childPositions.length - 1];

      // Calculate vertical midpoint
      const childrenTop = Math.min(...childPositions.map(child => child.y));
      const verticalMidY = parentBottom + (childrenTop - parentBottom) / 2;

      // Draw vertical line from parent midpoint to the vertical midpoint
      ctx.beginPath();
      ctx.moveTo(parentMidX, parentBottom);
      ctx.lineTo(parentMidX, verticalMidY);
      ctx.stroke();

      // For multiple children, draw horizontal connector
      if (childPositions.length > 1) {
        ctx.beginPath();
        ctx.moveTo(leftChild.centerX, verticalMidY);
        ctx.lineTo(rightChild.centerX, verticalMidY);
        ctx.stroke();

        // Draw vertical lines to each child
        childPositions.forEach(child => {
          ctx.beginPath();
          ctx.moveTo(child.centerX, verticalMidY);
          ctx.lineTo(child.centerX, child.y);
          ctx.stroke();
        });
      } else {
        // For single child
        const childMidX = leftChild.centerX;

        if (Math.abs(parentMidX - childMidX) < 5) {
          // Direct connection if aligned
          ctx.beginPath();
          ctx.moveTo(parentMidX, verticalMidY);
          ctx.lineTo(parentMidX, childrenTop);
          ctx.stroke();
        } else {
          // L-shaped connection if offset
          ctx.beginPath();
          ctx.moveTo(parentMidX, verticalMidY);
          ctx.lineTo(childMidX, verticalMidY);
          ctx.stroke();

          ctx.beginPath();
          ctx.moveTo(childMidX, verticalMidY);
          ctx.lineTo(childMidX, childrenTop);
          ctx.stroke();
        }
      }
    }

    // Draw parent to children connections on canvas
    function drawParentToChildrenConnectionsOnCanvas(ctx, parentId, childrenIds, offsetX, offsetY) {
      // Get adjusted parent position
      const parentPos = {
        x: nodePositions[parentId].x - offsetX,
        y: nodePositions[parentId].y - offsetY
      };

      const parentMidX = parentPos.x + NODE_WIDTH / 2;
      const parentBottom = parentPos.y + NODE_HEIGHT;

      // Get adjusted child positions
      const childPositions = childrenIds
        .map(id => ({
          id,
          x: nodePositions[id].x - offsetX,
          y: nodePositions[id].y - offsetY,
          centerX: (nodePositions[id].x - offsetX) + NODE_WIDTH / 2
        }))
        .sort((a, b) => a.x - b.x);

      if (childPositions.length === 0) return;

      // Get leftmost and rightmost children
      const leftChild = childPositions[0];
      const rightChild = childPositions[childPositions.length - 1];

      // Calculate vertical midpoint
      const childrenTop = Math.min(...childPositions.map(child => child.y));
      const verticalMidY = parentBottom + (childrenTop - parentBottom) / 2;

      // Draw vertical line from parent
      ctx.beginPath();
      ctx.moveTo(parentMidX, parentBottom);

      // For multiple children, draw connector
      if (childPositions.length > 1) {
        ctx.lineTo(parentMidX, verticalMidY);
        ctx.stroke();

        // Draw horizontal connector
        ctx.beginPath();
        ctx.moveTo(leftChild.centerX, verticalMidY);
        ctx.lineTo(rightChild.centerX, verticalMidY);
        ctx.stroke();

        // Draw vertical lines to each child
        childPositions.forEach(child => {
          ctx.beginPath();
          ctx.moveTo(child.centerX, verticalMidY);
          ctx.lineTo(child.centerX, child.y);
          ctx.stroke();
        });
      } else {
        // For single child
        const childMidX = leftChild.centerX;

        if (Math.abs(parentMidX - childMidX) < 5) {
          // Direct connection if aligned
          ctx.lineTo(parentMidX, childrenTop);
          ctx.stroke();
        } else {
          // L-shaped connection if offset
          ctx.lineTo(parentMidX, verticalMidY);
          ctx.stroke();

          ctx.beginPath();
          ctx.moveTo(parentMidX, verticalMidY);
          ctx.lineTo(childMidX, verticalMidY);
          ctx.stroke();

          ctx.beginPath();
          ctx.moveTo(childMidX, verticalMidY);
          ctx.lineTo(childMidX, childrenTop);
          ctx.stroke();
        }
      }
    }

    // Draw spouse connection on canvas
    function drawSpouseConnectionOnCanvas(ctx, personId, spouseId, offsetX, offsetY) {
      const personPos = {
        x: nodePositions[personId].x - offsetX,
        y: nodePositions[personId].y - offsetY
      };

      const spousePos = {
        x: nodePositions[spouseId].x - offsetX,
        y: nodePositions[spouseId].y - offsetY
      };

      // Determine left and right positions
      let leftX, rightX;

      if (personPos.x < spousePos.x) {
        leftX = personPos.x + NODE_WIDTH;
        rightX = spousePos.x;
      } else {
        leftX = spousePos.x + NODE_WIDTH;
        rightX = personPos.x;
      }

      // Draw horizontal line at middle height
      const midY = personPos.y + NODE_HEIGHT / 2;

      ctx.beginPath();
      ctx.moveTo(leftX, midY);
      ctx.lineTo(rightX, midY);
      ctx.stroke();
    }

    // Draw sibling connection on canvas
    function drawSiblingConnectionOnCanvas(ctx, personId, siblingId, offsetX, offsetY) {
      const personPos = {
        x: nodePositions[personId].x - offsetX,
        y: nodePositions[personId].y - offsetY
      };

      const siblingPos = {
        x: nodePositions[siblingId].x - offsetX,
        y: nodePositions[siblingId].y - offsetY
      };

      // Calculate midpoints
      const personMidX = personPos.x + NODE_WIDTH / 2;
      const siblingMidX = siblingPos.x + NODE_WIDTH / 2;
      const midY = personPos.y + NODE_HEIGHT / 2;

      // Draw dotted line
      ctx.beginPath();
      ctx.moveTo(personMidX, midY);
      ctx.lineTo(siblingMidX, midY);
      ctx.stroke();
    }

    // Draw nodes on canvas for export
    function drawNodesOnCanvas(ctx, offsetX, offsetY) {
      // Sort node IDs to ensure consistent rendering
      const sortedNodeIds = Object.keys(nodeElements).map(id => parseInt(id)).sort();

      // Create a map to store loaded images
      const loadedImages = {};

      // Function to load an image
      function loadImage(url) {
        return new Promise((resolve, reject) => {
          if (loadedImages[url]) {
            resolve(loadedImages[url]);
            return;
          }
          const img = new Image();
          img.crossOrigin = 'Anonymous';
          img.onload = () => {
            console.log('Successfully loaded image:', url);
            loadedImages[url] = img;
            resolve(img);
          };
          img.onerror = (error) => {
            console.error('Failed to load image:', url, error);
            resolve(null);
          };
          img.src = url;
        });
      }

      // Function to draw a single node
      async function drawNode(nodeId) {
        const node = nodeDataMap[nodeId];
        if (!node) return;

        const pos = {
          x: nodePositions[nodeId].x - offsetX,
          y: nodePositions[nodeId].y - offsetY
        };

        // Draw node background
        ctx.fillStyle = node.gender === 'female' ? 
          themeColors.femaleColor : themeColors.lighterColor;
        ctx.beginPath();
        roundRect(ctx, pos.x, pos.y, NODE_WIDTH, NODE_HEIGHT, 8);
        ctx.fill();

        // Draw border for root node
        if (nodeId == rootNodeId) {
          ctx.strokeStyle = themeColors.primaryColor;
          ctx.lineWidth = 2;
          ctx.stroke();
        }

        // Draw image circle with white background
        ctx.fillStyle = '#FFFFFF';
        ctx.beginPath();
        ctx.arc(pos.x + 25, pos.y + 30, 20, 0, Math.PI * 2);
        ctx.fill();

        // Try to load and draw profile image
        if (node.image) {
          console.log('Attempting to load image for node:', nodeId, node.image);
          try {
            const img = await loadImage(node.image);
            if (img) {
              console.log('Successfully drew image for node:', nodeId);
              // Save the current context state
              ctx.save();
              
              // Create a clipping path for the circle
              ctx.beginPath();
              ctx.arc(pos.x + 25, pos.y + 30, 20, 0, Math.PI * 2);
              ctx.clip();
              
              // Draw the image
              ctx.drawImage(img, pos.x + 5, pos.y + 10, 40, 40);
              
              // Restore the context state
              ctx.restore();
            } else {
              console.log('Failed to load image for node:', nodeId, 'using default emoji');
              // If image fails to load, draw default emoji
              drawDefaultEmoji(ctx, pos, node.gender);
            }
          } catch (e) {
            console.error('Error drawing profile image for node:', nodeId, e);
            drawDefaultEmoji(ctx, pos, node.gender);
          }
        } else {
          console.log('No image available for node:', nodeId, 'using default emoji');
          // No profile image, draw default emoji
          drawDefaultEmoji(ctx, pos, node.gender);
        }

        // Draw name
        ctx.fillStyle = themeColors.primaryColor;
        ctx.font = 'bold 14px Arial';
        ctx.textAlign = 'left';
        ctx.fillText(node.name, pos.x + 50, pos.y + 25, 90);

        // Draw date
        ctx.fillStyle = '#666666';
        ctx.font = '12px Arial';
        ctx.fillText(node.data?.birthDate || 'No birth date', pos.x + 50, pos.y + 45, 90);
      }

      // Draw all nodes sequentially
      return Promise.all(sortedNodeIds.map(drawNode));
    }

    // Helper function to draw default emoji
    function drawDefaultEmoji(ctx, pos, gender) {
      ctx.font = '20px Arial';
      ctx.textAlign = 'center';
      ctx.fillStyle = '#000000';
      ctx.fillText(gender === 'female' ? '👩' : '👨', pos.x + 25, pos.y + 37);
    }

    // Helper function to draw rounded rectangles
    function roundRect(ctx, x, y, width, height, radius) {
      if (typeof radius === 'undefined') {
        radius = 5;
      }

      ctx.moveTo(x + radius, y);
      ctx.lineTo(x + width - radius, y);
      ctx.quadraticCurveTo(x + width, y, x + width, y + radius);
      ctx.lineTo(x + width, y + height - radius);
      ctx.quadraticCurveTo(x + width, y + height, x + width - radius, y + height);
      ctx.lineTo(x + radius, y + height);
      ctx.quadraticCurveTo(x, y + height, x, y + height - radius);
      ctx.lineTo(x, y + radius);
      ctx.quadraticCurveTo(x, y, x + radius, y);
    }

    // Fit tree to screen
    function fitTree() {
      try {
        // Get dimensions of tree content
        const bounds = calculateTreeBounds();

        // Get container dimensions
        const containerWidth = treeContainer.clientWidth;
        const containerHeight = treeContainer.clientHeight;

        // Calculate scale needed to fit
        const scaleX = containerWidth / (bounds.width + 200);
        const scaleY = containerHeight / (bounds.height + 200);

        // Use smaller scale to ensure it fits completely
        let newScale = Math.min(scaleX, scaleY, 1.0);

        // Apply scale with limits
        scale = Math.max(0.1, Math.min(newScale, 3.0));
        updateScale();

        // Center content
        const centerX = bounds.minX + bounds.width / 2;
        const centerY = bounds.minY + bounds.height / 2;

        // Calculate new scroll position to center the tree
        const newScrollX = centerX * scale - containerWidth / 2;
        const newScrollY = centerY * scale - containerHeight / 2;

        // Apply scroll position
        treeContainer.scrollLeft = newScrollX;
        treeContainer.scrollTop = newScrollY;

        return true;
      } catch (error) {
        console.error('Error fitting tree:', error);
        return false;
      }
    }

    // Calculate the bounds of the entire tree
    function calculateTreeBounds() {
      let minX = Infinity, minY = Infinity;
      let maxX = -Infinity, maxY = -Infinity;

      // Find min/max positions of all nodes
      Object.values(nodePositions).forEach(pos => {
        minX = Math.min(minX, pos.x);
        minY = Math.min(minY, pos.y);
        maxX = Math.max(maxX, pos.x + NODE_WIDTH);
        maxY = Math.max(maxY, pos.y + NODE_HEIGHT);
      });

      // Calculate dimensions
      const width = maxX - minX;
      const height = maxY - minY;

      return { minX, minY, maxX, maxY, width, height };
    }

   // Initialize on document load
   document.addEventListener('DOMContentLoaded', function() {
     // Apply initial theme colors
     document.documentElement.style.setProperty('--primary-color', themeColors.primaryColor);
     document.documentElement.style.setProperty('--node-bg-color', themeColors.lighterColor);
     document.documentElement.style.setProperty('--node-female-bg-color', themeColors.femaleColor);
     
     if (window.Flutter) {
       Flutter.postMessage(JSON.stringify({
         type: 'ready'
       }));
     }
   });
 </script>
</body>
</html>
''';
  }
}
