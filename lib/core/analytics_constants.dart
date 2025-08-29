/// Constants for Firebase Analytics events and parameters
/// This class centralizes all analytics event names and parameter keys
/// to ensure consistency and prevent typos across the application
class AnalyticsConstants {
  // Private constructor to prevent instantiation
  AnalyticsConstants._();
  
  // ═══════════════════════════════════════════════════════════════
  // AUTHENTICATION EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// User attempts to sign up
  static const String signUpAttempt = 'sign_up_attempt';
  
  /// OTP requested for phone verification
  static const String otpRequested = 'otp_requested';
  
  /// OTP verification completed (success or failure)
  static const String otpVerification = 'otp_verification';
  
  /// User successfully logged in
  static const String userLoginSuccess = 'user_login_success';
  
  // ═══════════════════════════════════════════════════════════════
  // NAVIGATION & SCREEN EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// Detailed screen view with additional parameters
  static const String screenViewDetailed = 'screen_view_detailed';
  
  // ═══════════════════════════════════════════════════════════════
  // HOME SCREEN EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// User selects a category from home screen
  static const String categorySelected = 'category_selected';
  
  /// User selects a service from home screen
  static const String serviceSelected = 'service_selected';
  
  /// User interacts with a template (view, like, edit, etc.)
  static const String templateInteraction = 'template_interaction';
  
  /// User taps "View All" for any section
  static const String viewAllTapped = 'view_all_tapped';
  
  /// User continues editing from last edit section
  static const String lastEditContinued = 'last_edit_continued';

  /// User selects a subcategory
  static const String subcategorySelected = 'subcategory_selected';

  /// User views a template (opens/loads it)
  static const String templateViewed = 'template_viewed';

  /// User downloads a template
  static const String templateDownloaded = 'template_downloaded';

  /// User shares a template
  static const String templateShared = 'template_shared';

  /// Template edit session duration tracking
  static const String templateEditDuration = 'template_edit_duration';

  /// Template edit session started
  static const String templateEditStarted = 'template_edit_started';
  
  // ═══════════════════════════════════════════════════════════════
  // SEARCH & DISCOVERY EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// User performs a search
  static const String searchPerformed = 'search_performed';
  
  /// User taps on a search result
  static const String searchResultTapped = 'search_result_tapped';
  
  // ═══════════════════════════════════════════════════════════════
  // CONTENT INTERACTION EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// User performs action on a draft
  static const String draftAction = 'draft_action';
  
  /// User performs action on favorites
  static const String favoriteAction = 'favorite_action';
  
  /// User starts image editing session
  static const String imageEditStart = 'image_edit_start';
  
  /// User completes image editing session
  static const String imageEditComplete = 'image_edit_complete';
  
  /// User shares content
  static const String contentShared = 'content_shared';
  
  // ═══════════════════════════════════════════════════════════════
  // QR CODE EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// User generates a QR code
  static const String qrCodeGenerated = 'qr_code_generated';
  
  /// User performs action on QR code
  static const String qrCodeAction = 'qr_code_action';
  
  /// User views QR code history
  static const String qrCodeHistoryViewed = 'qr_code_history_viewed';
  
  // ═══════════════════════════════════════════════════════════════
  // PROFILE & SETTINGS EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// User updates profile information
  static const String profileUpdated = 'profile_updated';
  
  /// User changes password
  static const String passwordChanged = 'password_changed';
  
  /// User updates display settings
  static const String settingsUpdated = 'settings_updated';
  
  /// User views privacy policy or terms
  static const String legalDocumentViewed = 'legal_document_viewed';
  
  // ═══════════════════════════════════════════════════════════════
  // APP LIFECYCLE EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// App session starts
  static const String appSessionStart = 'app_session_start';
  
  /// App goes to background
  static const String appBackground = 'app_background';
  
  /// App comes to foreground
  static const String appForeground = 'app_foreground';
  
  /// App session ends
  static const String appSessionEnd = 'app_session_end';
  
  // ═══════════════════════════════════════════════════════════════
  // USER ENGAGEMENT EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// User engagement level updated
  static const String userEngagementUpdated = 'user_engagement_updated';
  
  /// User completes onboarding
  static const String onboardingCompleted = 'onboarding_completed';
  
  /// User refers another user
  static const String referralSent = 'referral_sent';
  
  // ═══════════════════════════════════════════════════════════════
  // ERROR & PERFORMANCE EVENTS
  // ═══════════════════════════════════════════════════════════════
  
  /// Custom error occurred (non-crash)
  static const String customError = 'custom_error';
  
  /// Custom timing measurement
  static const String customTiming = 'custom_timing';
  
  /// API call performance
  static const String apiPerformance = 'api_performance';
  
  // ═══════════════════════════════════════════════════════════════
  // PARAMETER KEYS
  // ═══════════════════════════════════════════════════════════════
  
  /// Authentication method parameter
  static const String paramMethod = 'method';
  
  /// Success/failure parameter
  static const String paramSuccess = 'success';
  
  /// Error reason parameter
  static const String paramErrorReason = 'error_reason';
  
  /// User ID parameter
  static const String paramUserId = 'user_id';
  
  /// Is new user parameter
  static const String paramIsNewUser = 'is_new_user';
  
  /// Screen name parameter
  static const String paramScreenName = 'screen_name';
  
  /// Category ID parameter
  static const String paramCategoryId = 'category_id';
  
  /// Category name parameter
  static const String paramCategoryName = 'category_name';
  
  /// Service name parameter
  static const String paramServiceName = 'service_name';
  
  /// Service description parameter
  static const String paramServiceDescription = 'service_description';
  
  /// Template ID parameter
  static const String paramTemplateId = 'template_id';
  
  /// Template name parameter
  static const String paramTemplateName = 'template_name';

  /// Subcategory ID parameter
  static const String paramSubcategoryId = 'subcategory_id';

  /// Subcategory name parameter
  static const String paramSubcategoryName = 'subcategory_name';

  /// Share platform parameter
  static const String paramSharePlatform = 'share_platform';

  /// Download format parameter
  static const String paramDownloadFormat = 'download_format';

  /// Duration in seconds parameter
  static const String paramDurationSeconds = 'duration_seconds';

  /// Session completed parameter
  static const String paramSessionCompleted = 'session_completed';

  /// Source parameter (where user came from)
  static const String paramSource = 'source';
  
  /// Section name parameter
  static const String paramSectionName = 'section_name';
  
  /// Section type parameter
  static const String paramSectionType = 'section_type';
  
  /// Action parameter (generic)
  static const String paramAction = 'action';
  
  /// Query length parameter
  static const String paramQueryLength = 'query_length';
  
  /// Result count parameter
  static const String paramResultCount = 'result_count';
  
  /// QR type parameter
  static const String paramQrType = 'qr_type';
  
  /// Draft ID parameter
  static const String paramDraftId = 'draft_id';
  
  /// Phone length parameter
  static const String paramPhoneLength = 'phone_length';
  
  /// Timestamp parameter
  static const String paramTimestamp = 'timestamp';
  
  /// Error type parameter
  static const String paramErrorType = 'error_type';
  
  /// Error message parameter
  static const String paramErrorMessage = 'error_message';
  
  /// Context parameter
  static const String paramContext = 'context';
  
  /// Timing name parameter
  static const String paramTimingName = 'timing_name';
  
  /// Timing category parameter
  static const String paramTimingCategory = 'timing_category';
  
  /// Timing value parameter
  static const String paramTimingValue = 'timing_value';
  
  /// Engagement level parameter
  static const String paramEngagementLevel = 'engagement_level';
  
  // ═══════════════════════════════════════════════════════════════
  // AUTHENTICATION METHOD VALUES
  // ═══════════════════════════════════════════════════════════════
  
  static const String methodPhone = 'phone';
  static const String methodGoogle = 'google';
  static const String methodFacebook = 'facebook';
  static const String methodLinkedin = 'linkedin';
  static const String methodApple = 'apple';
  
  // ═══════════════════════════════════════════════════════════════
  // ACTION VALUES
  // ═══════════════════════════════════════════════════════════════
  
  static const String actionView = 'view';
  static const String actionLike = 'like';
  static const String actionUnlike = 'unlike';
  static const String actionEdit = 'edit';
  static const String actionShare = 'share';
  static const String actionSave = 'save';
  static const String actionDelete = 'delete';
  static const String actionResume = 'resume';
  static const String actionAdd = 'add';
  static const String actionRemove = 'remove';
  static const String actionDisplay = 'display';
  static const String actionGenerate = 'generate';
  static const String actionStart = 'start';
  static const String actionComplete = 'complete';
  static const String actionCancel = 'cancel';
  static const String actionDownload = 'download';
  
  // ═══════════════════════════════════════════════════════════════
  // SECTION TYPE VALUES
  // ═══════════════════════════════════════════════════════════════
  
  static const String sectionTypeCategory = 'category';
  static const String sectionTypeService = 'service';
  static const String sectionTypeHomeSection = 'home_section';
  static const String sectionTypeSearch = 'search';
  static const String sectionTypeFavorites = 'favorites';
  static const String sectionTypeDrafts = 'drafts';
  static const String sectionTypeSubcategory = 'subcategory';

  // ═══════════════════════════════════════════════════════════════
  // SOURCE VALUES (where user came from)
  // ═══════════════════════════════════════════════════════════════

  static const String sourceHome = 'home';
  static const String sourceCategory = 'category';
  static const String sourceSubcategory = 'subcategory';
  static const String sourceSearch = 'search';
  static const String sourceFavorites = 'favorites';
  static const String sourceDraft = 'draft';
  static const String sourceViewAll = 'view_all';

  // ═══════════════════════════════════════════════════════════════
  // SHARE PLATFORM VALUES
  // ═══════════════════════════════════════════════════════════════

  static const String platformWhatsApp = 'whatsapp';
  static const String platformFacebook = 'facebook';
  static const String platformInstagram = 'instagram';
  static const String platformGeneral = 'general';
  static const String platformTwitter = 'twitter';
  static const String platformLinkedIn = 'linkedin';

  // ═══════════════════════════════════════════════════════════════
  // DOWNLOAD FORMAT VALUES
  // ═══════════════════════════════════════════════════════════════

  static const String formatPng = 'png';
  static const String formatJpg = 'jpg';
  static const String formatPdf = 'pdf';
  
  // ═══════════════════════════════════════════════════════════════
  // QR CODE TYPE VALUES
  // ═══════════════════════════════════════════════════════════════
  
  static const String qrTypeUrl = 'url';
  static const String qrTypeText = 'text';
  static const String qrTypeEmail = 'email';
  static const String qrTypePhone = 'phone';
  static const String qrTypeWifi = 'wifi';
  static const String qrTypeContact = 'contact';
  static const String qrTypeLocation = 'location';
  
  // ═══════════════════════════════════════════════════════════════
  // USER PROPERTY KEYS
  // ═══════════════════════════════════════════════════════════════
  
  static const String userPropHasPhoneAuth = 'has_phone_auth';
  static const String userPropAppVersion = 'app_version';
  static const String userPropEngagementLevel = 'engagement_level';
  static const String userPropPreferredCategory = 'preferred_category';
  static const String userPropUsageFrequency = 'usage_frequency';
  static const String userPropSignUpMethod = 'sign_up_method';
  
  // ═══════════════════════════════════════════════════════════════
  // ENGAGEMENT LEVEL VALUES
  // ═══════════════════════════════════════════════════════════════
  
  static const String engagementLow = 'low';
  static const String engagementMedium = 'medium';
  static const String engagementHigh = 'high';
  
  // ═══════════════════════════════════════════════════════════════
  // USAGE FREQUENCY VALUES
  // ═══════════════════════════════════════════════════════════════
  
  static const String usageDaily = 'daily';
  static const String usageWeekly = 'weekly';
  static const String usageMonthly = 'monthly';
  static const String usageRare = 'rare';
  
  // ═══════════════════════════════════════════════════════════════
  // ERROR TYPE VALUES
  // ═══════════════════════════════════════════════════════════════
  
  static const String errorTypeNetwork = 'network_error';
  static const String errorTypeAuth = 'auth_error';
  static const String errorTypeValidation = 'validation_error';
  static const String errorTypeApi = 'api_error';
  static const String errorTypeUnknown = 'unknown_error';
}