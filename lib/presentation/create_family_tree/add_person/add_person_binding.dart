import 'package:get/get.dart';
import 'add_person_logic.dart';

class AddPersonBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddPersonLogic());
  }
}
