import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/services/user_data_service.dart';
import 'package:nyota_user/presentation/create_family_tree/add_person/add_person_logic.dart';
import 'package:nyota_user/presentation/create_family_tree/create_tree_screen/create_tree_screen_logic.dart';
import 'package:nyota_user/presentation/create_family_tree/user/user_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../presentation/home_screen/category/categoryRepo.dart';
import '../../presentation/sign_up/sign_up_controller.dart';
import '../network/network_info.dart';
import '../services/version_service.dart';
import '../../data/apiClient/base_api.dart';
import 'pref_utils.dart';
import 'logger_service.dart';

class InitialBindings extends Bindings {
  @override
  void dependencies() {
    Connectivity connectivity = Connectivity();
    Get.put(PrefUtils());
    Get.put(SignUpController());
    Get.put(CategoryRepository());
    Get.put(NetworkInfo(connectivity));
    Get.put(NetworkApiServices());
    Get.put(LoggerService());
    Get.putAsync(() => SharedPreferences.getInstance());
    Get.putAsync(() => UserDataService().init());
    Get.lazyPut(() => AddPersonLogic());
    Get.lazyPut(() => CreateTreeLogic());
    Get.put(UserController());
    Get.put(VersionService());
  }
}