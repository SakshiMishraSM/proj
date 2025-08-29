import 'package:get/get.dart';
import 'set_watermark_logic.dart';

class SetWatermarkBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SetWatermarkLogic());
  }
}