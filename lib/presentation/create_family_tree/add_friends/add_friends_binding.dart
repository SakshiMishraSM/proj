import 'package:get/get.dart';
import 'package:nyota_user/presentation/create_family_tree/add_friends/add_friends_logic.dart';

class AddFriendsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddFriendsLogic());
  }
}
