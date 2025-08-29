// import 'package:get/get.dart';
//
// import 'profile_settings_logic.dart';
//
// class Profile_settingsBinding extends Bindings {
//   @override
//   void dependencies() {
//     Get.lazyPut(() => Profile_settingsLogic());
//   }
// }

import 'package:get/get.dart';
import 'package:nyota_user/presentation/profile_settings/profile_settings_controller.dart';

class ProfileSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProfileSettingsController());
  }
}
