import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/models/feature_showcase_model.dart';
import 'package:nyota_user/core/services/analytics_service.dart';
import 'package:nyota_user/core/utils/app_preferences.dart';

class FeatureShowcaseController extends GetxController {
  // Observable variables
  final RxInt currentIndex = 0.obs;
  final RxBool isAutoPlaying = true.obs;
  
  // Analytics tracking
  int _totalPagesViewed = 0;
  DateTime? _showcaseStartTime;

  @override
  void onInit() {
    super.onInit();
    _showcaseStartTime = DateTime.now();
    _trackShowcaseDisplayed();
  }

  @override
  void onClose() {
    _trackShowcaseSession();
    super.onClose();
  }

  /// Handle page change in carousel
  void onPageChanged(int index) {
    currentIndex.value = index;
    _totalPagesViewed++;
    _trackPageViewed(index);
  }

  /// Handle skip button tap
  void onSkipTapped() {
    _trackSkipped();
    _completeShowcase();
  }

  /// Handle carousel completion (user viewed all pages)
  void onShowcaseCompleted() {
    _trackCompleted();
    _completeShowcase();
  }

  /// Mark showcase as complete (will reappear after 3 days)
  Future<void> _completeShowcase() async {
    try {
      // Mark showcase as shown with current timestamp (will reappear after 3 days)
      await AppPreferences.markFeatureShowcaseShown();
      debugPrint('Feature showcase marked as complete - will reappear in 3 days');
      
      // Track the completion with interval info
      await _trackShowcaseCompletionWithIntervalInfo();
    } catch (e) {
      debugPrint('Error completing feature showcase: $e');
    }
  }

  /// Track showcase completion with 3-day interval information
  Future<void> _trackShowcaseCompletionWithIntervalInfo() async {
    try {
      final int daysSinceLastShown = await AppPreferences.getDaysSinceFeatureShowcaseLastShown();
      final bool isFirstTimeUser = daysSinceLastShown == -1;
      
      AnalyticsService.to.trackScreenView(
        'feature_showcase_completed_with_interval',
        parameters: {
          'is_first_time_user': isFirstTimeUser,
          'days_since_last_shown': daysSinceLastShown,
          'will_reappear_in_days': 3,
          'pages_viewed': _totalPagesViewed,
          'total_features': FeatureShowcase.featuresCount,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    } catch (e) {
      debugPrint('Error tracking showcase completion with interval info: $e');
    }
  }

  /// Track when showcase is displayed
  void _trackShowcaseDisplayed() async {
    try {
      final int daysSinceLastShown = await AppPreferences.getDaysSinceFeatureShowcaseLastShown();
      final bool isFirstTimeUser = daysSinceLastShown == -1;
      
      AnalyticsService.to.trackScreenView(
        'feature_showcase_displayed',
        parameters: {
          'total_features': FeatureShowcase.featuresCount,
          'is_first_time_user': isFirstTimeUser,
          'days_since_last_shown': daysSinceLastShown,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    } catch (e) {
      debugPrint('Error tracking showcase display: $e');
      // Fallback to basic tracking
      AnalyticsService.to.trackScreenView(
        'feature_showcase_displayed',
        parameters: {
          'total_features': FeatureShowcase.featuresCount,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    }
  }

  /// Track when user views a specific page
  void _trackPageViewed(int index) {
    final feature = FeatureShowcase.getFeatureAt(index);
    AnalyticsService.to.trackScreenView(
      'feature_showcase_page_viewed',
      parameters: {
        'feature_index': index,
        'feature_name': feature.title,
        'total_features': FeatureShowcase.featuresCount,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  /// Track when user skips the showcase
  void _trackSkipped() async {
    try {
      final int daysSinceLastShown = await AppPreferences.getDaysSinceFeatureShowcaseLastShown();
      final bool isFirstTimeUser = daysSinceLastShown == -1;
      
      AnalyticsService.to.trackScreenView(
        'feature_showcase_skipped',
        parameters: {
          'pages_viewed': _totalPagesViewed,
          'current_page': currentIndex.value,
          'total_features': FeatureShowcase.featuresCount,
          'is_first_time_user': isFirstTimeUser,
          'days_since_last_shown': daysSinceLastShown,
          'will_reappear_in_days': 3,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    } catch (e) {
      debugPrint('Error tracking skipped showcase: $e');
      // Fallback to basic tracking
      AnalyticsService.to.trackScreenView(
        'feature_showcase_skipped',
        parameters: {
          'pages_viewed': _totalPagesViewed,
          'current_page': currentIndex.value,
          'total_features': FeatureShowcase.featuresCount,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    }
  }

  /// Track when user completes the entire showcase
  void _trackCompleted() {
    AnalyticsService.to.trackScreenView(
      'feature_showcase_completed',
      parameters: {
        'pages_viewed': _totalPagesViewed,
        'total_features': FeatureShowcase.featuresCount,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  /// Track overall showcase session
  void _trackShowcaseSession() {
    if (_showcaseStartTime != null) {
      final duration = DateTime.now().difference(_showcaseStartTime!);
      AnalyticsService.to.trackScreenView(
        'feature_showcase_session',
        parameters: {
          'session_duration_seconds': duration.inSeconds,
          'pages_viewed': _totalPagesViewed,
          'completion_rate': (_totalPagesViewed / FeatureShowcase.featuresCount * 100).round(),
          'final_page_index': currentIndex.value,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    }
  }

  /// Handle user interaction (tap, swipe)
  void onUserInteraction(String interactionType) {
    AnalyticsService.to.trackScreenView(
      'feature_showcase_interaction',
      parameters: {
        'interaction_type': interactionType,
        'current_page': currentIndex.value,
        'feature_name': FeatureShowcase.getFeatureAt(currentIndex.value).title,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }
}