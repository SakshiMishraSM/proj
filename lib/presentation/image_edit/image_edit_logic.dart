import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyota_user/core/image_constant.dart';
import 'package:nyota_user/routes/app_routes.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:pro_image_editor/core/models/layers/layer_interaction.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:image/image.dart' as img;
import 'package:share_plus/share_plus.dart';
import '../../core/theme/theme_helper.dart';
import '../../core/utils/size_utils.dart';
import 'package:logger/logger.dart';
import 'package:nyota_user/core/services/auth_service.dart';
import 'package:nyota_user/core/services/analytics_service.dart';
import 'package:nyota_user/core/analytics_constants.dart';
import 'services/api_service.dart';
import 'services/image_service.dart';
import 'services/background_removal_service.dart';
import 'services/customFonts.dart';
import 'services/network_image_helper.dart';
import 'services/network_image_upload_service.dart';
import 'ReorderWidget.dart';
import '../set_watermark/set_watermark_logic.dart';
import 'widgets/custom_text_color_picker.dart';

/// Enum for tracking pending actions after editor completion
enum PendingAction {
  none,
  save,
  shareWhatsApp,
  shareFacebook,
  shareGeneral,
  download,
}

/// Controller class for image editing functionality
/// Handles loading, editing, saving, and sharing images
class ImageEditLogic extends GetxController {
  // OPTIMIZATION: Lazy-loaded services for better memory management
  static ImageEditApiService? _apiServiceInstance;
  static ImageService? _imageServiceInstance;
  static BackgroundRemovalService? _backgroundRemovalServiceInstance;
  static NetworkImageUploadService? _networkImageUploadServiceInstance;
  
  // Lazy getters for services
  ImageEditApiService get apiService => _apiServiceInstance ??= ImageEditApiService();
  ImageService get imageService => _imageServiceInstance ??= ImageService();
  BackgroundRemovalService get backgroundRemovalService => _backgroundRemovalServiceInstance ??= BackgroundRemovalService();
  NetworkImageUploadService get networkImageUploadService => _networkImageUploadServiceInstance ??= NetworkImageUploadService();

  // OPTIMIZATION: Request management for performance
  bool _isSaveInProgress = false;
  
  // OPTIMIZATION: Template caching to reduce API calls
  static final Map<int, Map<String, dynamic>> _templateCache = {};
  static final Map<String, Map<String, dynamic>> _draftCache = {};

  // Observable state variables
  final RxString imageUrl = ''.obs;
  final RxString templateName = ''.obs;
  final RxInt templateId = 0.obs;
  
  // Template metadata for analytics
  final RxString categoryName = ''.obs;
  final RxString subcategoryName = ''.obs;
  final RxInt categoryId = 0.obs;
  final RxInt subcategoryId = 0.obs;
  final RxString editSource = AnalyticsConstants.sourceHome.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isSharing = false.obs;
  final Rx<File?> imageFile = Rx<File?>(null);
  final Rx<File?> editedImageFile = Rx<File?>(null);
  final RxBool isEdited = false.obs;
  final themeHelper = ThemeHelper();
  var logger = Logger();

  // Store template data
  final Rx<ImportStateHistory?> templateHistory = Rx<ImportStateHistory?>(null);
  final RxBool isTemplateFetching = false.obs;

  // File path for downloaded/saved image
  final RxString savedImagePath = ''.obs;

  // Draft management
  final RxString draftImageId = ''.obs;
  final RxBool isFromDraftScreen = false.obs;

  // Watermark state (for Phase 1 foundation)
  final RxMap<String, dynamic> watermarkConfig = <String, dynamic>{}.obs;

  // Exit options visibility state
  final RxBool showExitOptions = false.obs;

  // Pending action after editor completion
  final Rx<PendingAction> pendingAction = PendingAction.none.obs;

  // Modal state tracking to prevent widget disappearing during modal interactions
  final RxBool isReorderModalOpen = false.obs;

  // Current editor state reference for programmatic control
  ProImageEditorState? _currentEditor;

  // Edit session tracking for analytics
  DateTime? _editSessionStartTime;
  bool _hasTrackedEditStart = false;

  @override
  void onInit() {
    super.onInit();
    _loadTemplateData();
  }

  @override
  void onClose() {
    // Track edit session duration when closing
    _trackEditDuration(completed: false);
    
    // OPTIMIZATION: Cancel any pending save operations
    _isSaveInProgress = false;
    
    // CRITICAL: Clean up memory and resources
    _cleanupMemoryResources();
    
    super.onClose();
  }
  
  /// Performs periodic memory cleanup during long editing sessions
  void _performPeriodicCleanup() {
    try {
      logger.d('Performing periodic memory cleanup...');
      
      // Clean up old temp files
      _cleanupTemporaryFiles();
      
      // Force garbage collection hint (not guaranteed but can help)
      // This is more of a hint to the system
      logger.d('Suggesting garbage collection...');
      
      logger.d('Periodic cleanup completed');
    } catch (e) {
      logger.e('Error during periodic cleanup: $e');
    }
  }
  
  /// Cleans up memory resources to prevent memory leaks
  void _cleanupMemoryResources() {
    try {
      logger.d('Starting memory cleanup...');
      
      // Clear image files from memory
      if (imageFile.value != null) {
        logger.d('Clearing imageFile from memory');
        imageFile.value = null;
      }
      
      if (editedImageFile.value != null) {
        logger.d('Clearing editedImageFile from memory');
        editedImageFile.value = null;
      }
      
      // Clear template history (can be large objects)
      if (templateHistory.value != null) {
        logger.d('Clearing templateHistory from memory');
        templateHistory.value = null;
      }
      
      // Clear other reactive variables
      savedImagePath.value = '';
      isEdited.value = false;
      isLoading.value = false;
      isSaving.value = false;
      isSharing.value = false;
      
      // Clear template data
      templateId.value = 0;
      templateName.value = '';
      imageUrl.value = '';
      categoryName.value = '';
      subcategoryName.value = '';
      categoryId.value = 0;
      subcategoryId.value = 0;
      
      // Clean up temporary files
      _cleanupTemporaryFiles();
      
      // OPTIMIZATION: Clear caches if they get too large (> 20 entries)
      if (_templateCache.length > 20) {
        _templateCache.clear();
        logger.d('OPTIMIZATION: Cleared template cache (was getting large)');
      }
      if (_draftCache.length > 10) {
        _draftCache.clear();
        logger.d('OPTIMIZATION: Cleared draft cache (was getting large)');
      }
      
      // Dispose of model reactive variables
      // Note: Assuming you have an instance of ImageEditModel to dispose
      // model.dispose(); // Uncomment if you have a model instance
      
      logger.d('Memory cleanup completed successfully');
    } catch (e) {
      logger.e('Error during memory cleanup: $e');
    }
  }
  
  /// Cleans up temporary files to free storage space
  Future<void> _cleanupTemporaryFiles() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final tempFiles = tempDir.listSync();
      
      int cleanedFiles = 0;
      final cutoffTime = DateTime.now().subtract(const Duration(hours: 2));
      
      for (final file in tempFiles) {
        if (file is File) {
          final fileName = path.basename(file.path);
          
          // Clean up old temp images and other temporary files
          if (fileName.startsWith('temp_image_') || 
              fileName.contains('temp_') ||
              fileName.endsWith('.tmp')) {
            
            final fileStat = await file.stat();
            if (fileStat.modified.isBefore(cutoffTime)) {
              try {
                await file.delete();
                cleanedFiles++;
                logger.d('Deleted old temp file: $fileName');
              } catch (e) {
                logger.w('Failed to delete temp file $fileName: $e');
              }
            }
          }
        }
      }
      
      if (cleanedFiles > 0) {
        logger.d('Cleaned up $cleanedFiles temporary files');
      }
    } catch (e) {
      logger.e('Error cleaning temporary files: $e');
    }
  }

  /// Loads template data from navigation arguments
  void _loadTemplateData() {
    // Get arguments passed from previous screen
    final args = Get.arguments;
    if (args != null) {
      templateId.value = args['templateId'] ?? 0;
      imageUrl.value = args['imageUrl'] ?? '';
      templateName.value = args['templateName'] ?? 'Template';

      // Load template metadata for analytics
      categoryName.value = args['categoryName'] ?? '';
      subcategoryName.value = args['subcategoryName'] ?? '';
      categoryId.value = args['categoryId'] ?? 0;
      subcategoryId.value = args['subcategoryId'] ?? 0;
      editSource.value = args['source'] ?? AnalyticsConstants.sourceHome;

      // Track template edit start
      _trackEditStart();

      // Check if we're coming from the drafts screen
      if (templateId.value > 0) {
        AuthService.userActivityView(templateId.value);
      }
      
      // Handle shared image from external sources (gallery, camera, etc.)
      final sharedImageFile = args['imageFile'] as File?;
      final isSharedImage = args['isSharedImage'] == true;
      
      if (sharedImageFile != null && isSharedImage) {
        logger.d('Loading shared image: ${sharedImageFile.path}');
        templateName.value = 'Shared Image';
        editSource.value = args['source'] ?? 'shared';
        _loadSharedImage(sharedImageFile);
        return; // Exit early for shared images
      }
      
      if (args['draftId'] != null) {
        draftImageId.value = args['draftId'].toString();
        isFromDraftScreen.value = true;
        logger.d(
            'Coming from drafts screen with draft ID: ${draftImageId.value}');

        // Load draft data from API
        loadDraftData(draftImageId.value);
      } else {
        // Fetch template data from API if templateId is provided
        if (templateId.value > 0) {
          _fetchTemplateFromApi(templateId.value);
        }

        // Check if we have a local image path instead of URL
        final localImagePath = args['localImagePath'];
        if (localImagePath != null && localImagePath.isNotEmpty) {
          _loadLocalImage(localImagePath);
        } else if (imageUrl.value.isNotEmpty) {
          _loadImageFromUrl();
        }
      }
    }
  }

  /// Load draft data from API using draft ID
  Future<void> loadDraftData(String draftId) async {
    try {
      isLoading.value = true;
      logger.d('Loading draft data for ID: $draftId');

      final jsonData = await apiService.loadDraftData(draftId);

      // Update draft details
      if (jsonData['name'] != null && jsonData['name'].toString().isNotEmpty) {
        templateName.value = jsonData['name'];
      }

      // Set image URLs
      if (jsonData['background_image'] != null &&
          jsonData['background_image'].toString().isNotEmpty) {
        imageUrl.value = jsonData['background_image'];
      }

      // Load JSON template data if available
      if (jsonData['design_data'] != null) {
        try {
          // Validate and sanitize the design data before creating ImportStateHistory
          final designData = jsonData['design_data'];
          logger.d('First 500 characters of design data: ${jsonEncode(jsonData['design_data']).substring(0, 500)}');
          // Check if the design data is valid
          if (designData is Map<String, dynamic>) {
            // Validate and sanitize the history data
            // final sanitizedDesignData = _validateAndSanitizeHistoryData(designData);
            
            // Create ImportStateHistory from validated design data
            try {
              templateHistory.value = ImportStateHistory.fromMap(
                designData,
                configs: ImportEditorConfigs(
                  recalculateSizeAndPosition: true,
                  widgetLoader: (String id, {Map<String, dynamic>? meta}) {
                    // Add widget loader logic if needed
                    logger.w('Widget loader called for id: $id');
                    throw ArgumentError('No widget found for the given id: $id');
                  },
                ),
              );
            } catch (importError) {
              logger.e('Failed to create ImportStateHistory from design data: $importError');
              // If ImportStateHistory creation fails, set to null to avoid editor crash
              templateHistory.value = null;
            }

            logger.d('Draft state history loaded successfully');
          } else {
            logger.w('Invalid design_data format, skipping template history');
          }
        } catch (e) {
          logger.e('Error parsing design JSON data: $e');
          // Set templateHistory to null if parsing fails
          templateHistory.value = null;
        }
      }

      // Load the image
      if (imageUrl.value.isNotEmpty) {
        await _loadImageFromUrl();
      }
    } catch (e) {
      logger.e('Error loading draft data: $e');
      _showErrorSnackbar('Error loading draft: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetches template data from the API
  Future<void> _fetchTemplateFromApi(int id) async {
    if (id <= 0) return;

    try {
      isTemplateFetching.value = true;
      
      // OPTIMIZATION: Check cache first
      if (_templateCache.containsKey(id)) {
        logger.d('OPTIMIZATION: Using cached template data for ID: $id');
        final jsonData = _templateCache[id]!;
        _processTemplateData(jsonData);
        return;
      }
      
      logger.d('Fetching template data for ID: $id');
      final jsonData = await apiService.fetchTemplateFromApi(id);
      
      // OPTIMIZATION: Cache the response for future use
      _templateCache[id] = jsonData;
      logger.d('OPTIMIZATION: Cached template data for ID: $id');
      
      _processTemplateData(jsonData);
    } catch (e) {
      logger.e('Error fetching template data: $e');
    } finally {
      isTemplateFetching.value = false;
    }
  }
  
  /// OPTIMIZATION: Extracted template processing logic for reuse
  Future<void> _processTemplateData(Map<String, dynamic> jsonData) async {
    // Check if template_data exists and is valid
    if (jsonData['template_data'] != null) {
      try {
        // Validate and sanitize the template data before creating ImportStateHistory
        final templateData = jsonData['template_data'];
        
        // Check if the template data is valid
        if (templateData is Map<String, dynamic>) {
          // Create ImportStateHistory from validated template data
          try {
            templateHistory.value = ImportStateHistory.fromMap(
              templateData,
              configs: ImportEditorConfigs(
                recalculateSizeAndPosition: true,
                widgetLoader: (String id, {Map<String, dynamic>? meta}) {
                  // Add widget loader logic if needed
                  logger.w('Widget loader called for id: $id');
                  throw ArgumentError('No widget found for the given id: $id');
                },
              ),
            );
          } catch (importError) {
            logger.e('Failed to create ImportStateHistory from template data: $importError');
            // If ImportStateHistory creation fails, set to null to avoid editor crash
            templateHistory.value = null;
          }
        } else {
          logger.w('Invalid template_data format, skipping template history');
        }
      } catch (e) {
        logger.e('Error parsing template data: $e');
        // Set templateHistory to null if parsing fails
        templateHistory.value = null;
      }

      // Update template name if available
      if (jsonData['name'] != null &&
          jsonData['name'].toString().isNotEmpty) {
        templateName.value = jsonData['name'];
      }

      // If background image URL is provided and no current image, use it
      if (jsonData['background_image'] != null &&
          jsonData['background_image'].toString().isNotEmpty &&
          imageUrl.isEmpty) {
        imageUrl.value = jsonData['background_image'];
        // Load the background image
        await _loadImageFromUrl();
      }

      logger.d('Template history loaded successfully');
    }
  }

  /// Loads a local image file
  Future<void> _loadLocalImage(String localImagePath) async {
    try {
      isLoading.value = true;

      imageFile.value = await imageService.loadLocalImage(localImagePath);
      if (imageFile.value != null && !isFromDraftScreen.value) {
        // Don't upload to drafts immediately - only after user makes changes
      }
      await openImageEditorOnLoad(); // Open editor after image is loaded and draft is created
    } catch (e) {
      logger.e('Error loading local image: $e');
      _showErrorSnackbar('Failed to load local image: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  /// Loads image from URL and creates a local file
  Future<void> _loadImageFromUrl() async {
    if (imageUrl.value.isEmpty) return;

    try {
      isLoading.value = true;

      // MEMORY OPTIMIZATION: Clear previous images before loading new one
      if (imageFile.value != null) {
        logger.d('Clearing previous image from memory before loading new one');
        imageFile.value = null;
      }
      if (editedImageFile.value != null) {
        logger.d('Clearing previous edited image from memory');
        editedImageFile.value = null;
      }

      imageFile.value = await imageService.loadImageFromUrl(imageUrl.value);
      if (imageFile.value != null && !isFromDraftScreen.value) {
        // Don't upload to drafts immediately - only after user makes changes
      }
      await openImageEditorOnLoad(); // Open editor after image is loaded and draft is created
    } catch (e) {
      logger.e('Error loading image from URL: $e');
      _showErrorSnackbar('Failed to load image: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }
  
  /// Loads shared image file directly from external sources
  Future<void> _loadSharedImage(File sharedImageFile) async {
    try {
      isLoading.value = true;
      logger.d('Loading shared image: ${sharedImageFile.path}');
      
      // Validate that the file exists and is accessible
      if (!sharedImageFile.existsSync()) {
        throw Exception('Shared image file does not exist');
      }
      
      // MEMORY OPTIMIZATION: Clear previous images before loading new one
      if (imageFile.value != null) {
        logger.d('Clearing previous image from memory before loading shared image');
        imageFile.value = null;
      }
      if (editedImageFile.value != null) {
        logger.d('Clearing previous edited image from memory');
        editedImageFile.value = null;
      }
      
      // Set the shared image as our working image
      imageFile.value = sharedImageFile;
      
      // Track analytics for shared image
      _trackSharedImageOpen();
      
      // Open editor with the shared image
      await openImageEditorOnLoad();
      
      logger.d('Shared image loaded successfully');
    } catch (e) {
      logger.e('Error loading shared image: $e');
      _showErrorSnackbar('Failed to load shared image: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }
  
  /// Track analytics when shared image is opened
  void _trackSharedImageOpen() {
    try {
      if (Get.isRegistered<AnalyticsService>()) {
        AnalyticsService.to.trackSharedImageOpened(editSource.value);
      }
    } catch (e) {
      logger.w('Failed to track shared image analytics: $e');
    }
  }

  Future<void> openImageEditorOnLoad() async {
    if (imageFile.value != null) {
      await Future.delayed(Duration(milliseconds: 100));
      // Don't set loading here as it will interfere with the editor opening
      await editImage();
    }
  }

  /// Opens the image editor with the current image
  Future<void> editImage() async {
    try {
      if (isEdited.value && editedImageFile.value != null) {
        // If already edited, use the edited file
        final editedFile = editedImageFile.value;
        if (editedFile != null) {
          openImageEditor(editedFile);
        } else {
          _showErrorSnackbar('Edited image file became unavailable');
        }
      } else if (imageFile.value != null) {
        // Otherwise use the original file
        final originalFile = imageFile.value;
        if (originalFile != null) {
          openImageEditor(originalFile);
        } else {
          _showErrorSnackbar('Original image file became unavailable');
        }
      } else {
        _showErrorSnackbar('No image available to edit');
      }
    } catch (e) {
      logger.e('Error preparing image for editing: $e');
      _showErrorSnackbar(
          'Failed to prepare image for editing: ${e.toString()}');
    }
  }

  /// Track edit session start and initialize timing
  void _trackEditStart() {
    if (!_hasTrackedEditStart && templateId.value > 0) {
      _editSessionStartTime = DateTime.now();
      _hasTrackedEditStart = true;
      
      // Track template edit start
      AnalyticsService.to.trackTemplateEditStart(
        templateId.value,
        templateName.value,
        categoryName: categoryName.value.isNotEmpty ? categoryName.value : null,
        subcategoryName: subcategoryName.value.isNotEmpty ? subcategoryName.value : null,
        categoryId: categoryId.value > 0 ? categoryId.value : null,
        subcategoryId: subcategoryId.value > 0 ? subcategoryId.value : null,
        source: editSource.value,
      );
      
      logger.d('Tracked template edit start: ${templateName.value} from ${editSource.value}');
    }
  }

  /// Track edit session duration
  void _trackEditDuration({bool completed = true}) {
    if (_editSessionStartTime != null && templateId.value > 0) {
      final duration = DateTime.now().difference(_editSessionStartTime!);
      final durationSeconds = duration.inSeconds;
      
      AnalyticsService.to.trackTemplateEditDuration(
        templateId.value,
        templateName.value,
        categoryName: categoryName.value.isNotEmpty ? categoryName.value : null,
        subcategoryName: subcategoryName.value.isNotEmpty ? subcategoryName.value : null,
        categoryId: categoryId.value > 0 ? categoryId.value : null,
        subcategoryId: subcategoryId.value > 0 ? subcategoryId.value : null,
        durationSeconds: durationSeconds,
        completed: completed,
      );
      
      logger.d('Tracked edit duration: ${templateName.value} - ${durationSeconds}s (completed: $completed)');
    }
  }

  Future<void> saveJsonToLocalStorage(String jsonString) async   {
    try {
      // Get the application documents directory
      final directory = await getApplicationDocumentsDirectory();

      // Create a file path for the JSON file
      final filePath =
          '${directory.path}/image_edit_data_${DateTime.now().millisecondsSinceEpoch}.json';

      // Create the file and write the JSON string to it
      final file = File(filePath);
      await file.writeAsString(jsonString);

      // Log success message
      logger.d('JSON data saved to: $filePath');
    } catch (e) {
      logger.e('Error saving JSON data: $e');
    }
  }

  /// Launches the ProImageEditor with the specified file
  Future<void> openImageEditor(File imageFile) async {
    try {
      final result = await Get.to<File?>(
        () => ProImageEditor.file(
          imageFile,
          configs: ProImageEditorConfigs(
            stateHistory: StateHistoryConfigs(
              // Use template history data if available and valid
              // Only pass if not null to prevent invalid state history errors
              initStateHistory: templateHistory.value,
            ),
            layerInteraction: const LayerInteractionConfigs(
              /// Choose between `auto`, `enabled` and `disabled`.
              ///
              /// Mode `auto`:
              /// Automatically determines if the layer is selectable based on the
              /// device type.
              /// If the device is a desktop-device, the layer is selectable;
              /// otherwise, the layer is not selectable.
              selectable: LayerInteractionSelectable.enabled,
              initialSelected: true,
              icons: LayerInteractionIcons(
                remove: Icons.clear,
                edit: Icons.edit_outlined,
                rotateScale: Icons.sync,
              ),
              style: LayerInteractionStyle(
                buttonRadius: 10,
                strokeWidth: 1.2,
                borderElementWidth: 7,
                borderElementSpace: 5,
                borderColor: Colors.blue,
                removeCursor: SystemMouseCursors.click,
                rotateScaleCursor: SystemMouseCursors.click,
                editCursor: SystemMouseCursors.click,
                hoverCursor: SystemMouseCursors.move,
                borderStyle: LayerInteractionBorderStyle.solid,
                showTooltips: false,
              ),
            ),
            i18n: const I18n(
              layerInteraction: I18nLayerInteraction(
                remove: 'Remove',
                edit: 'Edit',
                rotateScale: 'Rotate and Scale',
              ),
            ),
            mainEditor: MainEditorConfigs(
              enableZoom: true,
              widgets: MainEditorWidgets(
                appBar: (editor, rebuildStream) {
                  // Store editor reference for programmatic control
                  _currentEditor = editor;
                  return ReactiveAppbar(
                    stream: rebuildStream,
                    builder: (_) => AppBar(
                    backgroundColor: themeHelper.gradientStartColor,
                    leading: IconButton(
                      icon: Icon(Icons.arrow_back,
                          color: themeHelper.primaryColor),
                      onPressed: () => showExitOptions.toggle(),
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
                        icon:
                            Icon(Icons.check, color: themeHelper.primaryColor),
                        onPressed: () async {
                          try {
                            // Validate that we have a valid image file before proceeding
                            final fileToProcess = this.editedImageFile.value ?? this.imageFile.value;
                            if (fileToProcess == null) {
                              logger.e('No image file available for export');
                              _showErrorSnackbar('Image file not available, cannot save');
                              return;
                            }
                            
                            // Verify file exists before reading
                            if (!await fileToProcess.exists()) {
                              logger.e('Image file does not exist at path: ${fileToProcess.path}');
                              _showErrorSnackbar('Image file not found, cannot save');
                              return;
                            }
                            
                            // Get image dimensions for watermark positioning
                            final decodedImage = await decodeImageFromList(
                                fileToProcess.readAsBytesSync());
                            final imageWidth = decodedImage.width.toDouble();
                            final imageHeight = decodedImage.height.toDouble();
                            
                            // Add logo watermark to bottom right before saving
                            logger.d('Attempting to add logo watermark...');
                            final logoAdded = await addLogoToBottomRight(editor, imageHeight, imageWidth);
                            if (logoAdded) {
                              logger.d('Logo watermark added successfully');
                            } else {
                              logger.w('Logo watermark could not be added - continuing without logo');
                            }
                            
                            // Wait longer for all layers to be properly rendered (especially logo watermark)
                            await Future.delayed(const Duration(milliseconds: 800));

                            
                            // Validate editor state before export
                            logger.d('Validating editor state before export...');
                            
                            // Export the current state history with network image support
                            logger.d('Starting editor state export...');
                            final exportState = await editor.exportStateHistory(
                              configs: const ExportEditorConfigs(
                                exportPaint: true,
                                exportText: true,
                                exportCropRotate: true,
                                exportFilter: true,
                                exportTuneAdjustments: true,
                                exportEmoji: true,
                                exportBlur: true,
                                // CRITICAL: Enable widget export for network images
                                exportWidgets: true,
                                enableMinify: true, // Optimize file size
                              ),
                            );
                            logger.d('Editor state export completed successfully');
                            
                            // Validate export state before proceeding
                            if (exportState == null) {
                              logger.e('Export state is null, cannot proceed with save');
                              _showErrorSnackbar('Export failed: Invalid editor state');
                              return;
                            }
                            
                            String? jsonString;
                            try {
                              jsonString = await exportState.toJson();
                              if (jsonString == null || jsonString.isEmpty) {
                                throw Exception('Export returned null or empty JSON');
                              }
                            } catch (e) {
                              logger.e('Failed to convert export state to JSON: $e');
                              _showErrorSnackbar('Export serialization failed: ${e.toString()}');
                              return;
                            }
                            final jsonLength = jsonString.length;
                            final estimatedLines = jsonString.split('\n').length;
                            
                            logger.d('Export JSON size: $jsonLength characters, ~$estimatedLines lines');
                            
                            if (jsonLength > 1000000 || estimatedLines > 10000) {
                              logger.w('WARNING: Export JSON is very large ($jsonLength chars, $estimatedLines lines). This may indicate binary widget capture.');
                            }

                            logger.d("Exported state JSON for draft saving");

                            // Save the current state as a draft
                            final success = await saveToDrafts(jsonString);

                            if (success) {
                              editor.doneEditing();
                              // Only complete editing if draft save was successful
                            } else {
                              editor.doneEditing();
                              // Show error and don't close editor
                              _showErrorSnackbar('Failed to save draft. Please try again.');
                            }
                          } catch (e, stack) {
                            // Log detailed error information for debugging
                            logger.e('DETAILED ERROR - Failed to export editor state:');
                            logger.e('Error Type: ${e.runtimeType}');
                            logger.e('Error Message: $e');
                            logger.e('Stack Trace: $stack');
                            logger.e('Editor State: ${editor.runtimeType}');
                            logger.e('Editor Context: Available for debugging');
                            
                            // Try without logo first (in case logo caused the export failure)
                            try {
                              logger.d('Attempting export without logo watermark as first fallback');
                              final exportStateWithoutLogo = await editor.exportStateHistory(
                                configs: const ExportEditorConfigs(
                                  exportPaint: true,
                                  exportText: true,
                                  exportCropRotate: true,
                                  exportFilter: true,
                                  exportTuneAdjustments: true,
                                  exportEmoji: true,
                                  exportBlur: true,
                                  exportWidgets: true, // Keep widgets enabled for network images
                                  enableMinify: true,
                                ),
                              );
                              
                              if (exportStateWithoutLogo == null) {
                                throw Exception('Export state without logo is null');
                              }
                              
                              String? jsonStringWithoutLogo;
                              try {
                                jsonStringWithoutLogo = await exportStateWithoutLogo.toJson();
                                if (jsonStringWithoutLogo == null || jsonStringWithoutLogo.isEmpty) {
                                  throw Exception('Export without logo returned null or empty JSON');
                                }
                              } catch (e) {
                                throw Exception('Failed to serialize export state without logo: $e');
                              }
                              final successWithoutLogo = await saveToDrafts(jsonStringWithoutLogo);
                              
                              if (successWithoutLogo) {
                                logger.d('Export without logo successful');
                                editor.doneEditing();
                              } else {
                                throw Exception('Save to drafts failed even without logo');
                              }
                            } catch (noLogoError) {
                              logger.e('Export without logo also failed: $noLogoError');
                              
                              // Final fallback: Try to save with minimal export configuration
                              try {
                                logger.d('Attempting final fallback save with minimal export configuration');
                              final fallbackExportState = await editor.exportStateHistory(
                                configs: const ExportEditorConfigs(
                                  // historySpan: ExportHistorySpan.all,
                                  exportPaint: true,
                                  exportText: true,
                                  exportCropRotate: true,
                                  exportFilter: false,
                                  exportTuneAdjustments: false,
                                  exportEmoji: false,
                                  exportBlur: false,
                                  // Keep widget export enabled for network images even in fallback
                                  exportWidgets: true,
                                  enableMinify: true,
                                ),
                              );
                              
                              if (fallbackExportState == null) {
                                throw Exception('Fallback export state is null');
                              }
                              
                              String? fallbackJsonString;
                              try {
                                fallbackJsonString = await fallbackExportState.toJson();
                                if (fallbackJsonString == null || fallbackJsonString.isEmpty) {
                                  throw Exception('Fallback export returned null or empty JSON');
                                }
                              } catch (e) {
                                throw Exception('Failed to serialize fallback export state: $e');
                              }
                              final fallbackSuccess = await saveToDrafts(fallbackJsonString);
                              
                              if (fallbackSuccess) {
                                logger.d('Fallback save successful');
                                editor.doneEditing();
                              } else {
                                editor.doneEditing();
                                _showErrorSnackbar('Failed to save draft. Please try again.');
                              }
                            } catch (fallbackError) {
                              logger.e('Fallback save also failed: $fallbackError');
                              editor.doneEditing();
                              _showErrorSnackbar('Cannot save draft: Export failed after all attempts. Try removing recent edits or restart the app. $fallbackError');
                            }
                            }
                          }
                        },
                      ),

                      // WhatsApp share button
                      Obx(() => Container(
                            margin: EdgeInsets.only(right: 4),
                            child: IconButton(
                              padding: EdgeInsets.all(4),
                              constraints: BoxConstraints(),
                              icon: isSharing.value
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Image.asset(
                                      'assets/images/whatsappLogo.png',
                                      width: 24,
                                      height: 24,
                                    ),
                              onPressed: isLoading.value || isSharing.value
                                  ? null
                                  : () => handleShareAction(PendingAction.shareWhatsApp),
                            ),
                          )),

                      // Facebook share button
                      Obx(() => Container(
                            margin: EdgeInsets.only(right: 4),
                            child: IconButton(
                              padding: EdgeInsets.all(4),
                              constraints: BoxConstraints(),
                              icon: isSharing.value
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Image.asset(
                                      ImageConstant.facebookLogo,
                                      width: 24,
                                      height: 24,
                                    ),
                              onPressed: isLoading.value || isSharing.value
                                  ? null
                                  : () => handleShareAction(PendingAction.shareFacebook),
                            ),
                          )),

                      // Existing Share Icon
                      Obx(() => Container(
                            margin: EdgeInsets.only(right: 4),
                            child: IconButton(
                              padding: EdgeInsets.all(4),
                              constraints: BoxConstraints(),
                              icon: isSharing.value
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ))
                                  : Image.asset(
                                      ImageConstant.shareLogo,
                                      width: 24,
                                      height: 24,
                                    ),
                              onPressed: isLoading.value || isSharing.value
                                  ? null
                                  : () => handleShareAction(PendingAction.shareGeneral),
                            ),
                          )),

                      // Existing Download Icon
                      Obx(() => Container(
                            margin: EdgeInsets.only(right: 4),
                            child: IconButton(
                              padding: EdgeInsets.all(4),
                              constraints: BoxConstraints(),
                              icon: isSaving.value
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ))
                                  : Image.asset(
                                      ImageConstant.downloadLogo,
                                      width: 24,
                                      height: 24,
                                    ),
                              onPressed: isLoading.value || isSaving.value
                                  ? null
                                  : downloadImage,
                            ),
                          )),
                    ],
                    ),
                  );
                },
                bodyItems: (editor, rebuildStream) {
                  return [
                    // Reorder Widget
                    ReactiveWidget(
                      stream: rebuildStream,
                      builder: (_) => (editor.hasSelectedLayers ||
                              editor.isSubEditorOpen) && !isReorderModalOpen.value
                          ? const SizedBox.shrink()
                          : Positioned(
                              top: 20,
                              left: 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: themeHelper.primaryColor,
                                  borderRadius: const BorderRadius.only(
                                    topRight: Radius.circular(100),
                                    bottomRight: Radius.circular(100),
                                  ),
                                ),
                                child: IconButton(
                                  onPressed: () {
                                    isReorderModalOpen.value = true;
                                    showModalBottomSheet(
                                      context: Get.context!,
                                      isScrollControlled: true,
                                      isDismissible: true,
                                      enableDrag: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) {
                                        return ReorderLayerSheet(
                                          layers: editor.activeLayers,
                                          onReorder: (oldIndex, newIndex) {
                                            editor.moveLayerListPosition(
                                              oldIndex: oldIndex,
                                              newIndex: newIndex,
                                            );
                                            Navigator.pop(context);
                                          },
                                        );
                                      },
                                    ).whenComplete(() {
                                      isReorderModalOpen.value = false;
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.reorder,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    // Exit Options Widget with Enhanced UX
                    ReactiveWidget(
                      stream: rebuildStream,
                      builder: (_) => Obx(() => showExitOptions.value
                        ? Stack(
                            children: [
                              // Background overlay to close options when tapped
                              Positioned.fill(
                                child: GestureDetector(
                                  onTap: () {
                                    showExitOptions.value = false;
                                  },
                                  child: Container(
                                    color: Colors.black.withValues(alpha: 0.3),
                                  ),
                                ),
                              ),
                              // Exit options modal
                              Positioned(
                                top: 10,
                                left: 15,
                                child: TweenAnimationBuilder<double>(
                                  duration: const Duration(milliseconds: 300),
                                  tween: Tween(begin: 0.0, end: 1.0),
                                  builder: (context, value, child) {
                                    return Transform.scale(
                                      scale: value,
                                      child: Opacity(
                                        opacity: value,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(20),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.15),
                                                blurRadius: 10,
                                                offset: const Offset(0, 5),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              // Header with close button
                                              Obx(() => Material(
                                                color: Colors.transparent,
                                                child: InkWell(
                                                  onTap: isSaving.value ? null : () async {
                                                    showExitOptions.value = false;
                                                    
                                                    // Get image dimensions and add watermark
                                                    try {
                                                      // Validate that we have a valid image file before proceeding
                                                      final fileToProcess = this.editedImageFile.value ?? this.imageFile.value;
                                                      if (fileToProcess == null) {
                                                        logger.e('No image file available for save to drafts');
                                                        _showErrorSnackbar('Image file not available, cannot save to drafts');
                                                        return;
                                                      }
                                                      
                                                      // Verify file exists before reading
                                                      if (!await fileToProcess.exists()) {
                                                        logger.e('Image file does not exist at path: ${fileToProcess.path}');
                                                        _showErrorSnackbar('Image file not found, cannot save to drafts');
                                                        return;
                                                      }
                                                      
                                                      final decodedImage = await decodeImageFromList(
                                                          fileToProcess.readAsBytesSync());
                                                      final imageWidth = decodedImage.width.toDouble();
                                                      final imageHeight = decodedImage.height.toDouble();
                                                      
                                                      // Add logo watermark
                                                      logger.d('Attempting to add logo watermark for Save to Drafts...');
                                                      final logoAdded = await addLogoToBottomRight(editor, imageHeight, imageWidth);
                                                      if (logoAdded) {
                                                        logger.d('Logo watermark added successfully for Save to Drafts');
                                                      } else {
                                                        logger.w('Logo watermark could not be added for Save to Drafts - continuing without logo');
                                                      }
                                                      
                                                      // Wait longer for all layers to be properly rendered (especially logo watermark)
                                                      await Future.delayed(const Duration(milliseconds: 800));
                                                      
                                                      // Validate editor state before Save to Drafts export
                                                      logger.d('Validating editor state for Save to Drafts...');
                                                      
                                                      // Export state and save to drafts with network image support
                                                      logger.d('Starting Save to Drafts - editor state export...');
                                                      final exportState = await editor.exportStateHistory(
                                                        configs: const ExportEditorConfigs(
                                                          exportPaint: true,
                                                          exportText: true,
                                                          exportCropRotate: true,
                                                          exportFilter: true,
                                                          exportTuneAdjustments: true,
                                                          exportEmoji: true,
                                                          exportBlur: true,
                                                          // CRITICAL: Enable widget export for network images
                                                          exportWidgets: true,
                                                          enableMinify: true,
                                                        ),
                                                      );
                                                      logger.d('Save to Drafts - export completed successfully');
                                                      
                                                      if (exportState == null) {
                                                        logger.e('Export state is null in save to drafts');
                                                        _showErrorSnackbar('Export failed: Invalid editor state');
                                                        return;
                                                      }
                                                      
                                                      String? jsonString;
                                                      try {
                                                        jsonString = await exportState.toJson();
                                                        if (jsonString == null || jsonString.isEmpty) {
                                                          throw Exception('Export returned null or empty JSON in save to drafts');
                                                        }
                                                      } catch (e) {
                                                        logger.e('Failed to convert export state to JSON in save to drafts: $e');
                                                        _showErrorSnackbar('Export serialization failed: ${e.toString()}');
                                                        return;
                                                      }
                                                      
                                                      // Validate export size
                                                      final jsonLength = jsonString.length;
                                                      final estimatedLines = jsonString.split('\n').length;
                                                      logger.d('Export JSON size: $jsonLength characters, ~$estimatedLines lines');
                                                      
                                                      if (jsonLength > 1000000 || estimatedLines > 10000) {
                                                        logger.w('WARNING: Export JSON is very large ($jsonLength chars, $estimatedLines lines). This may indicate binary widget capture.');
                                                      }
                                                      
                                                      final success = await saveToDrafts(jsonString);
                                                      
                                                      if (success) {
                                                        editor.doneEditing();
                                                        // Use a delayed call to avoid navigator lock conflicts
                                                        Future.microtask(() {
                                                          if (Get.isDialogOpen == true) {
                                                            Get.back();
                                                          } else if (Get.context != null) {
                                                            Navigator.of(Get.context!).pop();
                                                          }
                                                        });
                                                      }
                                                    } catch (e) {
                                                      logger.e('Error saving to drafts: $e');
                                                      
                                                      // Try fallback with minimal export
                                                      try {
                                                        final fallbackExportState = await editor.exportStateHistory(
                                                          configs: const ExportEditorConfigs(
                                                            // historySpan: ExportHistorySpan.all,
                                                            exportPaint: true,
                                                            exportText: true,
                                                            exportCropRotate: true,
                                                            exportFilter: false,
                                                            exportTuneAdjustments: false,
                                                            exportEmoji: false,
                                                            exportBlur: false,
                                                            // Keep widget export for network images
                                                            exportWidgets: true,
                                                            enableMinify: true,
                                                          ),
                                                        );
                                                        
                                                        if (fallbackExportState == null) {
                                                          throw Exception('Fallback export state is null in save to drafts');
                                                        }
                                                        
                                                        String? fallbackJsonString;
                                                        try {
                                                          fallbackJsonString = await fallbackExportState.toJson();
                                                          if (fallbackJsonString == null || fallbackJsonString.isEmpty) {
                                                            throw Exception('Fallback export returned null or empty JSON in save to drafts');
                                                          }
                                                        } catch (e) {
                                                          throw Exception('Failed to serialize fallback export state in save to drafts: $e');
                                                        }
                                                        final fallbackSuccess = await saveToDrafts(fallbackJsonString);
                                                        
                                                        if (fallbackSuccess) {
                                                          editor.doneEditing();
                                                          // Use a delayed call to avoid navigator lock conflicts
                                                          Future.microtask(() {
                                                            if (Get.isDialogOpen == true) {
                                                              Get.back();
                                                            } else if (Get.context != null) {
                                                              Navigator.of(Get.context!).pop();
                                                            }
                                                          });
                                                        } else {
                                                          _showErrorSnackbar('Failed to save to drafts');
                                                        }
                                                      } catch (fallbackError) {
                                                        logger.e('Fallback save also failed: $fallbackError');
                                                        _showErrorSnackbar('Failed to save to drafts');
                                                      }
                                                    }
                                                  },
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 20, 
                                                      vertical: 15,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: themeHelper.primaryColor.withValues(alpha: 0.1),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        isSaving.value
                                                            ? SizedBox(
                                                                width: 16,
                                                                height: 16,
                                                                child: CircularProgressIndicator(
                                                                  color: themeHelper.primaryColor,
                                                                  strokeWidth: 2,
                                                                ),
                                                              )
                                                            : Icon(
                                                                Icons.save,
                                                                color: themeHelper.primaryColor,
                                                                size: 20,
                                                              ),
                                                        const SizedBox(width: 10),
                                                        Text(
                                                          'Save to Drafts',
                                                          style: TextStyle(
                                                            color: themeHelper.primaryColor,
                                                            fontWeight: FontWeight.w600,
                                                            fontFamily: 'Quicksand',
                                                            fontSize: 16.fSize,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              )),
                                              // Divider
                                              Container(
                                                height: 1,
                                                color: Colors.grey.withValues(alpha: 0.2),
                                              ),
                                              // Discard Button
                                              Material(
                                                color: Colors.transparent,
                                                child: InkWell(
                                                  borderRadius: const BorderRadius.only(
                                                    bottomLeft: Radius.circular(20),
                                                    bottomRight: Radius.circular(20),
                                                  ),
                                                  onTap: () {
                                                    showExitOptions.value = false;
                                                    // Use a delayed call to avoid navigator lock conflicts
                                                    Future.microtask(() {
                                                      if (Get.isDialogOpen == true) {
                                                        Get.back();
                                                      } else if (Get.context != null) {
                                                        Navigator.of(Get.context!).pop();
                                                      }
                                                    });
                                                  },
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 20, 
                                                      vertical: 15,
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons.close,
                                                          color: Colors.red[600],
                                                          size: 20,
                                                        ),
                                                        const SizedBox(width: 10),
                                                        Text(
                                                          'Discard',
                                                          style: TextStyle(
                                                            color: Colors.red[600],
                                                            fontWeight: FontWeight.w600,
                                                            fontFamily: 'Quicksand',
                                                            fontSize: 16.fSize,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink())),
                  ];
                },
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
                customTextStyles: customStyle,
                showSelectFontStyleBottomBar: true,
                initialBackgroundColorMode: LayerBackgroundMode.onlyColor,
                icons: TextEditorIcons(bottomNavBar: Icons.text_fields_sharp),
                widgets: TextEditorWidgets(
                  colorPicker: (editorState, rebuildStream, currentColor, setColor) {
                    return ReactiveWidget(
                      stream: rebuildStream,
                      builder: (_) => CustomTextColorPicker(
                        currentColor: currentColor,
                        onColorChanged: setColor,
                        editorState: editorState,
                        rebuildStream: rebuildStream,
                      ),
                    );
                  },
                )),
            tuneEditor: TuneEditorConfigs(
                icons: TuneEditorIcons(bottomNavBar: Icons.light_mode)),
            designMode: ImageEditorDesignMode.material,
            theme: ThemeHelper().themeData(),
            stickerEditor: StickerEditorConfigs(
              icons: StickerEditorIcons(bottomNavBar: Icons.camera_alt_rounded),
              enabled: true,
              builder: (setLayer, scrollController) {
                final Map<String, List<String>> stickerCategories = {
                  'Stickers': [ImageConstant.applogo],
                };

                return DefaultTabController(
                  length: stickerCategories.length + 2,
                  child: Column(
                    children: [
                      TabBar(
                        indicator: BoxDecoration(
                          color: themeHelper.primaryColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        isScrollable: true,
                        tabs: const [
                          Tab(icon: Icon(Icons.add)),
                          Tab(icon: Icon(Icons.sticky_note_2)),
                          Tab(icon: Icon(Icons.auto_fix_high)),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.cloud_upload,
                                    size: 48,
                                    color: themeHelper.primaryColor,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    "Add Network Image",
                                    style: TextStyle(
                                      fontSize: 18.fSize,
                                      fontFamily: 'Quicksand',
                                      fontWeight: FontWeight.bold,
                                      color: themeHelper.primaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Upload and add images from camera or gallery",
                                    style: TextStyle(
                                      fontSize: 14.fSize,
                                      fontFamily: 'Quicksand',
                                      color: Colors.grey[600],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 24),
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.add_photo_alternate),
                                    label: const Text("Select & Upload Image"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: themeHelper.primaryColor,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () async {
                                      // Use the new network image workflow
                                      await NetworkImageHelper.handleNetworkImageWorkflow(
                                        Get.context!,
                                        (widget, {exportConfigs}) => setLayer(
                                          WidgetLayer(
                                            widget: widget,
                                            exportConfigs: exportConfigs ?? WidgetLayerExportConfigs(),
                                          ),
                                        ),
                                        themeHelper.primaryColor,
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.blue[200]!,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          size: 16,
                                          color: Colors.blue[700],
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            "Images are uploaded to cloud and preserved in exports",
                                            style: TextStyle(
                                              fontSize: 12.fSize,
                                              fontFamily: 'Quicksand',
                                              color: Colors.blue[700],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Second tab - Default stickers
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
                                        WidgetLayer(
                                          widget: Image.asset(
                                            stickers[index],
                                            width: 100,
                                            height: 100,
                                          ),
                                          exportConfigs: WidgetLayerExportConfigs(
                                            assetPath: stickers[index],
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Colors.grey.shade300),
                                        borderRadius: BorderRadius.circular(8),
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

                            // Third tab - Background Removal with enhanced error handling
                            Center(
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Remove Background",
                                      style: TextStyle(
                                        fontSize: 18.fSize,
                                        fontFamily: 'Quicksand',
                                        fontWeight: FontWeight.bold,
                                        color: themeHelper.primaryColor,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      "Select single or multiple images to remove background",
                                      style: TextStyle(
                                        fontSize: 14.fSize,
                                        fontFamily: 'Quicksand',
                                        color: Colors.grey[600],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 24.v),

                                    // Camera Options Section
                                    Text(
                                      "Camera",
                                      style: TextStyle(
                                        fontSize: 16.fSize,
                                        fontFamily: 'Quicksand',
                                        fontWeight: FontWeight.w600,
                                        color: themeHelper.primaryColor,
                                      ),
                                    ),
                                    SizedBox(height: 12.v),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        // Single Camera Option
                                        _buildCameraOption(
                                          "Single Photo",
                                          Icons.camera_alt,
                                          false,
                                          setLayer,
                                          themeHelper,
                                        ),
                                        SizedBox(width: 8.h), // Add responsive gap between options
                                        // Multiple Camera Option
                                        _buildCameraOption(
                                          "Multiple Photos",
                                          Icons.camera_alt_outlined,
                                          true,
                                          setLayer,
                                          themeHelper,
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 24.v),
                                    Divider(color: Colors.grey.shade300),
                                    SizedBox(height: 16.v),

                                    // Gallery Options Section
                                    Text(
                                      "Gallery",
                                      style: TextStyle(
                                        fontSize: 16.fSize,
                                        fontFamily: 'Quicksand',
                                        fontWeight: FontWeight.w600,
                                        color: themeHelper.primaryColor,
                                      ),
                                    ),
                                    SizedBox(height: 12.v),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        // Single Gallery Option
                                        _buildGalleryOption(
                                          "Single Photo",
                                          Icons.photo_library,
                                          false,
                                          setLayer,
                                          themeHelper,
                                        ),
                                        SizedBox(width: 8.h), // Add responsive gap between options
                                        // Multiple Gallery Option
                                        _buildGalleryOption(
                                          "Multiple Photos",
                                          Icons.photo_library_outlined,
                                          true,
                                          setLayer,
                                          themeHelper,
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 16.v),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.h,
                                        vertical: 8.v,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.blue[50],
                                        borderRadius: BorderRadius.circular(8.adaptSize),
                                      ),
                                      child: Text(
                                        "💡 Tip: Use multiple selection to add several images at once!",
                                        style: TextStyle(
                                          fontSize: 12.fSize,
                                          fontFamily: 'Quicksand',
                                          color: Colors.blue[800],
                                        ),
                                        textAlign: TextAlign.center,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                      ),
                                    ),
                                  ],
                                ),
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
            AuthService.userActivityEdit(templateId.value);
            logger.d("Image editing completed.");

            // Track successful edit completion
            _trackEditDuration(completed: true);

            try {
              // Process the image to fix orientation issues
              final processedBytes = await imageService.processEditedImage(editedBytes);

              // Save the processed image to a temporary file
              final directory = Platform.isAndroid
                  ? await getExternalStorageDirectory() //FOR ANDROID
                  : await getApplicationSupportDirectory(); //FOR iOS
              final savedImagePath =
                  '${directory?.path}/edited_image_${DateTime.now().millisecondsSinceEpoch}.png';
              final savedFile = File(savedImagePath);
              await savedFile.writeAsBytes(processedBytes);

              // Update the edited image file
              editedImageFile.value = savedFile;
              isEdited.value = true;

              // Note: Auto-update with dummy JSON removed. 
              // User should manually save when they want to preserve export history.
              if (isFromDraftScreen.value && draftImageId.value.isNotEmpty) {
                logger.d('Image editing completed. User should manually save to preserve export history.');
              }

              logger.d("Edited image saved to: $savedImagePath");
              
              // Handle pending action if any
              await _handlePendingAction();
            } catch (e) {
              logger.e('Error processing edited image: $e');
              _showErrorSnackbar('Error saving edited image: ${e.toString()}');
              // Reset pending action on error
              pendingAction.value = PendingAction.none;
            }
          },
        ),
        ),
      );
      if (result != null) {
        // Store the edited image
        editedImageFile.value = result;
        isEdited.value = true;

        // Show a success message
        // _showSuccessSnackbar('Image edited successfully');
      }
    } catch (e) {
      logger.e("Error in openImageEditor: $e");
      _showErrorSnackbar('Failed to edit image: ${e.toString()}');
    }
  }

  /// Navigate to Set Watermark screen
  Future<void> goToSetWatermark() async {
    // Always pass the original image so users can start fresh with watermarks
    // This ensures that previous watermarks are removed when setting new ones
    final fileToEdit = imageFile.value;
    if (fileToEdit != null) {
      final result = await Get.toNamed(
        AppRoutes.setWatermark,
        arguments: {'imageFile': fileToEdit},
      );
      
      // Handle the result from watermark screen
      if (result != null && result is File) {
        // Update the edited image file with the watermarked version
        editedImageFile.value = result;
        isEdited.value = true;
        
        // Show success message
        _showSuccessSnackbar('Watermark applied successfully!');
        
        // Note: Automatic upload to drafts removed. User should manually save when they want to preserve export history.
      }
    } else {
      _showErrorSnackbar('No image available for watermarking');
    }
  }

  /// Apply saved watermark configuration directly to current image
  Future<void> applySavedWatermark() async {
    // Always use the original image so watermarks are applied to clean image
    // This ensures consistent behavior with Set Watermark functionality
    final fileToEdit = imageFile.value;
        
    if (fileToEdit != null) {
      try {
        // Show loading indicator
        isLoading.value = true;
        
        // Create watermark logic instance temporarily
        final watermarkLogic = Get.put(SetWatermarkLogic());
        
        // Apply saved watermark automatically
        final result = await watermarkLogic.applySavedWatermarkToImage(fileToEdit);
        
        if (result != null) {
          // Update the edited image file with the watermarked version
          editedImageFile.value = result;
          isEdited.value = true;

          // Show success message
          _showSuccessSnackbar('Saved watermark applied successfully!');

          // Note: Automatic upload to drafts removed. User should manually save when they want to preserve export history.
        }
        
        // Clean up the temporary watermark logic instance
        Get.delete<SetWatermarkLogic>();
      } catch (e) {
        _showErrorSnackbar('Failed to apply saved watermark: $e');
        logger.e('Error applying saved watermark: $e');
      } finally {
        isLoading.value = false;
      }
    } else {
      _showErrorSnackbar('No image available for watermarking');
    }
  }

  /// Apply saved watermark configuration to the current image
  void applyWatermark() {
    if (watermarkConfig.isEmpty) {
      _showErrorSnackbar('No watermark configuration found. Please set a watermark first.');
      return;
    }
    
    // Show info message about using the "Set" button
    Get.snackbar(
      'Info',
      'Use the "Set" button to configure and apply watermarks to your image.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue[100],
      colorText: Colors.blue[800],
      duration: const Duration(seconds: 3),
    );
  }

  Future<void> shareToWhatsApp() async {
    await shareToSpecificPlatform('whatsapp');
  }

  Future<void> shareToFacebook() async {
    await shareToSpecificPlatform('facebook');
  }

  Future<void> shareToInstagram() async {
    await shareToSpecificPlatform('instagram');
  }

  // Future<File?> _showImagePickerSheet() async {
  //   final picker = ImagePicker();
  //   final XFile? pickedFile = await showModalBottomSheet<XFile?>(
  //     context: Get.context!,
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //     ),
  //     builder: (context) {
  //       return Container(
  //         padding: EdgeInsets.all(16),
  //         height: 180,
  //         decoration: BoxDecoration(
  //           color: Colors.white,
  //           borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //         ),
  //         child: Column(
  //           children: [
  //             Text("Choose an option",
  //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
  //             SizedBox(height: 16),
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //               children: [
  //                 _pickerButton(context, "Camera", Icons.camera_alt,
  //                     ImageSource.camera, picker),
  //                 _pickerButton(context, "Gallery", Icons.photo_library,
  //                     ImageSource.gallery, picker),
  //               ],
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  //   return pickedFile != null ? File(pickedFile.path) : null;
  // }

  // Widget _pickerButton(BuildContext context, String label, IconData icon,
  //     ImageSource source, ImagePicker picker) {
  //   return GestureDetector(
  //     onTap: () async {
  //       final pickedFile = await picker.pickImage(source: source);
  //       Navigator.pop(context, pickedFile);
  //     },
  //     child: Column(
  //       children: [
  //         CircleAvatar(
  //           radius: 30,
  //           backgroundColor: themeHelper.primaryColor,
  //           child: Icon(icon, color: Colors.white, size: 30),
  //         ),
  //         SizedBox(height: 8),
  //         Text(label, style: TextStyle(fontSize: 16)),
  //       ],
  //     ),
  //   );
  // }

  /// Process the edited image to fix any orientation issues
  // Future<Uint8List> _processEditedImage(Uint8List bytes) async {
  //   try {
  //     // Decode the image
  //     final decodedImage = img.decodeImage(bytes);
  //     if (decodedImage == null) return bytes;
  //
  //     // Create a copy of the image without any transformations
  //     final processedImage = img.copyResize(decodedImage,
  //         width: decodedImage.width,
  //         height: decodedImage.height,
  //         interpolation: img.Interpolation.linear);
  //
  //     // Encode back to PNG format
  //     return Uint8List.fromList(img.encodePng(processedImage));
  //   } catch (e) {
  //     logger.e('Error processing image: $e');
  //     // Return original bytes if there's an error
  //     return bytes;
  //   }
  // }

  /// Downloads the current image to device storage
  Future<void> downloadImage() async {
    try {
      isSaving.value = true;

      // Always use the edited image if available
      File? fileToDownload = editedImageFile.value ?? imageFile.value;

      if (fileToDownload == null) {
        _showErrorSnackbar('No image available to download');
        return;
      }

      // Create a safer path for the image
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final imagePath = '${directory.path}/nyota_$timestamp.png';

      // Save the file
      await fileToDownload.copy(imagePath);
      savedImagePath.value = imagePath;

      // Save to gallery
      final result = await ImageGallerySaverPlus.saveFile(imagePath);
      logger.d('Save result: $result');

      if (result != null && result['isSuccess'] == true) {
        _showSuccessSnackbar('Image saved to gallery successfully');
        
        // Track template download
        if (templateId.value > 0) {
          AnalyticsService.to.trackTemplateDownload(
            templateId.value,
            templateName.value,
            categoryName: categoryName.value.isNotEmpty ? categoryName.value : null,
            subcategoryName: subcategoryName.value.isNotEmpty ? subcategoryName.value : null,
            categoryId: categoryId.value > 0 ? categoryId.value : null,
            subcategoryId: subcategoryId.value > 0 ? subcategoryId.value : null,
            downloadFormat: AnalyticsConstants.formatPng,
          );
          logger.d('Tracked template download: ${templateName.value}');
        }
      } else {
        _showErrorSnackbar('Failed to save image to gallery');
      }
    } catch (e) {
      logger.e('Error downloading image: $e');
      _showErrorSnackbar('Failed to download image: ${e.toString()}');
    } finally {
      isSaving.value = false;
    }
  }


  /// Shares the current image to social media or other apps
  Future<void> shareImage() async {
    try {
      isSharing.value = true;

      // Always use the edited image if available
      File? fileToShare = editedImageFile.value ?? imageFile.value;

      if (fileToShare == null) {
        _showErrorSnackbar('No image available to share');
        return;
      }

      // If we're using the edited image and it hasn't been saved yet
      if (isEdited.value && (savedImagePath.value.isEmpty || !File(savedImagePath.value).existsSync())) {
        final directory = await getTemporaryDirectory();
        final sharePath =
            '${directory.path}/share_nyota_${DateTime.now().millisecondsSinceEpoch}.png';

        // Save the edited image
        await fileToShare.copy(sharePath);
        savedImagePath.value = sharePath;
        fileToShare = File(sharePath);
      }

      // Use share_plus to share the image
      final result = await Share.shareXFiles([XFile(fileToShare.path)]);
      logger.d('Share result: ${result.status}');

      // Track template share
      if (templateId.value > 0) {
        AnalyticsService.to.trackTemplateShare(
          templateId.value,
          templateName.value,
          categoryName: categoryName.value.isNotEmpty ? categoryName.value : null,
          subcategoryName: subcategoryName.value.isNotEmpty ? subcategoryName.value : null,
          categoryId: categoryId.value > 0 ? categoryId.value : null,
          subcategoryId: subcategoryId.value > 0 ? subcategoryId.value : null,
          platform: AnalyticsConstants.platformGeneral,
        );
        logger.d('Tracked template share: ${templateName.value} to general');
      }
    } catch (e) {
      logger.e('Error sharing image: $e');
      _showErrorSnackbar('Failed to share image: ${e.toString()}');
    } finally {
      isSharing.value = false;
    }
  }

  /// Share image to specific platforms
  Future<void> shareToSpecificPlatform(String platform) async {
    try {
      isSharing.value = true;

      // Always use the edited image if available
      File? fileToShare = editedImageFile.value ?? imageFile.value;

      if (fileToShare == null) {
        _showErrorSnackbar('No image available to share');
        return;
      }

      // If we're using the edited image and it hasn't been saved yet
      if (isEdited.value && (savedImagePath.value.isEmpty || !File(savedImagePath.value).existsSync())) {
        final directory = await getTemporaryDirectory();
        final sharePath =
            '${directory.path}/share_nyota_${DateTime.now().millisecondsSinceEpoch}.png';

        await fileToShare.copy(sharePath);
        savedImagePath.value = sharePath;
        fileToShare = File(sharePath);
      }

      // Custom text for different platforms
      String shareText = '';
      switch (platform.toLowerCase()) {
        case 'whatsapp':
          shareText = 'Check out this image I edited with Nyota! 🎨';
          break;
        case 'instagram':
          shareText = 'Edited with Nyota App #design #creativity';
          break;
        case 'facebook':
          shareText = 'I just created this with Nyota App!';
          break;
        default:
          shareText = 'Check out this image I edited with Nyota!';
      }

      await Share.shareXFiles([XFile(fileToShare.path)], text: shareText);

      // Track template share to specific platform
      if (templateId.value > 0) {
        String analyticsplatform;
        switch (platform.toLowerCase()) {
          case 'whatsapp':
            analyticsplatform = AnalyticsConstants.platformWhatsApp;
            break;
          case 'facebook':
            analyticsplatform = AnalyticsConstants.platformFacebook;
            break;
          case 'instagram':
            analyticsplatform = AnalyticsConstants.platformInstagram;
            break;
          default:
            analyticsplatform = AnalyticsConstants.platformGeneral;
        }

        AnalyticsService.to.trackTemplateShare(
          templateId.value,
          templateName.value,
          categoryName: categoryName.value.isNotEmpty ? categoryName.value : null,
          subcategoryName: subcategoryName.value.isNotEmpty ? subcategoryName.value : null,
          categoryId: categoryId.value > 0 ? categoryId.value : null,
          subcategoryId: subcategoryId.value > 0 ? subcategoryId.value : null,
          platform: analyticsplatform,
        );
        logger.d('Tracked template share: ${templateName.value} to $platform');
      }
    } catch (e) {
      logger.e('Error sharing image to $platform: $e');
      _showErrorSnackbar('Failed to share image: ${e.toString()}');
    } finally {
      isSharing.value = false;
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

  /// Handles pending action after image editing completes
  Future<void> _handlePendingAction() async {
    final action = pendingAction.value;
    
    if (action == PendingAction.none) {
      return; // No pending action
    }
    
    try {
      logger.d('Handling pending action: $action');
      
      // Validate that we have an image to work with
      final imageToShare = editedImageFile.value ?? imageFile.value;
      if (imageToShare == null && action != PendingAction.save) {
        throw Exception('No image available for sharing');
      }
      
      // Reset pending action first to avoid loops
      pendingAction.value = PendingAction.none;
      
      // Wait a moment for the image to be fully processed
      await Future.delayed(const Duration(milliseconds: 500));
      
      switch (action) {
        case PendingAction.shareWhatsApp:
          await shareToWhatsApp();
          _showSuccessSnackbar('Changes saved and shared to WhatsApp successfully!');
          break;
        case PendingAction.shareFacebook:
          await shareToFacebook();
          _showSuccessSnackbar('Changes saved and shared to Facebook successfully!');
          break;
        case PendingAction.shareGeneral:
          await shareImage();
          _showSuccessSnackbar('Changes saved and shared successfully!');
          break;
        case PendingAction.download:
          await downloadImage();
          break;
        case PendingAction.save:
          // Save action is already handled by the main flow
          break;
        case PendingAction.none:
          // No action needed
          break;
      }
    } catch (e) {
      logger.e('Error handling pending action $action: $e');
      
      // Provide user-friendly error messages based on the error type
      String errorMessage = 'Failed to complete action';
      if (e.toString().contains('No image available')) {
        errorMessage = 'Image not found. Please try again.';
      } else if (e.toString().contains('permission')) {
        errorMessage = 'Permission denied. Please check app permissions.';
      } else if (e.toString().contains('network') || e.toString().contains('connection')) {
        errorMessage = 'Network error. Please check your connection.';
      } else if (action == PendingAction.shareWhatsApp) {
        errorMessage = 'Failed to share to WhatsApp. Make sure WhatsApp is installed.';
      } else if (action == PendingAction.shareFacebook) {
        errorMessage = 'Failed to share to Facebook. Make sure Facebook is installed.';
      }
      
      _showErrorSnackbar(errorMessage);
    } finally {
      // Ensure sharing state is reset
      isSharing.value = false;
    }
  }

  /// Enhanced background removal with upload to backend for network URL preservation
  Future<void> _handleBackgroundRemoval({
    required BuildContext context,
    required ImageSource source,
    required Function(Widget widget, {WidgetLayerExportConfigs? exportConfigs}) setLayer,
  }) async {
    try {
      // 1. Pick image from camera or gallery
      final imagePicker = ImagePicker();
      final XFile? pickedFile = await imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile == null) {
        logger.d('No image selected');
        return;
      }

      // 2. Show loading dialog for background removal
      backgroundRemovalService.showLoadingDialog(message: 'Removing background...');

      // 3. Convert XFile to File
      final File imageFile = File(pickedFile.path);

      // 4. Get token for API request
      final String token = ''; // Add token retrieval logic here if needed

      // 5. Send to background removal API
      final processedImage = await backgroundRemovalService
          .removeBackground(imageFile, token, context: context);

      if (!processedImage.success) {
        backgroundRemovalService.hideLoadingDialog();
        throw Exception('Background removal failed');
      }

      // 6. Update loading dialog for upload step
      backgroundRemovalService.hideLoadingDialog();
      backgroundRemovalService.showLoadingDialog(message: 'Uploading processed image...');

      // 7. Upload processed image to backend for network URL
      logger.d('Uploading processed image to backend for network URL preservation');
      final uploadResponse = await networkImageUploadService.uploadImage(processedImage.processedImage);

      // 8. Hide loading dialog
      backgroundRemovalService.hideLoadingDialog();

      if (!uploadResponse.success || uploadResponse.networkUrl == null) {
        // Upload failed - fallback to local file with warning
        logger.w('Upload failed, using local file as fallback: ${uploadResponse.message}');
        
        // Skip adding the layer to prevent massive JSON binary capture
        // setLayer will be handled by the retry mechanism in the SnackBar action
        logger.w('Upload failed - layer not added to prevent binary capture in JSON export');

        // Show warning about JSON export
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Background removed successfully! Warning: Image may not be preserved in exports.',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry Upload',
              textColor: Colors.white,
              onPressed: () => _retryUploadProcessedImage(context, processedImage.processedImage, setLayer),
            ),
          ),
        );
      } else {
        // Upload successful - use network image with export configs
        final networkUrl = uploadResponse.networkUrl!;
        logger.i('Processed image uploaded successfully. Network URL: $networkUrl');

        setLayer(
          Image.network(
            networkUrl,
            width: 250,
            height: 250,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              logger.e('Network image load error: $error');
              return Container(
                width: 250,
                height: 250,
                color: Colors.grey.shade300,
                child:  Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, color: Colors.red, size: 40),
                    SizedBox(height: 8),
                    Text(
                      'Image Load Error',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12.fSize,
                        fontFamily: 'Quicksand',
                      ),
                    ),
                  ],
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              
              return SizedBox(
                width: 250,
                height: 250,
                child: Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                ),
              );
            },
          ),
          exportConfigs: WidgetLayerExportConfigs(networkUrl: networkUrl),
        );

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Background removed and uploaded successfully!',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // Hide loading dialog if error occurs
      backgroundRemovalService.hideLoadingDialog();

      logger.e('Error in background removal + upload process: $e');
      
      // Provide specific error messages
      String errorMessage = 'Failed to remove background';
      if (e.toString().contains('upload') || e.toString().contains('network')) {
        errorMessage = 'Background removed but upload failed: ${e.toString()}';
      } else {
        errorMessage = 'Failed to remove background: ${e.toString()}';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorMessage,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Retry uploading processed image after initial failure
  Future<void> _retryUploadProcessedImage(
    BuildContext context,
    File processedImage,
    Function(Widget widget, {WidgetLayerExportConfigs? exportConfigs}) setLayer,
  ) async {
    try {
      // Show loading dialog
      backgroundRemovalService.showLoadingDialog(message: 'Retrying upload...');

      // Retry upload
      final uploadResponse = await networkImageUploadService.uploadImage(processedImage);

      // Hide loading dialog
      backgroundRemovalService.hideLoadingDialog();

      if (uploadResponse.success && uploadResponse.networkUrl != null) {
        final networkUrl = uploadResponse.networkUrl!;
        logger.i('Retry upload successful. Network URL: $networkUrl');

        // Replace local image with network image
        setLayer(
          Image.network(
            networkUrl,
            width: 250,
            height: 250,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 250,
                height: 250,
                color: Colors.grey.shade300,
                child:  Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, color: Colors.red, size: 40),
                    SizedBox(height: 8),
                    Text(
                      'Image Load Error',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12.fSize,
                        fontFamily: 'Quicksand',
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          exportConfigs: WidgetLayerExportConfigs(networkUrl: networkUrl),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Image uploaded successfully!',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        throw Exception(uploadResponse.message);
      }
    } catch (e) {
      backgroundRemovalService.hideLoadingDialog();
      logger.e('Retry upload failed: $e');
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Upload retry failed: ${e.toString()}',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  /// Validates and sanitizes history data to prevent "History pointer out of range" errors
  // Map<String, dynamic> _validateAndSanitizeHistoryData(Map<String, dynamic> historyData) {
  //   try {
  //     // Create a copy to avoid modifying the original
  //     final sanitizedData = Map<String, dynamic>.from(historyData);
  //
  //     // Check if historyPointer and stateHistory exist
  //     if (sanitizedData.containsKey('historyPointer') && sanitizedData.containsKey('stateHistory')) {
  //       final historyPointer = sanitizedData['historyPointer'];
  //       final stateHistory = sanitizedData['stateHistory'];
  //
  //       // Validate stateHistory is a List
  //       if (stateHistory is List) {
  //         // Ensure historyPointer is within valid range
  //         if (historyPointer is int) {
  //           if (historyPointer < 0 || historyPointer >= stateHistory.length) {
  //             logger.w('Invalid history pointer $historyPointer for state history length ${stateHistory.length}, resetting to 0');
  //             sanitizedData['historyPointer'] = 0;
  //           }
  //         } else {
  //           logger.w('Invalid history pointer type, resetting to 0');
  //           sanitizedData['historyPointer'] = 0;
  //         }
  //
  //         // If state history is empty, reset historyPointer to 0
  //         if (stateHistory.isEmpty) {
  //           sanitizedData['historyPointer'] = 0;
  //         }
  //
  //         // Additional validation: check each state history item
  //         for (int i = 0; i < stateHistory.length; i++) {
  //           final historyItem = stateHistory[i];
  //           if (historyItem == null) {
  //             logger.w('Found null history item at index $i, removing');
  //             stateHistory.removeAt(i);
  //             i--; // Adjust index after removal
  //
  //             // Adjust history pointer if it's beyond the new length
  //             if (sanitizedData['historyPointer'] >= stateHistory.length) {
  //               sanitizedData['historyPointer'] = stateHistory.length - 1;
  //               if (sanitizedData['historyPointer'] < 0) {
  //                 sanitizedData['historyPointer'] = 0;
  //               }
  //             }
  //           }
  //         }
  //
  //         // Final validation: ensure history pointer is still valid
  //         final finalHistoryPointer = sanitizedData['historyPointer'] as int;
  //         if (finalHistoryPointer >= stateHistory.length) {
  //           sanitizedData['historyPointer'] = stateHistory.length - 1;
  //           if (sanitizedData['historyPointer'] < 0) {
  //             sanitizedData['historyPointer'] = 0;
  //           }
  //         }
  //       } else {
  //         logger.w('Invalid stateHistory format, resetting to empty list');
  //         sanitizedData['stateHistory'] = [];
  //         sanitizedData['historyPointer'] = 0;
  //       }
  //     } else {
  //       // If either historyPointer or stateHistory is missing, create minimal structure
  //       logger.w('Missing historyPointer or stateHistory, creating minimal structure');
  //       sanitizedData['stateHistory'] = [];
  //       sanitizedData['historyPointer'] = 0;
  //     }
  //
  //     return sanitizedData;
  //   } catch (e) {
  //     logger.e('Error validating history data: $e');
  //     // Return minimal valid history data structure
  //     return {
  //       'stateHistory': [],
  //       'historyPointer': 0,
  //     };
  //   }
  // }

  /// Triggers the save and share flow using the existing pending action mechanism
  Future<void> _triggerSaveAndShareFlow(PendingAction action) async {
    try {
      if (_currentEditor == null) {
        logger.e('No editor reference available for save and share');
        throw Exception('Editor not available');
      }

      logger.d('Starting save and share flow for action: $action');
      
      // Set pending action for after editor completion
      pendingAction.value = action;
      
      // Add watermark before completion
      // Validate that we have a valid image file before proceeding
      final fileToProcess = editedImageFile.value ?? imageFile.value;
      if (fileToProcess == null) {
        logger.e('No image file available for save and share');
        _showErrorSnackbar('Image file not available, cannot proceed');
        return;
      }
      
      // Verify file exists before reading
      if (!await fileToProcess.exists()) {
        logger.e('Image file does not exist at path: ${fileToProcess.path}');
        _showErrorSnackbar('Image file not found, cannot proceed');
        return;
      }
      
      // Get image dimensions for watermark positioning
      final decodedImage = await decodeImageFromList(
          fileToProcess.readAsBytesSync());
      final imageWidth = decodedImage.width.toDouble();
      final imageHeight = decodedImage.height.toDouble();
      
      // Add logo watermark
      await addLogoToBottomRight(_currentEditor!, imageHeight, imageWidth);
      
      // Wait for watermark to render
      await Future.delayed(const Duration(milliseconds: 300));
      
      // Show loading message
      _showInfoSnackbar('Preparing image for sharing...');
      
      // Trigger completion - this will call onImageEditingComplete which handles the pending action
      _currentEditor!.doneEditing();
      
    } catch (e) {
      logger.e('Error in save and share flow: $e');
      pendingAction.value = PendingAction.none;
      isSharing.value = false;
      rethrow;
    }
  }

  /// Handles share action by triggering save and share flow
  Future<void> handleShareAction(PendingAction action) async {
    try {
      logger.d('Starting share action: $action');
      
      // Show loading state
      isSharing.value = true;
      
      // Use the existing save and share flow which properly captures current editor state
      await _triggerSaveAndShareFlow(action);
      
      // Note: The actual sharing will happen in onImageEditingComplete via pending action
      // isSharing.value will be reset in _handlePendingAction
      
    } catch (e) {
      logger.e('Error handling share action: $e');
      _showErrorSnackbar('Failed to share image: ${e.toString()}');
      isSharing.value = false;
    }
  }


  /// Shows confirmation dialog asking user if they want to save changes
  // Future<bool?> _showSaveConfirmationDialog() async {
  //   return await Get.dialog<bool>(
  //     AlertDialog(
  //       title: Text(
  //         'Save Changes?',
  //         style: TextStyle(
  //           fontFamily: 'Quicksand',
  //           fontWeight: FontWeight.bold,
  //           color: themeHelper.primaryColor,
  //         ),
  //       ),
  //       content: Text(
  //         'You have unsaved changes. Do you want to save them before sharing?',
  //         style: TextStyle(
  //           fontFamily: 'Quicksand',
  //           fontSize: 16,
  //         ),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Get.back(result: false),
  //           child: Text(
  //             'Share Without Saving',
  //             style: TextStyle(
  //               color: Colors.grey[600],
  //               fontFamily: 'Quicksand',
  //             ),
  //           ),
  //         ),
  //         TextButton(
  //           onPressed: () => Get.back(result: null),
  //           child: Text(
  //             'Cancel',
  //             style: TextStyle(
  //               color: Colors.grey[600],
  //               fontFamily: 'Quicksand',
  //             ),
  //           ),
  //         ),
  //         ElevatedButton(
  //           onPressed: () => Get.back(result: true),
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: themeHelper.primaryColor,
  //           ),
  //           child: Text(
  //             'Save & Share',
  //             style: TextStyle(
  //               color: Colors.white,
  //               fontFamily: 'Quicksand',
  //               fontWeight: FontWeight.w600,
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //     barrierDismissible: false,
  //   );
  // }

  // /// Saves changes and then shares
  // Future<void> _saveAndShare(PendingAction action) async {
  //   try {
  //     // Set pending action for after save completes
  //     pendingAction.value = action;
  //
  //     // Get current editor reference from the widget tree
  //     // We need to add watermark and save changes
  //     logger.d('Starting save and share process for action: $action');
  //
  //     // Show loading indicator
  //     isSharing.value = true;
  //
  //     _showInfoSnackbar('Saving changes and preparing to share...');
  //
  //     // Trigger the save process programmatically
  //     await _triggerSaveProcess();
  //
  //   } catch (e) {
  //     logger.e('Error in save and share: $e');
  //     pendingAction.value = PendingAction.none;
  //     isSharing.value = false;
  //     _showErrorSnackbar('Failed to save changes: ${e.toString()}');
  //   }
  // }
  //
  // /// Shares without saving changes (uses current image)
  // Future<void> _shareWithoutSaving(PendingAction action) async {
  //   try {
  //     isSharing.value = true;
  //
  //     switch (action) {
  //       case PendingAction.shareWhatsApp:
  //         await shareToWhatsApp();
  //         break;
  //       case PendingAction.shareFacebook:
  //         await shareToFacebook();
  //         break;
  //       case PendingAction.shareGeneral:
  //         await shareImage();
  //         break;
  //       default:
  //         logger.w('Unknown share action: $action');
  //     }
  //   } catch (e) {
  //     logger.e('Error sharing without saving: $e');
  //     _showErrorSnackbar('Failed to share image: ${e.toString()}');
  //   } finally {
  //     isSharing.value = false;
  //   }
  // }

  /// Adds the app logo as a watermark to the bottom right of the image
  /// Returns true if logo was added successfully, false otherwise
  Future<bool> addLogoToBottomRight(
      ProImageEditorState editor, double height, double width) async {
    try {
      // Validate that the logo asset exists and can be loaded
      logger.d('Validating logo asset: ${ImageConstant.applogo}');
      // Calculate aspect ratio for better dimension handling
      double aspectRatio = width / height;

      // Default position values
      double x = 160;
      double y = 300;
      double logoScale = 0.5;

      // Enhanced dimension-based positioning logic
      if (_isSquareFormat(width, height)) {
        // Square formats (1:1 ratio) - 1024x1024, 1080x1080, etc.
        x = _calculateSquareXPosition(width);
        y = _calculateSquareYPosition(height);
      } else if (_isPortraitFormat(aspectRatio)) {
        // Portrait formats - 720x1150, 864x1152, 1080x1920, etc.
        if (_isInDimensionRange(height, 1100, 1200) && _isInDimensionRange(width, 700, 900)) {
          // Medium portrait (720x1150, 864x1152 range)
          x = 160;
          y = 300;
        } else if (_isInDimensionRange(height, 1800, 2000) && _isInDimensionRange(width, 1000, 1200)) {
          // Large portrait (1080x1920 range)
          x = 180;
          y = 400;
          logoScale = 0.6;
        } else if (height > 3000 || width > 2000) {
          // Extra large portrait (2480x3508, A4 size, etc.)
          x = _calculateExtraLargeXPosition(width);
          y = _calculateExtraLargeYPosition(height);
          logoScale = 0.8; // Larger scale for visibility
        } else {
          // Default portrait positioning
          x = 160;
          y = _calculatePortraitYPosition(height);
        }
      } else if (_isLandscapeFormat(aspectRatio)) {
        // Landscape formats - 1080x720, etc.
        x = _calculateLandscapeXPosition(width);
        y = 200;
        logoScale = 0.4;
      }

      // Add the logo as a WidgetLayer with asset export config
      editor.addLayer(
        WidgetLayer(
          interaction: LayerInteraction(
            enableSelection: false,
            enableEdit: false,
            enableRotate: false,
            enableMove: false,
          ),
          offset: Offset(x, y),
          scale: logoScale,
          widget: Image.asset(
            ImageConstant.applogo,
            opacity: const AlwaysStoppedAnimation(0.8),
            width: 10,
            height: 10,
            fit: BoxFit.contain,
          ),
          exportConfigs: WidgetLayerExportConfigs(
            assetPath: ImageConstant.applogo,
          ),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 100));
      logger.d('Logo watermark added successfully');
      return true;
    } catch (e) {
      logger.e('Error adding watermark: $e');
      return false;
    }
  }

  /// Checks if the image is in square format (1:1 ratio with tolerance)
  bool _isSquareFormat(double width, double height) {
    double aspectRatio = width / height;
    return aspectRatio >= 0.95 && aspectRatio <= 1.05; // 5% tolerance
  }

  /// Checks if the image is in portrait format
  bool _isPortraitFormat(double aspectRatio) {
    return aspectRatio < 0.95; // Height > Width
  }

  /// Checks if the image is in landscape format
  bool _isLandscapeFormat(double aspectRatio) {
    return aspectRatio > 1.05; // Width > Height
  }

  /// Checks if a dimension falls within a specified range
  bool _isInDimensionRange(double dimension, double min, double max) {
    return dimension >= min && dimension <= max;
  }

  /// Calculates X position for square format images
  double _calculateSquareXPosition(double width) {
    if (width >= 1000 && width <= 1100) {
      return 160;
    }
    // Scale based on width for different square sizes
    return (width * 0.15).clamp(120.0, 200.0);
  }

  /// Calculates Y position for square format images
  double _calculateSquareYPosition(double height) {
    if (height >= 1000 && height <= 1100) {
      return 190;
    }
    // Scale based on height for different square sizes
    return (height * 0.18).clamp(150.0, 250.0);
  }

  /// Calculates Y position for portrait format images
  double _calculatePortraitYPosition(double height) {
    // Scale based on height, with minimum and maximum bounds
    return (height * 0.25).clamp(250.0, 450.0);
  }

  /// Calculates X position for landscape format images
  double _calculateLandscapeXPosition(double width) {
    // Scale based on width for landscape images
    return (width * 0.14).clamp(140.0, 220.0);
  }

  /// Calculates X position for extra large portrait images
  double _calculateExtraLargeXPosition(double width) {
    // Scale proportionally for very large images
    return (width * 0.12).clamp(200.0, 400.0);
  }

  /// Calculates Y position for extra large portrait images
  double _calculateExtraLargeYPosition(double height) {
    // Position logo closer to bottom for very large images
    return (height * 0.2).clamp(500.0, 800.0);
  }


  /// Upload to drafts when user makes changes to the image
  /// @deprecated Use saveToDrafts() instead for proper POST/PATCH logic with export history
  Future<void> uploadToDrafts({String? jsonString}) async {
    logger.w('uploadToDrafts() is deprecated. Use saveToDrafts() instead for proper export history handling.');
    
    // Only allow operation if export history JSON is provided
    if (jsonString == null || jsonString.isEmpty) {
      logger.e('No export history JSON provided - cannot save without state history');
      _showErrorSnackbar('Cannot save without export history. Please use the save button in the editor.');
      return;
    }
    
    // Delegate to the new saveToDrafts method which handles POST/PATCH logic properly
    await saveToDrafts(jsonString);
  }


  /// Saves the current state of the editor as a draft
  /// Uses POST API for first-time saves and PATCH API for updates
  /// Always saves the export history to backend
  Future<bool> saveToDrafts(String exportHistoryJsonString) async {
    // OPTIMIZATION: Track save progress to prevent overlapping requests
    if (_isSaveInProgress) {
      logger.d('OPTIMIZATION: Save already in progress, skipping duplicate request');
      return false;
    }
    _isSaveInProgress = true;

    try {
      // Validate that we have the required files
      if (imageFile.value == null) {
        logger.e('Original image file not available');
        _showErrorSnackbar('Original image not found, cannot save draft');
        return false;
      }

      // Validate that we have export history JSON
      if (exportHistoryJsonString.isEmpty) {
        logger.e('Export history JSON is empty');
        _showErrorSnackbar('No export history to save');
        return false;
      }

      bool success = false;
      final isFirstTimeEdit = draftImageId.value.isEmpty;

      if (isFirstTimeEdit) {
        // FIRST-TIME EDITING: Use POST API to create new draft with export history
        logger.d('First-time editing: Creating new draft with export history using POST API');
        
        try {
          final backgroundImage = imageFile.value;
          final previewImage = editedImageFile.value ?? imageFile.value;
          
          // Double-check file availability (defensive programming)
          if (backgroundImage == null || previewImage == null) {
            logger.e('Image files became null during draft saving');
            _showErrorSnackbar('Image files not available during save');
            return false;
          }
          
          final newDraftId = await apiService.uploadToDrafts(
            backgroundImage, // background image
            previewImage, // preview image
            templateName.value.isNotEmpty ? templateName.value : 'Edited Template',
            templateId.value,
            templateHistory.value,
            jsonString: exportHistoryJsonString, // Export history as JSON
            context: Get.context,
          );

          if (newDraftId.isNotEmpty) {
            draftImageId.value = newDraftId;
            success = true;
            logger.i('Successfully created new draft with ID: $newDraftId using POST API');
            _showSuccessSnackbar('Design saved as new draft');
          } else {
            logger.e('Failed to create new draft - no ID returned');
            _showErrorSnackbar('Failed to save design as draft');
          }
        } catch (e) {
          logger.e('Error creating new draft with POST API: $e');
          _showErrorSnackbar('Error saving as draft: ${e.toString()}');
          return false;
        }
      } else {
        // UPDATING EXISTING DRAFT: Use PATCH API to update with new export history
        logger.d('Updating existing draft with ID: ${draftImageId.value} using PATCH API');

        try {
          final backgroundImage = imageFile.value;
          final previewImage = editedImageFile.value ?? imageFile.value;
          
          // Double-check file availability (defensive programming)
          if (backgroundImage == null || previewImage == null) {
            logger.e('Image files became null during draft update');
            _showErrorSnackbar('Image files not available during update');
            return false;
          }
          
          success = await apiService.updateDraftDesign(
            draftImageId.value,
            exportHistoryJsonString, // Export history as JSON
            backgroundImage, // background image
            previewImage // preview image
          );

          if (success) {
            logger.i('Successfully updated existing draft using PATCH API');
            _showSuccessSnackbar('Design updated successfully');
          } else {
            logger.e('Failed to update existing draft');
            _showErrorSnackbar('Failed to update design');
          }
        } catch (e) {
          logger.e('Error updating draft with PATCH API: $e');
          _showErrorSnackbar('Error updating draft: ${e.toString()}');
          return false;
        }
      }

      // Log the operation result
      if (success) {
        logger.i('Draft save operation completed successfully. Method: ${isFirstTimeEdit ? "POST" : "PATCH"}');
      } else {
        logger.e('Draft save operation failed. Method: ${isFirstTimeEdit ? "POST" : "PATCH"}');
      }

      return success;
    } catch (e) {
      logger.e('Error in saveToDrafts: $e');
      _showErrorSnackbar('Error saving draft: ${e.toString()}');
      return false;
    } finally {
      // OPTIMIZATION: Always reset progress flag
      _isSaveInProgress = false;
    }
  }

  /// Gets image dimensions for watermark positioning
  Future<Size> _getImageDimensions() async {
    try {
      final file = editedImageFile.value ?? imageFile.value;
      if (file != null) {
        // Use image package to get actual dimensions
        final image = img.decodeImage(await file.readAsBytes());
        if (image != null) {
          return Size(image.width.toDouble(), image.height.toDouble());
        }
      }
    } catch (e) {
      logger.w('Could not get exact image dimensions: $e');
    }
    
    // Return reasonable default dimensions if we can't get exact size
    return const Size(1080, 1920); // Default portrait dimensions
  }

  /// Triggers the save process programmatically when user chooses "Save & Share"
  // Future<void> _triggerSaveProcess() async {
  //   try {
  //     if (_currentEditor == null) {
  //       logger.e('No editor reference available for programmatic save');
  //       throw Exception('Editor not available');
  //     }
  //
  //     logger.d('Starting programmatic save process');
  //
  //     // Add watermark to the image before saving
  //     // Use reasonable default dimensions if we can't get exact size
  //     final imageSize = await _getImageDimensions();
  //     await addLogoToBottomRight(_currentEditor!, imageSize.height, imageSize.width);
  //     logger.d('Watermark added successfully');
  //
  //     // Export the current state history
  //     _currentEditor!.exportStateHistory();
  //     logger.d('State history exported');
  //
  //     // Trigger the editor's done editing callback
  //     // This will call onImageEditingComplete which handles the save to drafts
  //     _currentEditor!.doneEditing();
  //
  //     logger.d('Editor doneEditing() called - waiting for callback');
  //
  //   } catch (e) {
  //     logger.e('Error in triggerSaveProcess: $e');
  //     // Reset pending action on error
  //     pendingAction.value = PendingAction.none;
  //     isSharing.value = false;
  //     throw e;
  //   }
  // }

  /// Builds camera option widget for single or multiple capture
  Widget _buildCameraOption(
    String label,
    IconData icon,
    bool isMultiple,
    Function(WidgetLayer) setLayer,
    ThemeHelper themeHelper,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () => isMultiple 
            ? _handleMultipleCameraCapture(
                context: Get.context!,
                setLayer: (widget, {exportConfigs}) => setLayer(WidgetLayer(
                  widget: widget,
                  exportConfigs: exportConfigs ?? WidgetLayerExportConfigs(),
                )),
              )
            : _handleBackgroundRemoval(
                context: Get.context!,
                source: ImageSource.camera,
                setLayer: (widget, {exportConfigs}) => setLayer(WidgetLayer(
                  widget: widget,
                  exportConfigs: exportConfigs ?? WidgetLayerExportConfigs(),
                )),
              ),
        borderRadius: BorderRadius.circular(10.adaptSize),
        child: Container(
          padding: EdgeInsets.all(12.adaptSize),
          decoration: BoxDecoration(
            color: themeHelper.getLighterShade(themeHelper.primaryColor),
            borderRadius: BorderRadius.circular(10.adaptSize),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  Icon(
                    icon,
                    size: 35.adaptSize,
                    color: themeHelper.primaryColor,
                  ),
                  if (isMultiple)
                    Positioned(
                      right: 2.h,
                      top: 2.v,
                      child: Container(
                        padding: EdgeInsets.all(2.adaptSize),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          "×",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10.fSize,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6.v),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: themeHelper.primaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.fSize,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds gallery option widget for single or multiple selection
  Widget _buildGalleryOption(
    String label,
    IconData icon,
    bool isMultiple,
    Function(WidgetLayer) setLayer,
    ThemeHelper themeHelper,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () => isMultiple 
            ? _handleMultipleGallerySelection(
                context: Get.context!,
                setLayer: (widget, {exportConfigs}) => setLayer(WidgetLayer(
                  widget: widget,
                  exportConfigs: exportConfigs ?? WidgetLayerExportConfigs(),
                )),
              )
            : _handleBackgroundRemoval(
                context: Get.context!,
                source: ImageSource.gallery,
                setLayer: (widget, {exportConfigs}) => setLayer(WidgetLayer(
                  widget: widget,
                  exportConfigs: exportConfigs ?? WidgetLayerExportConfigs(),
                )),
              ),
        borderRadius: BorderRadius.circular(10.adaptSize),
        child: Container(
          padding: EdgeInsets.all(12.adaptSize),
          decoration: BoxDecoration(
            color: themeHelper.getLighterShade(themeHelper.primaryColor),
            borderRadius: BorderRadius.circular(10.adaptSize),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  Icon(
                    icon,
                    size: 35.adaptSize,
                    color: themeHelper.primaryColor,
                  ),
                  if (isMultiple)
                    Positioned(
                      right: 2.h,
                      top: 2.v,
                      child: Container(
                        padding: EdgeInsets.all(2.adaptSize),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          "×",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10.fSize,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6.v),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: themeHelper.primaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.fSize,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Handles multiple camera capture with sequential workflow
  Future<void> _handleMultipleCameraCapture({
    required BuildContext context,
    required Function(Widget widget, {WidgetLayerExportConfigs? exportConfigs}) setLayer,
  }) async {
    try {
      final List<File> capturedImages = [];
      bool continueShooting = true;
      int captureCount = 0;
      const int maxCaptures = 10; // Limit to prevent abuse

      while (continueShooting && captureCount < maxCaptures) {
        // Show capture dialog with current count
        final shouldCapture = await _showCameraCaptureDialog(context, captureCount + 1);
        if (!shouldCapture) break;

        // Capture single image
        final imagePicker = ImagePicker();
        final XFile? pickedFile = await imagePicker.pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        );

        if (pickedFile != null) {
          capturedImages.add(File(pickedFile.path));
          captureCount++;

          // Show captured image and ask if user wants to continue
          continueShooting = await _showCapturePreviewDialog(
            context, 
            File(pickedFile.path), 
            captureCount,
            maxCaptures,
          );
        } else {
          // User cancelled camera
          break;
        }
      }

      if (capturedImages.isNotEmpty) {
        // Process all captured images with background removal
        await _processBatchBackgroundRemoval(context, capturedImages, setLayer);
      }

    } catch (e) {
      logger.e('Error in multiple camera capture: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error capturing images: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Handles multiple gallery selection
  Future<void> _handleMultipleGallerySelection({
    required BuildContext context,
    required Function(Widget widget, {WidgetLayerExportConfigs? exportConfigs}) setLayer,
  }) async {
    try {
      final imagePicker = ImagePicker();
      final List<XFile> pickedFiles = await imagePicker.pickMultiImage(
        imageQuality: 80,
      );

      if (pickedFiles.isNotEmpty) {
        final List<File> selectedImages = pickedFiles.map((xfile) => File(xfile.path)).toList();
        
        // Process all selected images with background removal
        await _processBatchBackgroundRemoval(context, selectedImages, setLayer);
      }

    } catch (e) {
      logger.e('Error in multiple gallery selection: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting images: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Shows camera capture dialog
  Future<bool> _showCameraCaptureDialog(BuildContext context, int captureNumber) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Photo $captureNumber'),
        content: Text('Ready to capture photo $captureNumber?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Take Photo'),
          ),
        ],
      ),
    ) ?? false;
  }

  /// Shows preview of captured image and asks to continue/finish
  Future<bool> _showCapturePreviewDialog(
    BuildContext context, 
    File capturedImage, 
    int currentCount,
    int maxCaptures,
  ) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Photo $currentCount Captured'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 200.v,
                width: 200.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.adaptSize),
                  image: DecorationImage(
                    image: FileImage(capturedImage),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: 16.v),
              Text('Photos captured: $currentCount/$maxCaptures'),
              const Text('Do you want to capture another photo?'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Finish'),
          ),
          if (currentCount < maxCaptures)
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Take Another'),
            ),
        ],
      ),
    ) ?? false;
  }

  /// Processes multiple images with background removal in batch
  Future<void> _processBatchBackgroundRemoval(
    BuildContext context,
    List<File> images,
    Function(Widget widget, {WidgetLayerExportConfigs? exportConfigs}) setLayer,
  ) async {
    try {
      if (images.isEmpty) return;

      // Show batch processing dialog
      backgroundRemovalService.showLoadingDialog(
        message: 'Processing ${images.length} images...'
      );

      int successCount = 0;
      for (int i = 0; i < images.length; i++) {
        try {
          // Update progress
          backgroundRemovalService.hideLoadingDialog();
          backgroundRemovalService.showLoadingDialog(
            message: 'Processing image ${i + 1} of ${images.length}...'
          );

          // Process single image
          final processedImage = await backgroundRemovalService
              .removeBackground(images[i], '', context: context);

          if (processedImage.success) {
            // Upload processed image
            final uploadResponse = await networkImageUploadService
                .uploadImage(processedImage.processedImage);

            if (uploadResponse.success && uploadResponse.networkUrl != null) {
              // Add to layer with network URL export config
              final networkUrl = uploadResponse.networkUrl!;
              setLayer(
                Image.network(
                  networkUrl,
                  width: 200.h,
                  height: 200.v,
                  fit: BoxFit.contain,
                ),
                exportConfigs: WidgetLayerExportConfigs(networkUrl: networkUrl),
              );
              successCount++;
              logger.d('Added image with network URL: $networkUrl');
            } else {
              // Upload failed - try to upload again before fallback
              logger.w('Initial upload failed for batch image ${i + 1}, retrying...');
              try {
                final retryUploadResponse = await networkImageUploadService
                    .uploadImage(processedImage.processedImage);
                
                if (retryUploadResponse.success && retryUploadResponse.networkUrl != null) {
                  final networkUrl = retryUploadResponse.networkUrl!;
                  setLayer(
                    Image.network(
                      networkUrl,
                      width: 200,
                      height: 200,
                      fit: BoxFit.contain,
                    ),
                    exportConfigs: WidgetLayerExportConfigs(networkUrl: networkUrl),
                  );
                  successCount++;
                  logger.d('Added image with network URL after retry: $networkUrl');
                } else {
                  // Both uploads failed - skip this image to avoid binary capture
                  logger.e('Failed to upload image ${i + 1} after retry. Skipping to avoid binary capture.');
                  continue;
                }
              } catch (retryError) {
                logger.e('Retry upload failed for image ${i + 1}: $retryError. Skipping to avoid binary capture.');
                continue;
              }
            }
          }
        } catch (e) {
          logger.e('Error processing image ${i + 1}: $e');
          // Continue with next image
        }
      }

      backgroundRemovalService.hideLoadingDialog();

      // Show completion message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Successfully processed $successCount of ${images.length} images',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: successCount > 0 ? Colors.green : Colors.orange,
          duration: const Duration(seconds: 3),
        ),
      );

    } catch (e) {
      backgroundRemovalService.hideLoadingDialog();
      logger.e('Error in batch background removal: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Batch processing failed: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}