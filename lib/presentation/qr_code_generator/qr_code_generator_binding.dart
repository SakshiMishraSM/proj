import 'package:get/get.dart';

import 'qr_code_generator_logic.dart';

class QrCodeGeneratorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => QrCodeGeneratorLogic());
  }
}
