// lib/presentation/searching/searching_binding.dart

import 'package:get/get.dart';
import 'searching_logic.dart';
import 'service.dart';

class SearchingBinding extends Bindings {
  @override
  void dependencies() {
    // Register search service
    Get.lazyPut(() => SearchService());

    // Register SearchingLogic
    Get.lazyPut(() => SearchingLogic());
  }
}