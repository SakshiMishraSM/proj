import 'package:get/get.dart';
import 'package:nyota_user/core/services/analytics_service.dart';
import 'package:nyota_user/core/services/notification_service.dart';
import 'package:nyota_user/presentation/edit_profile/profileService.dart';
import 'package:nyota_user/core/utils/app_preferences.dart';
import 'package:nyota_user/routes/app_routes.dart';
import 'package:nyota_user/core/errors/failures.dart';
import 'package:logger/logger.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'notifications_state.dart';
import '../../data/repositories/notifications_repository.dart';
import '../../data/models/notification_models.dart';

class NotificationsController extends GetxController {
  final NotificationsState state = NotificationsState();
  final NotificationsRepository _repository = NotificationsRepository();
  final logger = Logger();
  
  // OneSignal notification service - safely get instance
  NotificationService? get _notificationService => NotificationService.toSafe;

  final RxBool isRefreshing = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
    
    // Track notifications screen access
    AnalyticsService.to.trackScreenView('notifications_screen');
    
    // Listen to OneSignal notifications
    _setupNotificationListeners();
  }
  
  void _setupNotificationListeners() {
    // Refresh notifications periodically or when service updates
    // Since we can't access private members, we'll refresh data manually
    _refreshNotifications();
  }
  
  void _refreshNotifications() {
    // Get notifications from OneSignal service if available
    final service = _notificationService;
    if (service != null) {
      final oneSignalNotifications = service.notifications;
      _convertOneSignalNotifications(oneSignalNotifications);
    } else {
      // Service not available, load mock notifications
      loadMockNotifications();
    }
  }
  
  void _convertOneSignalNotifications(List<OSNotification> osNotifications) {
    final convertedNotifications = osNotifications.map((osNotification) {
      return NotificationItem(
        id: osNotification.notificationId,
        title: osNotification.title ?? 'Notification',
        message: osNotification.body ?? 'No message',
        time: 'now', // OSNotification doesn't have sendAfter, using 'now' as default
        type: _getNotificationType(osNotification.additionalData),
        isRead: false, // OneSignal doesn't track read status in the same way
      );
    }).toList();
    
    // If we have OneSignal notifications, use them, otherwise use mock data
    if (convertedNotifications.isNotEmpty) {
      state.notifications.assignAll(convertedNotifications);
    } else {
      loadMockNotifications();
    }
  }
  
  NotificationType _getNotificationType(Map<String, dynamic>? additionalData) {
    if (additionalData == null) return NotificationType.notification;
    
    final String? type = additionalData['type'];
    switch (type) {
      case 'service':
        return NotificationType.service;
      case 'group':
        return NotificationType.group;
      default:
        return NotificationType.notification;
    }
  }
  

  Future<void> loadNotifications() async {
    state.isLoading.value = true;
    state.errorMessage.value = '';
    
    try {
      logger.d('Loading notifications from API...');
      
      // Fetch notifications from API
      final notificationResponse = await _repository.fetchNotifications();
      
      // Convert API items to UI items
      final apiNotifications = notificationResponse.results
          .map((apiItem) => NotificationItem.fromApiItem(apiItem))
          .toList();
      
      // Load profile notifications
      final profileNotifications = await _loadProfileNotifications();
      
      // Combine API notifications with profile notifications
      final allNotifications = <NotificationItem>[
        ...profileNotifications,
        ...apiNotifications,
      ];
      
      state.notifications.assignAll(allNotifications);
      logger.d('Successfully loaded ${allNotifications.length} notifications');
      
    } on Failure catch (failure) {
      logger.e('Failed to load notifications: ${failure.message}');
      state.errorMessage.value = failure.message;
      
      // Fallback to profile notifications only if API fails
      final profileNotifications = await _loadProfileNotifications();
      state.notifications.assignAll(profileNotifications);
      
    } catch (e) {
      logger.e('Unexpected error loading notifications: $e');
      state.errorMessage.value = 'Failed to load notifications. Please try again.';
      
      // Fallback to profile notifications only
      final profileNotifications = await _loadProfileNotifications();
      state.notifications.assignAll(profileNotifications);
      
    } finally {
      state.isLoading.value = false;
    }
  }

  void loadMockNotifications() {
    // Mock data matching the design - this will be replaced with API call later
    final mockNotifications = [
      NotificationItem(
        id: '1',
        title: 'Hi Anastassia!',
        message: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit ut aliquam, purus sit amet luctus venenatis, lectus magna fringilla urna, porttitor',
        time: 'now',
        type: NotificationType.notification,
      ),
      NotificationItem(
        id: '2',
        title: 'Hi Anastassia!',
        message: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit ut aliquam, purus sit amet luctus venenatis, lectus magna fringilla urna, porttitor',
        time: 'now',
        type: NotificationType.notification,
      ),
      NotificationItem(
        id: '3',
        title: 'Hi Anastassia!',
        message: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit ut aliquam, purus sit amet luctus venenatis, lectus',
        time: 'now',
        type: NotificationType.service,
      ),
      NotificationItem(
        id: '4',
        title: 'Hi Anastassia!',
        message: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit ut aliquam, purus sit amet luctus venenatis, lectus',
        time: 'now',
        type: NotificationType.group,
        isRead: true,
      ),
      NotificationItem(
        id: '5',
        title: 'Hi Anastassia!',
        message: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit ut aliquam, purus sit amet luctus venenatis, lectus',
        time: 'now',
        type: NotificationType.notification,
      ),
      NotificationItem(
        id: '6',
        title: 'Hi Anastassia!',
        message: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit ut aliquam, purus sit amet luctus venenatis, lectus',
        time: 'now',
        type: NotificationType.service,
        isRead: true,
      ),
    ];

    state.notifications.assignAll(mockNotifications);
  }


  void toggleNotificationExpansion(String notificationId) {
    final index = state.notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      final notification = state.notifications[index];
      final updatedNotification = notification.copyWith(
        isExpanded: !notification.isExpanded,
      );
      state.notifications[index] = updatedNotification;
      
      // Track notification expansion
      AnalyticsService.to.trackScreenView('notification_toggled', parameters: {
        'notification_id': notificationId,
        'expanded': updatedNotification.isExpanded,
      });
    }
  }

  void markAsRead(String notificationId) {
    final index = state.notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      final notification = state.notifications[index];
      if (!notification.isRead) {
        final updatedNotification = notification.copyWith(isRead: true);
        state.notifications[index] = updatedNotification;
        
        // Track notification read
        AnalyticsService.to.trackScreenView('notification_read', parameters: {
          'notification_id': notificationId,
          'type': notification.type.name,
        });
      }
    }
  }

  void onBackPressed() {
    // Track back navigation
    AnalyticsService.to.trackScreenView('notifications_back_pressed');
    Get.back();
  }


  int getUnreadCount() {
    return state.notifications.where((n) => !n.isRead).length;
  }
  
  // OneSignal specific methods
  Future<void> requestNotificationPermission() async {
    final service = _notificationService;
    if (service == null) {
      AnalyticsService.to.trackScreenView('notification_permission_denied_service_unavailable');
      return;
    }
    
    final permission = await service.requestPermission();
    if (permission) {
      AnalyticsService.to.trackScreenView('notification_permission_granted');
    } else {
      AnalyticsService.to.trackScreenView('notification_permission_denied');
    }
  }
  
  Future<bool> areNotificationsEnabled() async {
    final service = _notificationService;
    if (service == null) return false;
    
    return await service.areNotificationsEnabled();
  }
  
  void setUserForNotifications(String userId) {
    final service = _notificationService;
    if (service != null) {
      service.setUserId(userId);
    }
  }
  
  void removeUserFromNotifications() {
    final service = _notificationService;
    if (service != null) {
      service.removeUserId();
    }
  }
  
  void setUserTags(Map<String, String> tags) {
    final service = _notificationService;
    if (service != null) {
      service.setUserTags(tags);
    }
  }
  
  Future<void> refreshNotifications() async {
    if (isRefreshing.value) return;
    
    isRefreshing.value = true;
    state.errorMessage.value = '';
    
    try {
      logger.d('Refreshing notifications from API...');
      
      // Force refresh from API
      final notificationResponse = await _repository.refreshNotifications();
      
      // Convert API items to UI items
      final apiNotifications = notificationResponse.results
          .map((apiItem) => NotificationItem.fromApiItem(apiItem))
          .toList();
      
      // Load profile notifications
      final profileNotifications = await _loadProfileNotifications();
      
      // Combine notifications
      final allNotifications = <NotificationItem>[
        ...profileNotifications,
        ...apiNotifications,
      ];
      
      state.notifications.assignAll(allNotifications);
      logger.d('Successfully refreshed ${allNotifications.length} notifications');
      
      // Track refresh action
      AnalyticsService.to.trackScreenView('notifications_refreshed', parameters: {
        'count': allNotifications.length,
      });
      
    } on Failure catch (failure) {
      logger.e('Failed to refresh notifications: ${failure.message}');
      state.errorMessage.value = failure.message;
      
    } catch (e) {
      logger.e('Unexpected error refreshing notifications: $e');
      state.errorMessage.value = 'Failed to refresh notifications. Please try again.';
      
    } finally {
      isRefreshing.value = false;
    }
  }

  /// Loads profile-related notifications for missing data
  Future<List<NotificationItem>> _loadProfileNotifications() async {
    try {
      logger.d('Loading profile notifications...');
      
      // Fetch profile data from API
      final profileResponse = await ProfileApiService.fetchProfile();
      logger.d('Profile response for notifications: $profileResponse');
      
      // Generate notifications for missing profile data
      final profileNotifications = await _generateProfileNotifications(profileResponse);
      logger.d('Generated ${profileNotifications.length} profile notifications');
      
      return profileNotifications;
      
    } catch (e) {
      logger.e('Error loading profile notifications: $e');
      return [];
    }
  }

  /// Generates profile notifications based on missing data
  Future<List<NotificationItem>> _generateProfileNotifications(Map<String, dynamic> profileData) async {
    final List<NotificationItem> notifications = [];
    
    logger.d('Checking profile data: $profileData');
    
    // Check if DOB is missing
    final dobMissing = _isDobMissing(profileData);
    logger.d('DOB missing: $dobMissing');
    
    if (dobMissing) {
      // Only show DOB notification if we haven't shown the dialog recently
      final shouldShowDobDialog = await AppPreferences.shouldShowDobDialog();
      logger.d('Should show DOB dialog: $shouldShowDobDialog');
      
      // TEMPORARY: Always show notification for testing
      if (true) { // Changed from shouldShowDobDialog
        notifications.add(NotificationItem(
          id: 'profile_dob_missing',
          title: 'Complete Your Profile',
          message: 'Add your date of birth to get personalized recommendations and content that matches your age.',
          time: 'now',
          type: NotificationType.profile,
          actionData: 'dob',
        ));
        logger.d('Added DOB notification (forced for testing)');
      }
    }

    // Check if gender is missing
    final genderMissing = _isGenderMissing(profileData);
    logger.d('Gender missing: $genderMissing');
    
    if (genderMissing) {
      // Only show gender notification if we haven't shown the dialog recently
      final shouldShowGenderDialog = await AppPreferences.shouldShowGenderDialog();
      logger.d('Should show gender dialog: $shouldShowGenderDialog');
      
      // TEMPORARY: Always show notification for testing
      if (true) { // Changed from shouldShowGenderDialog
        notifications.add(NotificationItem(
          id: 'profile_gender_missing',
          title: 'Personalize Your Experience',
          message: 'Select your gender to receive quotes, templates, and messages tailored just for you.',
          time: 'now',
          type: NotificationType.profile,
          actionData: 'gender',
        ));
        logger.d('Added gender notification (forced for testing)');
      }
    }

    logger.d('Total notifications generated: ${notifications.length}');
    return notifications;
  }

  /// Checks if date of birth is missing from profile response
  bool _isDobMissing(Map<String, dynamic> profileResponse) {
    final birthDate = profileResponse['birth_date'];
    logger.d('DOB check - birth_date value: $birthDate');
    final missing = birthDate == null ||
           birthDate.toString().isEmpty ||
           birthDate.toString().trim() == '';
    logger.d('DOB is missing: $missing');
    return missing;
  }

  /// Checks if gender is missing from profile response
  bool _isGenderMissing(Map<String, dynamic> profileResponse) {
    final gender = profileResponse['gender'];
    logger.d('Gender check - gender value: $gender');
    final missing = gender == null ||
           gender.toString().isEmpty ||
           gender.toString().trim() == '';
    logger.d('Gender is missing: $missing');
    return missing;
  }

  /// Handles notification tap - navigate appropriately based on type
  void onNotificationTap(NotificationItem notification) {
    // Mark as read
    markAsRead(notification.id);
    
    // Handle different notification types
    if (notification.type == NotificationType.profile) {
      _handleProfileNotificationTap(notification);
    } else {
      // Handle API notification navigation
      _handleApiNotificationTap(notification);
    }
    
    // Track notification tap
    AnalyticsService.to.trackScreenView('notification_tapped', parameters: {
      'notification_id': notification.id,
      'type': notification.type.name,
      'action_data': notification.actionData ?? 'none',
      'navigation_screen': notification.navigationScreen ?? 'none',
    });
  }

  /// Handles tapping on profile notifications
  void _handleProfileNotificationTap(NotificationItem notification) {
    // Navigate to profile settings
    Get.toNamed(AppRoutes.profileSettings);
    
    // Track profile notification tap
    AnalyticsService.to.trackScreenView('profile_notification_tapped', parameters: {
      'action_data': notification.actionData ?? 'unknown',
    });
  }

  /// Handles tapping on API notifications
  void _handleApiNotificationTap(NotificationItem notification) {
    final navigationScreen = notification.navigationScreen;
    
    logger.d('Handling API notification tap: ${notification.id}, screen: $navigationScreen');
    
    if (navigationScreen != null) {
      switch (navigationScreen.toLowerCase()) {
        case 'home':
          Get.toNamed(AppRoutes.homescreen);
          break;
        case 'profile':
          Get.toNamed(AppRoutes.profileSettings);
          break;
        // Add more navigation cases as needed
        default:
          logger.d('Unknown navigation screen: $navigationScreen');
          break;
      }
    }
    
    // Track API notification tap
    AnalyticsService.to.trackScreenView('api_notification_tapped', parameters: {
      'notification_id': notification.id,
      'navigation_screen': navigationScreen ?? 'none',
    });
  }
  
  /// Get error message for display
  String getErrorMessage() {
    return state.errorMessage.value.isEmpty 
        ? 'Unable to load notifications. Please try again.'
        : state.errorMessage.value;
  }

  /// Check if there's an error state
  bool get hasError => state.errorMessage.value.isNotEmpty;

  @override
  void onClose() {
    // Clean up state and resources
    try {
      // Clear notifications state to free memory
      state.notifications.clear();
      logger.d('NotificationsController: Disposed resources');
    } catch (e) {
      // Fail silently if already disposed
      logger.w('NotificationsController: Error during disposal: $e');
    }
    super.onClose();
  }
}