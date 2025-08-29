import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const String _firstOpenDateKey = 'first_open_date';
  static const String _appOpenCountKey = 'app_open_count';
  static const String _dobDialogShownKey = 'dob_dialog_shown';
  static const String _genderDialogShownKey = 'gender_dialog_shown';
  static const String _featureShowcaseShownKey = 'feature_showcase_shown';
  static const String _featureShowcaseLastShownKey = 'feature_showcase_last_shown_timestamp';
  
  // 3 days in milliseconds
  static const int _featureShowcaseIntervalMs = 3 * 24 * 60 * 60 * 1000; // 259,200,000 ms
  static const String _notificationsEnabledKey = 'notifications_enabled';

  /// Records when the app is opened
  static Future<void> recordAppOpen() async {
    final prefs = await SharedPreferences.getInstance();

    // Record first open date if not already recorded
    if (!prefs.containsKey(_firstOpenDateKey)) {
      await prefs.setString(_firstOpenDateKey, DateTime.now().toIso8601String());
    }

    // Increment app open count
    int currentCount = prefs.getInt(_appOpenCountKey) ?? 0;
    await prefs.setInt(_appOpenCountKey, currentCount + 1);
  }

  /// Checks if the DOB dialog should be shown (on the third day)
  static Future<bool> shouldShowDobDialog() async {
    final prefs = await SharedPreferences.getInstance();

    // Check if dialog was already shown
    bool dialogShown = prefs.getBool(_dobDialogShownKey) ?? false;
    if (dialogShown) return false;

    // Check if it's the third day
    String? firstOpenStr = prefs.getString(_firstOpenDateKey);
    if (firstOpenStr == null) return false;

    DateTime firstOpen = DateTime.parse(firstOpenStr);
    DateTime now = DateTime.now();
    int daysDifference = now.difference(firstOpen).inDays;

    return daysDifference >= 2; // Third day (0, 1, 2...)
  }

  /// Marks that the DOB dialog has been shown
  static Future<void> markDobDialogShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dobDialogShownKey, true);
  }

  /// Resets the DOB dialog state (for testing purposes)
  static Future<void> resetDobDialogState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_dobDialogShownKey);
    await prefs.remove(_firstOpenDateKey);
    await prefs.remove(_appOpenCountKey);
  }

  /// Checks if the gender dialog should be shown (on the third day)
  static Future<bool> shouldShowGenderDialog() async {
    final prefs = await SharedPreferences.getInstance();

    // Check if dialog was already shown
    bool dialogShown = prefs.getBool(_genderDialogShownKey) ?? false;
    if (dialogShown) return false;

    // Check if it's the third day
    String? firstOpenStr = prefs.getString(_firstOpenDateKey);
    if (firstOpenStr == null) return false;

    DateTime firstOpen = DateTime.parse(firstOpenStr);
    DateTime now = DateTime.now();
    int daysDifference = now.difference(firstOpen).inDays;

    return daysDifference >= 2; // Third day (0, 1, 2...)
  }

  /// Marks that the gender dialog has been shown
  static Future<void> markGenderDialogShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_genderDialogShownKey, true);
  }

  /// Resets the gender dialog state (for testing purposes)
  static Future<void> resetGenderDialogState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_genderDialogShownKey);
  }

  /// Checks if the feature showcase should be shown based on 3-day interval
  static Future<bool> shouldShowFeatureShowcase() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Handle backward compatibility: check for old boolean flag
    final bool oldFlagExists = prefs.containsKey(_featureShowcaseShownKey) && 
                               prefs.get(_featureShowcaseShownKey) is bool;
    
    if (oldFlagExists) {
      final bool wasShown = prefs.getBool(_featureShowcaseShownKey) ?? false;
      if (wasShown) {
        // Migrate old users: set timestamp to 4 days ago so they see showcase immediately
        final fourDaysAgo = DateTime.now().millisecondsSinceEpoch - (4 * 24 * 60 * 60 * 1000);
        await prefs.setInt(_featureShowcaseLastShownKey, fourDaysAgo);
        await prefs.remove(_featureShowcaseShownKey); // Remove old boolean flag
      }
    }
    
    // Get the last shown timestamp
    final int lastShownTimestamp = prefs.getInt(_featureShowcaseLastShownKey) ?? 0;
    
    // If never shown (timestamp is 0), show immediately
    if (lastShownTimestamp == 0) {
      return true;
    }
    
    // Check if 3 days have passed since last shown
    final int currentTimestamp = DateTime.now().millisecondsSinceEpoch;
    final int timeSinceLastShown = currentTimestamp - lastShownTimestamp;
    
    return timeSinceLastShown >= _featureShowcaseIntervalMs;
  }

  /// Marks that the feature showcase has been shown with current timestamp
  static Future<void> markFeatureShowcaseShown() async {
    final prefs = await SharedPreferences.getInstance();
    final int currentTimestamp = DateTime.now().millisecondsSinceEpoch;
    await prefs.setInt(_featureShowcaseLastShownKey, currentTimestamp);
    
    // Clean up old boolean flag if it exists
    if (prefs.containsKey(_featureShowcaseShownKey)) {
      await prefs.remove(_featureShowcaseShownKey);
    }
  }

  /// Gets the timestamp when feature showcase was last shown
  static Future<int> getFeatureShowcaseLastShownTimestamp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_featureShowcaseLastShownKey) ?? 0;
  }

  /// Checks how many days have passed since feature showcase was last shown
  static Future<int> getDaysSinceFeatureShowcaseLastShown() async {
    final int lastShownTimestamp = await getFeatureShowcaseLastShownTimestamp();
    if (lastShownTimestamp == 0) return -1; // Never shown
    
    final int currentTimestamp = DateTime.now().millisecondsSinceEpoch;
    final int timeDifferenceMs = currentTimestamp - lastShownTimestamp;
    return (timeDifferenceMs / (24 * 60 * 60 * 1000)).floor(); // Convert to days
  }

  /// Resets the feature showcase state (for testing purposes)
  static Future<void> resetFeatureShowcaseState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_featureShowcaseShownKey);
    await prefs.remove(_featureShowcaseLastShownKey);
  }
  
  /// Forces feature showcase to show immediately (for testing)
  static Future<void> forceFeatureShowcaseToShow() async {
    final prefs = await SharedPreferences.getInstance();
    // Set timestamp to 4 days ago so it will show immediately
    final fourDaysAgo = DateTime.now().millisecondsSinceEpoch - (4 * 24 * 60 * 60 * 1000);
    await prefs.setInt(_featureShowcaseLastShownKey, fourDaysAgo);
  }

  /// Gets the user's notification preference
  /// Returns true by default for first-time users (notifications enabled by default)
  /// Returns the stored preference for existing users
  static Future<bool> getNotificationPreference() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_notificationsEnabledKey)) {
      // First-time user - default to enabled
      return true;
    }
    return prefs.getBool(_notificationsEnabledKey) ?? true;
  }

  /// Sets the user's notification preference
  static Future<void> setNotificationPreference(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, enabled);
  }

  /// Checks if user has ever made a notification choice
  /// Returns true if this is the first time the user is being asked about notifications
  static Future<bool> isFirstTimeNotificationPrompt() async {
    final prefs = await SharedPreferences.getInstance();
    return !prefs.containsKey(_notificationsEnabledKey);
  }

  /// Resets notification preferences (for testing purposes)
  static Future<void> resetNotificationPreference() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_notificationsEnabledKey);
  }
}
