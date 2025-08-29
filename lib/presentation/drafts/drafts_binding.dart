import 'package:get/get.dart';
import 'package:nyota_user/presentation/drafts/drafts_controller.dart';

class DraftsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DraftsController>(() => DraftsController());
  }
}
