import 'package:get/get.dart';

import 'services_screen_logic.dart';

class Services_screenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => Services_screenLogic());
  }
}
