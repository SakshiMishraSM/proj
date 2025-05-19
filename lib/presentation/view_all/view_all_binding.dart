import 'package:get/get.dart';

import 'view_all_logic.dart';

class View_allBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => View_allLogic());
  }
}
