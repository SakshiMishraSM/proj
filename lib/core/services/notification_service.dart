import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:nyota_user/core/services/analytics_service.dart';
import 'package:nyota_user/routes/app_routes.dart';
import '../utils/app_preferences.dart';

class NotificationService extends GetxService {
  static NotificationService get to => Get.find();
  
  /// Safely gets the NotificationService instance if it exists
  /// Returns null if the service hasn't been initialized
  static NotificationService? get toSafe {
    try {
      return Get.find<NotificationService>();
    } catch (e) {
      return null;
    }
  }
  
  static const String _appId = '17fae7f5-d27c-49c7-8ca8-dbd9d9e7b386';
  
  // Observable variables
  final RxBool _isInitialized = false.obs;
  final RxBool _isSubscribed = false.obs;
  final RxString _playerId = ''.obs;
  final RxInt _notificationCount = 0.obs;
  final RxList<OSNotification> _notifications = <OSNotification>[].obs;

  // Getters
  bool get isInitialized => _isInitialized.value;
  bool get isSubscribed => _isSubscribed.value;
  String get playerId => _playerId.value;
  int get notificationCount => _notificationCount.value;
  List<OSNotification> get notifications => _notifications;

  Future<NotificationService> init() async {
    await initializeOneSignal();
    return this;
  }

  /// Initializes notifications when user opts in
  /// This method can be called at any time to enable notifications
  Future<void> enableNotifications() async {
    try {
      debugPrint('NotificationService: Enabling notifications...');
      debugPrint('NotificationService: Current subscription state: ${_isSubscribed.value}');
      debugPrint('NotificationService: Is initialized: ${_isInitialized.value}');
      
      if (!_isInitialized.value) {
        debugPrint('NotificationService: Not initialized, calling initializeOneSignal()');
        await initializeOneSignal();
      }
      
      // Critical fix: Opt user back into OneSignal notifications
      debugPrint('NotificationService: Calling OneSignal.optIn()...');
      OneSignal.User.pushSubscription.optIn();
      _isSubscribed.value = true;
      debugPrint('NotificationService: Called OneSignal.optIn(), subscription state: ${_isSubscribed.value}');
      
      await AppPreferences.setNotificationPreference(true);
      
      debugPrint('NotificationService: Successfully enabled notifications and saved preference');
      AnalyticsService.to.trackScreenView('notifications_enabled');
    } catch (e) {
      debugPrint('NotificationService: Error enabling notifications: $e');
      AnalyticsService.to.trackError('notification_enable_error', e.toString());
      rethrow;
    }
  }

  /// Disables notifications and saves preference
  Future<void> disableNotifications() async {
    try {
      debugPrint('NotificationService: Disabling notifications...');
      debugPrint('NotificationService: Current subscription state: ${_isSubscribed.value}');
      
      if (_isInitialized.value) {
        // Unsubscribe from notifications
        OneSignal.User.pushSubscription.optOut();
        _isSubscribed.value = false;
        debugPrint('NotificationService: Called OneSignal.optOut(), subscription state: ${_isSubscribed.value}');
      }
      await AppPreferences.setNotificationPreference(false);
      
      debugPrint('NotificationService: Successfully disabled notifications and saved preference');
      AnalyticsService.to.trackScreenView('notifications_disabled');
    } catch (e) {
      debugPrint('NotificationService: Error disabling notifications: $e');
      AnalyticsService.to.trackError('notification_disable_error', e.toString());
    }
  }

  /// Checks if notifications are currently enabled based on user preference
  /// Returns true by default for new users (notifications enabled by default)
  Future<bool> areNotificationsEnabledByUser() async {
    final preference = await AppPreferences.getNotificationPreference();
    return preference;
  }

  Future<void> initializeOneSignal() async {
    try {
      // Initialize OneSignal
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
      OneSignal.initialize(_appId);

      // Request notification permissions
      await OneSignal.Notifications.requestPermission(true);

      // Set up notification handlers
      _setupNotificationHandlers();

      // Get initial subscription state
      final subscriptionState = OneSignal.User.pushSubscription.optedIn;
      _isSubscribed.value = subscriptionState ?? false;

      // Get player ID if available
      final playerId = OneSignal.User.pushSubscription.id;
      if (playerId != null) {
        _playerId.value = playerId;
      }

      _isInitialized.value = true;

      // Track initialization in analytics
      AnalyticsService.to.trackScreenView('notification_service_initialized');

    } catch (e) {
      AnalyticsService.to.trackError('notification_init_error', e.toString());
    }
  }

  void _setupNotificationHandlers() {
    // Handle notification received (when app is in foreground)
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      // Add to local notification list
      _notifications.add(event.notification);
      _notificationCount.value = _notifications.length;

      // Track in analytics
      AnalyticsService.to.trackScreenView('notification_received_foreground');

      // Display the notification
      // event.preventDefault = false; // This might not be available, so commenting out
    });

    // Handle notification click (when user taps on notification)
    OneSignal.Notifications.addClickListener((event) {
      // Track click in analytics
      AnalyticsService.to.trackScreenView('notification_clicked');

      // Handle notification click navigation
      _handleNotificationClick(event.notification);
    });

    // Handle permission changes
    OneSignal.Notifications.addPermissionObserver((state) {
      AnalyticsService.to.trackScreenView('notification_permission_changed');
    });

    // Handle subscription changes
    OneSignal.User.pushSubscription.addObserver((state) {
      debugPrint('NotificationService: OneSignal subscription state changed');
      debugPrint('NotificationService: Previous opted-in: ${state.previous.optedIn}');
      debugPrint('NotificationService: Current opted-in: ${state.current.optedIn}');
      debugPrint('NotificationService: Previous player ID: ${state.previous.id}');
      debugPrint('NotificationService: Current player ID: ${state.current.id}');
      
      _isSubscribed.value = state.current.optedIn;
      
      if (state.current.id != null) {
        _playerId.value = state.current.id!;
        debugPrint('NotificationService: Updated player ID: ${_playerId.value}');
      }

      AnalyticsService.to.trackScreenView('push_subscription_changed');
    });
  }

  void _handleNotificationClick(OSNotification notification) {
    // Extract custom data from notification
    final additionalData = notification.additionalData;
    
    if (additionalData != null) {
      // Handle different notification types based on custom data
      final String? screen = additionalData['screen'];
      
      switch (screen) {
        case 'notifications':
          Get.toNamed(AppRoutes.notifications);
          break;
        case 'home':
          Get.toNamed(AppRoutes.homescreen);
          break;
        case 'profile':
          Get.toNamed(AppRoutes.profileSettings);
          break;
        case 'services':
          Get.toNamed(AppRoutes.services);
          break;
        default:
          // Default action - navigate to notifications screen
          Get.toNamed(AppRoutes.notifications);
      }
      
      // Track navigation
      AnalyticsService.to.trackScreenView('notification_navigation');
    } else {
      // No custom data, navigate to notifications screen
      Get.toNamed(AppRoutes.notifications);
    }
  }

  // Set user ID for targeted notifications
  Future<void> setUserId(String userId) async {
    if (!_isInitialized.value) return;
    
    try {
      await OneSignal.login(userId);
      AnalyticsService.to.trackScreenView('notification_user_login');
    } catch (e) {
      AnalyticsService.to.trackError('notification_user_login_error', e.toString());
    }
  }

  // Remove user ID (logout)
  Future<void> removeUserId() async {
    if (!_isInitialized.value) return;
    
    try {
      await OneSignal.logout();
      AnalyticsService.to.trackScreenView('notification_user_logout');
    } catch (e) {
      // Handle error silently
    }
  }

  // Set user tags for segmentation
  Future<void> setUserTags(Map<String, String> tags) async {
    if (!_isInitialized.value) return;
    
    try {
      OneSignal.User.addTags(tags);
      AnalyticsService.to.trackScreenView('notification_tags_set');
    } catch (e) {
      // Handle error silently
    }
  }

  // Remove user tags
  Future<void> removeUserTags(List<String> tagKeys) async {
    if (!_isInitialized.value) return;
    
    try {
      OneSignal.User.removeTags(tagKeys);
      AnalyticsService.to.trackScreenView('notification_tags_removed');
    } catch (e) {
      // Handle error silently
    }
  }

  // Request notification permission
  Future<bool> requestPermission() async {
    if (!_isInitialized.value) return false;
    
    try {
      final permission = await OneSignal.Notifications.requestPermission(true);
      AnalyticsService.to.trackScreenView('notification_permission_requested');
      return permission;
    } catch (e) {
      return false;
    }
  }

  // Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    if (!_isInitialized.value) return false;
    
    try {
      return OneSignal.Notifications.permission;
    } catch (e) {
      return false;
    }
  }

  // Get unread notification count
  int getUnreadCount() {
    return _notificationCount.value;
  }

  // Mark notification as read
  void markNotificationAsRead(String notificationId) {
    _notifications.removeWhere((notification) => 
        notification.notificationId == notificationId);
    _notificationCount.value = _notifications.length;
    
    AnalyticsService.to.trackScreenView('notification_marked_read');
  }

  // Clear all notifications
  void clearAllNotifications() {
    _notifications.clear();
    _notificationCount.value = 0;
    
    AnalyticsService.to.trackScreenView('notifications_cleared_all');
  }

  // Get player ID for external API calls
  String? getPlayerId() {
    return _playerId.value.isNotEmpty ? _playerId.value : null;
  }

  // Send notification (for testing - typically done from backend)
  Future<void> sendTestNotification() async {
    try {
      // This would typically be done from your backend
      // Including here for testing purposes only
      AnalyticsService.to.trackScreenView('test_notification_sent');
    } catch (e) {
      // Handle error silently
    }
  }
}