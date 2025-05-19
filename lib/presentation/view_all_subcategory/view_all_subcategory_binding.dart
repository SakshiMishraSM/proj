import 'package:get/get.dart';
import 'view_all_subcategory_controller.dart';

class ViewAllSubCategoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ViewAllSubCategoryController>(
      () => ViewAllSubCategoryController(),
    );
  }
}
