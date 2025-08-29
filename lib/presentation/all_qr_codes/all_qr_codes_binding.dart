import 'package:get/get.dart';

import 'all_qr_codes_logic.dart';

class AllQrCodesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AllQrCodesLogic());
  }
}
