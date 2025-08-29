import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/deeplink_handler.dart';
import 'core/theme/theme_helper.dart';
import 'core/utils/initial_bindings.dart';
import 'core/utils/size_utils.dart';
import 'core/utils/global_exception_handler.dart';
import 'core/services/analytics_service.dart';
import 'core/services/notification_service.dart';
import 'core/utils/app_preferences.dart';
import 'core/services/shared_image_service.dart';
import 'routes/app_routes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Global Exception Handler first (synchronous, lightweight)
  GlobalExceptionHandler().initialize();
  
  // Set device orientation immediately (synchronous, critical for UI)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitDown,
    DeviceOrientation.portraitUp,
  ]);

  // Initialize critical services synchronously before app starts
  await _initializeCriticalServices();

  // Start app with all critical services ready
  runApp(MyApp());
  
  // Initialize remaining services in background to prevent blocking
  _initializeOptionalServicesInBackground();
}

/// Initialize critical services synchronously before app starts
Future<void> _initializeCriticalServices() async {
  try {
    // Firebase must be initialized first
    await _initializeFirebase();
    
    // Initialize Analytics Service and put it in GetX
    await _initializeAnalytics();
    
    // Initialize Theme Helper 
    await _initializeTheme();
    
    debugPrint('Critical services initialized successfully');
  } catch (e) {
    debugPrint('Critical service initialization error: $e');
    // Put a placeholder analytics service to prevent crashes
    Get.put(AnalyticsService(), permanent: true);
  }
}

/// Initialize optional services in background after app starts
void _initializeOptionalServicesInBackground() {
  // Use microtask to prevent blocking
  scheduleMicrotask(() async {
    try {
      await Future.wait([
        _initializeDeepLinks(),
        _initializeNotificationService(),
        _initializeSharedImageService(),
      ]);
      
      // Track app start after everything is initialized
      _trackAppStartSafely();
    } catch (e) {
      debugPrint('Optional service initialization error: $e');
    }
  });
}

/// Initialize Firebase Core
Future<void> _initializeFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
}

/// Initialize Analytics Service
Future<void> _initializeAnalytics() async {
  try {
    // Create and initialize the service, then put it in GetX
    final analyticsService = AnalyticsService();
    await analyticsService.init();
    Get.put(analyticsService, permanent: true);
    debugPrint('Analytics service initialized and registered');
  } catch (e) {
    debugPrint('Analytics initialization error: $e');
    // Put a basic service instance to prevent crashes
    Get.put(AnalyticsService(), permanent: true);
  }
}

/// Initialize Theme Helper
Future<void> _initializeTheme() async {
  try {
    await ThemeHelper().init();
  } catch (e) {
    debugPrint('Theme initialization error: $e');
  }
}

/// Initialize Deep Link Handler
Future<void> _initializeDeepLinks() async {
  try {
    await DeepLinkHandler.init();
  } catch (e) {
    debugPrint('Deep link initialization error: $e');
  }
}

/// Initialize Notification Service (enabled by default for new users)
Future<void> _initializeNotificationService() async {
  try {
    final notificationPreference = await AppPreferences.getNotificationPreference();
    // Initialize if user has not explicitly disabled notifications
    // New users default to true, existing users keep their preference
    if (notificationPreference) {
      await Get.putAsync(() => NotificationService().init());
      debugPrint('Notification service initialized (preference: $notificationPreference)');
    } else {
      debugPrint('Notification service skipped (user disabled)');
    }
  } catch (e) {
    debugPrint('Notification service initialization error: $e');
  }
}

/// Initialize Shared Image Service
Future<void> _initializeSharedImageService() async {
  try {
    await Get.putAsync(() => SharedImageService().init());
    debugPrint('Shared image service initialized successfully');
  } catch (e) {
    debugPrint('Shared image service initialization error: $e');
  }
}

/// Track app start safely without blocking
void _trackAppStartSafely() {
  try {
    // Use microtask to avoid blocking the main thread
    scheduleMicrotask(() async {
      if (Get.isRegistered<AnalyticsService>()) {
        await AnalyticsService.to.trackAppStart();
      }
    });
  } catch (e) {
    debugPrint('App start tracking error: $e');
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}
class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    debugPrint('App State: App Initialized');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    switch (state) {
      case AppLifecycleState.resumed:
        debugPrint('App State: App Resumed - User has opened the application');
        _trackAppStateSafely(() => AnalyticsService.to.trackAppForeground());
        break;
      case AppLifecycleState.inactive:
        debugPrint('App State: App Inactive - User has switched to another app or system overlay');
        break;
      case AppLifecycleState.paused:
        debugPrint('App State: App Paused - User has gone to home screen or another app');
        _trackAppStateSafely(() => AnalyticsService.to.trackAppBackground());
        break;
      case AppLifecycleState.detached:
        debugPrint('App State: App Detached - App is about to be destroyed');
        break;
      case AppLifecycleState.hidden:
        debugPrint('App State: App Hidden - App is hidden from user');
        break;
    }
  }

  /// Safely track app state changes without crashing if service isn't ready
  void _trackAppStateSafely(Function() trackingFunction) {
    try {
      if (Get.isRegistered<AnalyticsService>()) {
        trackingFunction();
      }
    } catch (e) {
      debugPrint('Analytics tracking error: $e');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Sizer(builder: (context, orientation, deviceType) {
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeHelper().themeData(),
        title: 'Nyota Invite',
        initialRoute: AppRoutes.initialRoute,
        getPages: AppRoutes.pages,
        initialBinding: InitialBindings(),
        popGesture: Get.isPopGestureEnable,
        enableLog: true,
        opaqueRoute: true,
        navigatorObservers: _getNavigatorObservers(),
      );
    });
  }

  /// Get navigator observers safely - only include analytics observer if service is ready
  List<NavigatorObserver> _getNavigatorObservers() {
    try {
      if (Get.isRegistered<AnalyticsService>()) {
        return [AnalyticsService.to.observer];
      }
    } catch (e) {
      debugPrint('Error getting analytics observer: $e');
    }
    return [];
  }
}