// lib/modules/tree_circle/tree_circle_binding.dart
import 'package:get/get.dart';
import 'tree_circle_logic.dart';

class TreeCircleBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TreeCircleLogic>(() => TreeCircleLogic());
  }
}
