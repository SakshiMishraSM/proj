import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../app_constant.dart';
import '../utils/pref_utils.dart';

/// Centralized Analytics Service for Firebase Analytics
/// Provides methods for tracking user interactions, events, and user properties
class AnalyticsService extends GetxService {
  static AnalyticsService get to => Get.find();
  
  late FirebaseAnalytics _analytics;
  late FirebaseAnalyticsObserver _observer;
  final Logger _logger = Logger();
  
  // Singleton pattern for easy access
  static AnalyticsService? _instance;
  static AnalyticsService get instance {
    _instance ??= AnalyticsService();
    return _instance!;
  }
  
  /// Initialize Firebase Analytics
  Future<AnalyticsService> init() async {
    try {
      _analytics = FirebaseAnalytics.instance;
      _observer = FirebaseAnalyticsObserver(analytics: _analytics);
      
      // Set default user properties
      await _setDefaultUserProperties();
      
      _logger.i('AnalyticsService initialized successfully');
      return this;
    } catch (e) {
      _logger.e('Failed to initialize AnalyticsService: $e');
      rethrow;
    }
  }
  
  /// Get the analytics observer for navigation tracking
  FirebaseAnalyticsObserver get observer => _observer;
  
  /// Set default user properties when service initializes
  Future<void> _setDefaultUserProperties() async {
    try {
      final userId = PrefUtils.getString(AppConstants.id, '');
      final phone = PrefUtils.getString(AppConstants.phone, '');
      
      if (userId.isNotEmpty) {
        await _analytics.setUserId(id: userId);
      }
      
      // Set basic user properties (non-PII)
      await _analytics.setUserProperty(
        name: 'has_phone_auth',
        value: phone.isNotEmpty ? 'true' : 'false',
      );
      
      await _analytics.setUserProperty(
        name: 'app_version',
        value: '1.0.1', // You can get this from package_info_plus
      );
      
    } catch (e) {
      _logger.e('Error setting default user properties: $e');
    }
  }
  
  // ═══════════════════════════════════════════════════════════════
  // AUTHENTICATION EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// Track sign up attempt
  Future<void> trackSignUpAttempt(String method) async {
    try {
      await _analytics.logEvent(
        name: 'sign_up_attempt',
        parameters: {
          'method': method, // 'phone', 'google', 'facebook', 'linkedin', 'apple'
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked sign_up_attempt with method: $method');
    } catch (e) {
      _logger.e('Error tracking sign_up_attempt: $e');
    }
  }
  
  /// Track OTP request
  Future<void> trackOtpRequested(String phoneNumber) async {
    try {
      await _analytics.logEvent(
        name: 'otp_requested',
        parameters: {
          'phone_length': phoneNumber.length,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked otp_requested');
    } catch (e) {
      _logger.e('Error tracking otp_requested: $e');
    }
  }
  
  /// Track OTP verification result
  Future<void> trackOtpVerification(bool success, {String? errorReason}) async {
    try {
      await _analytics.logEvent(
        name: 'otp_verification',
        parameters: {
          'success': success.toString(),
          'error_reason': errorReason ?? 'none',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked otp_verification: $success');
    } catch (e) {
      _logger.e('Error tracking otp_verification: $e');
    }
  }
  
  /// Track successful login
  Future<void> trackLogin(String method, bool isNewUser) async {
    try {
      await _analytics.logLogin(loginMethod: method);
      
      // Additional custom event for more details
      await _analytics.logEvent(
        name: 'user_login_success',
        parameters: {
          'method': method,
          'is_new_user': isNewUser.toString(),
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked login with method: $method, new_user: $isNewUser');
    } catch (e) {
      _logger.e('Error tracking login: $e');
    }
  }
  
  // ═══════════════════════════════════════════════════════════════
  // NAVIGATION & SCREEN TRACKING
  // ═══════════════════════════════════════════════════════════════
  
  /// Track screen view manually (for screens not caught by observer)
  Future<void> trackScreenView(String screenName, {Map<String, dynamic>? parameters}) async {
    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenName,
      );
      
      if (parameters != null) {
        await _analytics.logEvent(
          name: 'screen_view_detailed',
          parameters: {
            'screen_name': screenName,
            'timestamp': DateTime.now().millisecondsSinceEpoch,
            ...parameters,
          },
        );
      }
      
      _logger.d('Tracked screen view: $screenName');
    } catch (e) {
      _logger.e('Error tracking screen view: $e');
    }
  }
  
  // ═══════════════════════════════════════════════════════════════
  // HOME SCREEN EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// Track category selection
  Future<void> trackCategoryTap(int categoryId, String categoryName) async {
    try {
      await _analytics.logEvent(
        name: 'category_selected',
        parameters: {
          'category_id': categoryId,
          'category_name': categoryName,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked category tap: $categoryName');
    } catch (e) {
      _logger.e('Error tracking category tap: $e');
    }
  }
  
  /// Track service selection
  Future<void> trackServiceTap(String serviceName, String serviceDescription) async {
    try {
      await _analytics.logEvent(
        name: 'service_selected',
        parameters: {
          'service_name': serviceName,
          'service_description': serviceDescription,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked service tap: $serviceName');
    } catch (e) {
      _logger.e('Error tracking service tap: $e');
    }
  }
  
  /// Track template interaction
  Future<void> trackTemplateInteraction(
    String action, // 'view', 'like', 'unlike', 'edit'
    int templateId,
    String templateName, {
    String? sectionName,
    String? categoryName,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'template_interaction',
        parameters: {
          'action': action,
          'template_id': templateId,
          'template_name': templateName,
          'section_name': sectionName ?? 'unknown',
          'category_name': categoryName ?? 'unknown',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked template $action: $templateName');
    } catch (e) {
      _logger.e('Error tracking template interaction: $e');
    }
  }
  
  /// Track "View All" actions
  Future<void> trackViewAllTap(String sectionType, String sectionName) async {
    try {
      await _analytics.logEvent(
        name: 'view_all_tapped',
        parameters: {
          'section_type': sectionType, // 'category', 'service', 'home_section'
          'section_name': sectionName,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked view all tap: $sectionName');
    } catch (e) {
      _logger.e('Error tracking view all tap: $e');
    }
  }

  /// Track subcategory selection
  Future<void> trackSubcategoryTap(
    int subcategoryId, 
    String subcategoryName, 
    String categoryName,
    {int? categoryId}
  ) async {
    try {
      await _analytics.logEvent(
        name: 'subcategory_selected',
        parameters: {
          'subcategory_id': subcategoryId,
          'subcategory_name': subcategoryName,
          'category_name': categoryName,
          'category_id': categoryId ?? 0,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked subcategory tap: $subcategoryName in $categoryName');
    } catch (e) {
      _logger.e('Error tracking subcategory tap: $e');
    }
  }

  /// Track template view (when user views/opens a template)
  Future<void> trackTemplateView(
    int templateId,
    String templateName, {
    String? categoryName,
    String? subcategoryName,
    String? source, // 'home', 'category', 'subcategory', 'search', 'favorites'
    int? categoryId,
    int? subcategoryId,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'template_viewed',
        parameters: {
          'template_id': templateId,
          'template_name': templateName,
          'category_name': categoryName ?? 'unknown',
          'subcategory_name': subcategoryName ?? 'unknown',
          'category_id': categoryId ?? 0,
          'subcategory_id': subcategoryId ?? 0,
          'source': source ?? 'unknown',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked template view: $templateName from $source');
    } catch (e) {
      _logger.e('Error tracking template view: $e');
    }
  }

  /// Track template download
  Future<void> trackTemplateDownload(
    int templateId,
    String templateName, {
    String? categoryName,
    String? subcategoryName,
    int? categoryId,
    int? subcategoryId,
    String? downloadFormat, // 'png', 'jpg', etc.
  }) async {
    try {
      await _analytics.logEvent(
        name: 'template_downloaded',
        parameters: {
          'template_id': templateId,
          'template_name': templateName,
          'category_name': categoryName ?? 'unknown',
          'subcategory_name': subcategoryName ?? 'unknown',
          'category_id': categoryId ?? 0,
          'subcategory_id': subcategoryId ?? 0,
          'download_format': downloadFormat ?? 'unknown',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked template download: $templateName');
    } catch (e) {
      _logger.e('Error tracking template download: $e');
    }
  }

  /// Track template share
  Future<void> trackTemplateShare(
    int templateId,
    String templateName, {
    String? categoryName,
    String? subcategoryName,
    int? categoryId,
    int? subcategoryId,
    String? platform, // 'whatsapp', 'facebook', 'instagram', 'general'
  }) async {
    try {
      await _analytics.logEvent(
        name: 'template_shared',
        parameters: {
          'template_id': templateId,
          'template_name': templateName,
          'category_name': categoryName ?? 'unknown',
          'subcategory_name': subcategoryName ?? 'unknown',
          'category_id': categoryId ?? 0,
          'subcategory_id': subcategoryId ?? 0,
          'share_platform': platform ?? 'general',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked template share: $templateName to $platform');
    } catch (e) {
      _logger.e('Error tracking template share: $e');
    }
  }

  /// Track template edit session duration
  Future<void> trackTemplateEditDuration(
    int templateId,
    String templateName, {
    String? categoryName,
    String? subcategoryName,
    int? categoryId,
    int? subcategoryId,
    required int durationSeconds,
    bool? completed, // whether the edit was completed or abandoned
  }) async {
    try {
      await _analytics.logEvent(
        name: 'template_edit_duration',
        parameters: {
          'template_id': templateId,
          'template_name': templateName,
          'category_name': categoryName ?? 'unknown',
          'subcategory_name': subcategoryName ?? 'unknown',
          'category_id': categoryId ?? 0,
          'subcategory_id': subcategoryId ?? 0,
          'duration_seconds': durationSeconds,
          'session_completed': (completed ?? true).toString(),
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked template edit duration: $templateName - ${durationSeconds}s');
    } catch (e) {
      _logger.e('Error tracking template edit duration: $e');
    }
  }

  /// Track template edit start
  Future<void> trackTemplateEditStart(
    int templateId,
    String templateName, {
    String? categoryName,
    String? subcategoryName,
    int? categoryId,
    int? subcategoryId,
    String? source, // 'home', 'category', 'subcategory', 'search', 'favorites', 'draft'
  }) async {
    try {
      await _analytics.logEvent(
        name: 'template_edit_started',
        parameters: {
          'template_id': templateId,
          'template_name': templateName,
          'category_name': categoryName ?? 'unknown',
          'subcategory_name': subcategoryName ?? 'unknown',
          'category_id': categoryId ?? 0,
          'subcategory_id': subcategoryId ?? 0,
          'source': source ?? 'unknown',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked template edit start: $templateName from $source');
    } catch (e) {
      _logger.e('Error tracking template edit start: $e');
    }
  }
  
  // ═══════════════════════════════════════════════════════════════
  // SEARCH & DISCOVERY EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// Track search query (anonymized)
  Future<void> trackSearch(String query, int resultCount) async {
    try {
      await _analytics.logSearch(
        searchTerm: query.length > 20 ? '${query.substring(0, 20)}...' : query,
      );
      
      await _analytics.logEvent(
        name: 'search_performed',
        parameters: {
          'query_length': query.length,
          'result_count': resultCount,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked search with $resultCount results');
    } catch (e) {
      _logger.e('Error tracking search: $e');
    }
  }
  
  // ═══════════════════════════════════════════════════════════════
  // CONTENT INTERACTION EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// Track draft actions
  Future<void> trackDraftAction(String action, {int? draftId}) async {
    try {
      await _analytics.logEvent(
        name: 'draft_action',
        parameters: {
          'action': action, // 'save', 'resume', 'delete'
          'draft_id': draftId ?? 0,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked draft action: $action');
    } catch (e) {
      _logger.e('Error tracking draft action: $e');
    }
  }
  
  /// Track favorite actions
  Future<void> trackFavoriteAction(String action, int templateId) async {
    try {
      await _analytics.logEvent(
        name: 'favorite_action',
        parameters: {
          'action': action, // 'add', 'remove'
          'template_id': templateId,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked favorite action: $action for template $templateId');
    } catch (e) {
      _logger.e('Error tracking favorite action: $e');
    }
  }
  
  // ═══════════════════════════════════════════════════════════════
  // QR CODE EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// Track QR code generation
  Future<void> trackQrCodeGeneration(String qrType, {Map<String, dynamic>? properties}) async {
    try {
      await _analytics.logEvent(
        name: 'qr_code_generated',
        parameters: {
          'qr_type': qrType,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          ...?properties,
        },
      );
      _logger.d('Tracked QR code generation: $qrType');
    } catch (e) {
      _logger.e('Error tracking QR code generation: $e');
    }
  }
  
  /// Track QR code action
  Future<void> trackQrCodeAction(String action, String qrType) async {
    try {
      await _analytics.logEvent(
        name: 'qr_code_action',
        parameters: {
          'action': action, // 'share', 'save', 'display'
          'qr_type': qrType,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked QR code action: $action');
    } catch (e) {
      _logger.e('Error tracking QR code action: $e');
    }
  }
  
  // ═══════════════════════════════════════════════════════════════
  // APP LIFECYCLE EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// Track app session start
  Future<void> trackAppStart() async {
    try {
      await _analytics.logAppOpen();
      await _analytics.logEvent(
        name: 'app_session_start',
        parameters: {
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked app start');
    } catch (e) {
      _logger.e('Error tracking app start: $e');
    }
  }
  
  /// Track app going to background
  Future<void> trackAppBackground() async {
    try {
      await _analytics.logEvent(
        name: 'app_background',
        parameters: {
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked app background');
    } catch (e) {
      _logger.e('Error tracking app background: $e');
    }
  }
  
  /// Track app coming to foreground
  Future<void> trackAppForeground() async {
    try {
      await _analytics.logEvent(
        name: 'app_foreground',
        parameters: {
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked app foreground');
    } catch (e) {
      _logger.e('Error tracking app foreground: $e');
    }
  }
  
  // ═══════════════════════════════════════════════════════════════
  // USER PROPERTIES & SEGMENTATION
  // ═══════════════════════════════════════════════════════════════
  
  /// Set user property
  Future<void> setUserProperty(String name, String value) async {
    try {
      await _analytics.setUserProperty(name: name, value: value);
      _logger.d('Set user property: $name = $value');
    } catch (e) {
      _logger.e('Error setting user property: $e');
    }
  }
  
  /// Track user engagement level
  Future<void> trackUserEngagement(String level) async {
    try {
      await setUserProperty('engagement_level', level);
      await _analytics.logEvent(
        name: 'user_engagement_updated',
        parameters: {
          'engagement_level': level,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked user engagement: $level');
    } catch (e) {
      _logger.e('Error tracking user engagement: $e');
    }
  }
  
  // ═══════════════════════════════════════════════════════════════
  // ERROR & PERFORMANCE TRACKING
  // ═══════════════════════════════════════════════════════════════
  
  /// Track custom error (non-crash)
  Future<void> trackError(String errorType, String errorMessage, {String? context}) async {
    try {
      await _analytics.logEvent(
        name: 'custom_error',
        parameters: {
          'error_type': errorType,
          'error_message': errorMessage.length > 100 
              ? '${errorMessage.substring(0, 100)}...' 
              : errorMessage,
          'context': context ?? 'unknown',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked custom error: $errorType');
    } catch (e) {
      _logger.e('Error tracking custom error: $e');
    }
  }
  
  /// Track performance timing
  Future<void> trackTiming(String name, int milliseconds, {String? category}) async {
    try {
      await _analytics.logEvent(
        name: 'custom_timing',
        parameters: {
          'timing_name': name,
          'timing_category': category ?? 'general',
          'timing_value': milliseconds,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked timing: $name = ${milliseconds}ms');
    } catch (e) {
      _logger.e('Error tracking timing: $e');
    }
  }
  
  /// Track shared image events
  Future<void> trackSharedImageOpened(String source) async {
    try {
      await _analytics.logEvent(
        name: 'shared_image_opened',
        parameters: {
          'source': source,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      _logger.d('Tracked shared_image_opened with source: $source');
    } catch (e) {
      _logger.e('Error tracking shared image opened: $e');
    }
  }
}