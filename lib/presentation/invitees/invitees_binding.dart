import 'package:get/get.dart';
import 'invitees_controller.dart';

class InviteesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InviteesController>(() => InviteesController());
  }
}
