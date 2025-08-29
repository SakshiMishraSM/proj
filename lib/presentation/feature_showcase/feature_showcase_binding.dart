import 'package:get/get.dart';
import 'feature_showcase_controller.dart';

class FeatureShowcaseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => FeatureShowcaseController());
  }
}