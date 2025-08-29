import 'package:get/get.dart';

import 'refer_and_earn_logic.dart';

class Refer_and_earn_referBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ReferEarnController());
  }
}