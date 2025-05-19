import 'package:get/get.dart';

import 'add_colleague_logic.dart';

class AddColleagueBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddColleagueLogic());
  }
}
