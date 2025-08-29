// lib/core/utils/refresh_history_manager.dart
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

/// A utility class to track and manage refresh history for different sections of the app
class RefreshHistoryManager extends GetxService {
  // Store last refresh timestamps for different sections
  final Map<String, DateTime> _lastRefreshTimes = {};
  late SharedPreferences _prefs;

  // Keys for SharedPreferences storage
  static const String _prefKeyPrefix = 'last_refresh_';

  // Initialize with SharedPreferences
  Future<RefreshHistoryManager> init() async {
    _prefs = await SharedPreferences.getInstance();

    // Load saved refresh times from SharedPreferences
    await _loadRefreshTimes();

    return this;
  }

  // Load saved refresh times from SharedPreferences
  Future<void> _loadRefreshTimes() async {
    try {
      final keys = _prefs.getKeys().where((key) => key.startsWith(_prefKeyPrefix));

      for (final key in keys) {
        final timestamp = _prefs.getString(key);
        if (timestamp != null) {
          try {
            final sectionKey = key.substring(_prefKeyPrefix.length);
            _lastRefreshTimes[sectionKey] = DateTime.parse(timestamp);
          } catch (e) {
            debugPrint('Error parsing timestamp for $key: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading refresh times: $e');
    }
  }

  // Record a refresh time for a specific section
  Future<void> recordRefresh(String section) async {
    final now = DateTime.now();
    _lastRefreshTimes[section] = now;

    try {
      await _prefs.setString('$_prefKeyPrefix$section', now.toIso8601String());
    } catch (e) {
      debugPrint('Error saving refresh time for $section: $e');
    }
  }

  // Record refresh for multiple sections at once
  Future<void> recordMultiSectionRefresh(List<String> sections) async {
    final now = DateTime.now();

    for (final section in sections) {
      _lastRefreshTimes[section] = now;
      try {
        await _prefs.setString('$_prefKeyPrefix$section', now.toIso8601String());
      } catch (e) {
        debugPrint('Error saving refresh time for $section: $e');
      }
    }
  }

  // Get the last refresh time for a specific section
  DateTime? getLastRefreshTime(String section) {
    return _lastRefreshTimes[section];
  }

  // Get the formatted string for when a section was last refreshed
  String getFormattedLastRefresh(String section, {bool shortened = false}) {
    final lastRefresh = _lastRefreshTimes[section];

    if (lastRefresh == null) {
      return shortened ? 'Never updated' : 'Never updated';
    }

    final now = DateTime.now();
    final difference = now.difference(lastRefresh);

    if (difference.inSeconds < 5) {
      return 'Just now';
    } else if (difference.inMinutes < 1) {
      return '${difference.inSeconds} seconds ago';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      // Format the date
      final DateFormat formatter = DateFormat('MMM d, yyyy');
      return formatter.format(lastRefresh);
    }
  }

  // Get a more detailed refresh history string
  String getDetailedRefreshInfo(String section) {
    final lastRefresh = _lastRefreshTimes[section];

    if (lastRefresh == null) {
      return 'This content has never been updated.';
    }

    final DateFormat dateFormatter = DateFormat('MMM d, yyyy');
    final DateFormat timeFormatter = DateFormat('h:mm a');

    return 'Last updated on ${dateFormatter.format(lastRefresh)} at ${timeFormatter.format(lastRefresh)}';
  }

  // Clear refresh history
  Future<void> clearHistory() async {
    _lastRefreshTimes.clear();

    try {
      final keys = _prefs.getKeys().where((key) => key.startsWith(_prefKeyPrefix));
      for (final key in keys) {
        await _prefs.remove(key);
      }
    } catch (e) {
      debugPrint('Error clearing refresh history: $e');
    }
  }
}