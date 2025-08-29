import 'dart:async';
import 'dart:io';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import '../../routes/app_routes.dart';

/// Service to handle shared images from external sources (gallery, camera, etc.)
/// Integrates with the app's navigation and image editing workflow
class SharedImageService extends GetxService {
  static SharedImageService get to => Get.find();
  
  final Logger _logger = Logger();
  StreamSubscription? _intentDataStreamSubscription;
  
  // Singleton pattern for easy access
  static SharedImageService? _instance;
  static SharedImageService get instance {
    _instance ??= SharedImageService();
    return _instance!;
  }
  
  /// Initialize the shared image service
  Future<SharedImageService> init() async {
    try {
      await _initializeIntentListeners();
      _logger.i('SharedImageService initialized successfully');
      return this;
    } catch (e) {
      _logger.e('Failed to initialize SharedImageService: $e');
      rethrow;
    }
  }
  
  /// Initialize intent listeners for shared images
  Future<void> _initializeIntentListeners() async {
    // Listen for media files shared while the app is closed (cold start)
    _handleInitialSharedMedia();
    
    // Listen for media files shared while the app is running (warm start)
    _intentDataStreamSubscription = ReceiveSharingIntent.instance.getMediaStream().listen(
      _handleSharedMedia,
      onError: (error) {
        _logger.e('Error in shared media stream: $error');
      },
    );
  }
  
  /// Handle shared media when app is opened from share intent (cold start)
  void _handleInitialSharedMedia() {
    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> sharedFiles) {
      if (sharedFiles.isNotEmpty) {
        _logger.i('Received initial shared media: ${sharedFiles.length} files');
        _processSharedImage(sharedFiles.first);
      }
    }).catchError((error) {
      _logger.e('Error getting initial shared media: $error');
    });
  }
  
  /// Handle shared media when app is already running (warm start)
  void _handleSharedMedia(List<SharedMediaFile> sharedFiles) {
    if (sharedFiles.isNotEmpty) {
      _logger.i('Received shared media: ${sharedFiles.length} files');
      _processSharedImage(sharedFiles.first);
    }
  }
  
  /// Process a single shared image and navigate to image editor
  void _processSharedImage(SharedMediaFile sharedFile) {
    try {
      // Validate that it's an image file
      if (!_isImageFile(sharedFile)) {
        _logger.w('Shared file is not an image: ${sharedFile.path}');
        _showErrorMessage('Only image files are supported');
        return;
      }
      
      // Validate that file exists
      final file = File(sharedFile.path);
      if (!file.existsSync()) {
        _logger.e('Shared image file does not exist: ${sharedFile.path}');
        _showErrorMessage('Image file not found');
        return;
      }
      
      _logger.i('Processing shared image: ${sharedFile.path}');
      
      // Navigate to image editor with the shared image
      _navigateToImageEditor(file);
      
    } catch (e) {
      _logger.e('Error processing shared image: $e');
      _showErrorMessage('Failed to open shared image');
    }
  }
  
  /// Check if the shared file is an image
  bool _isImageFile(SharedMediaFile sharedFile) {
    if (sharedFile.type != SharedMediaType.image) {
      return false;
    }
    
    final extension = sharedFile.path.toLowerCase().split('.').last;
    const supportedExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'heic', 'heif'];
    return supportedExtensions.contains(extension);
  }
  
  /// Navigate to image editor with the shared image
  void _navigateToImageEditor(File imageFile) {
    // Navigate to image editor with the shared image file as argument
    Get.toNamed(
      AppRoutes.imageEdit,
      arguments: {
        'imageFile': imageFile,
        'isSharedImage': true,
        'source': 'shared',
      },
    );
  }
  
  /// Show error message to user
  void _showErrorMessage(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Get.theme.colorScheme.onError,
      duration: const Duration(seconds: 3),
    );
  }
  
  /// Reset any pending shared intents (call this to clear shared data)
  void resetSharedIntent() {
    ReceiveSharingIntent.instance.reset();
  }
  
  @override
  void onClose() {
    _intentDataStreamSubscription?.cancel();
    super.onClose();
  }
}