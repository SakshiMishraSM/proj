// lib/presentation/qr_code_display/qr_code_display_binding.dart
import 'package:get/get.dart';
import 'qr_code_display_logic.dart';

class QrCodeDisplayBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => QrCodeDisplayLogic());
  }
}