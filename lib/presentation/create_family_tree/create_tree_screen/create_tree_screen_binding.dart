import 'package:get/get.dart';
import 'package:nyota_user/presentation/create_family_tree/add_person/add_person_logic.dart';
import 'create_tree_screen_logic.dart';

class CreateTreeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CreateTreeLogic());
    Get.lazyPut(() => AddPersonLogic()); // Add this line
  }
}
