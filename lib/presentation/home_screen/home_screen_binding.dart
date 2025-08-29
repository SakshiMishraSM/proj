import 'package:get/get.dart';
import 'package:nyota_user/presentation/home_screen/home_screen_controller.dart';

import 'category/categoryRepo.dart';

class HomeScreenBinding extends Bindings {
  @override
  void dependencies() {
    // Register CategoryRepository if not already registered
    if (!Get.isRegistered<CategoryRepository>()) {
      Get.put(CategoryRepository());
    }

    // Register HomeScreenController
    Get.put(HomeScreenController());
  }
}
