import 'package:get/get.dart';
import 'package:nyota_user/presentation/display_settings/display_settings_controller.dart';

class DisplaySettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DisplaySettingsController());
  }
}

