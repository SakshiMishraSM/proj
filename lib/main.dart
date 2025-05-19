import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/deeplink_handler.dart';
import 'core/theme/theme_helper.dart';
import 'core/utils/InitialBindings.dart';
import 'core/utils/size_utils.dart';
import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitDown,
    DeviceOrientation.portraitUp,
  ]);

  await DeepLinkHandler.init();
  await ThemeHelper().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(builder: (context, orientation, deviceType) {
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeHelper().themeData(),
        title: 'User Mobile Application',
        initialRoute: AppRoutes.initialRoute,
        getPages: AppRoutes.pages,
        initialBinding: InitialBindings(),
        popGesture: Get.isPopGestureEnable,
        enableLog: true,
        opaqueRoute: true,
      );
    });
  }
}

// Black screen
// whole last edit clickable
//

//
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'core/theme/theme_helper.dart';
// import 'core/utils/InitialBindings.dart';
// import 'core/utils/size_utils.dart';
// import 'core/utils/logger_service.dart';
// import 'core/utils/global_exception_handler.dart';
// import 'routes/app_routes.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitDown,
//     DeviceOrientation.portraitUp,
//   ]);
//
//   // Initialize logger and error handling
//   final loggerService = LoggerService();
//   final exceptionHandler = GlobalExceptionHandler();
//
//   // Wrap the entire app in a zone to catch uncaught errors
//   runZonedGuarded(() async {
//     loggerService.i('Application starting up');
//     exceptionHandler.initialize();
//     await ThemeHelper().init();
//     runApp(const MyApp());
//   }, (error, stack) {
//     loggerService.e('Fatal Error in main.dart', error, stack);
//   });
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Sizer(builder: (context, orientation, deviceType) {
//       return GetMaterialApp(
//         debugShowCheckedModeBanner: false,
//         theme: ThemeHelper().themeData(),
//         title: 'User Mobile Application',
//         initialRoute: AppRoutes.initialRoute,
//         getPages: AppRoutes.pages,
//         initialBinding: InitialBindings(),
//         popGesture: Get.isPopGestureEnable,
//         enableLog: true,
//         opaqueRoute: true,
//       );
//     });
//   }
// }