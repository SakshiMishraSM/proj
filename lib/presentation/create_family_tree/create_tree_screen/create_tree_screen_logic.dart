import 'package:get/get.dart';
import 'package:nyota_user/presentation/create_family_tree/add_person/add_person_binding.dart';
import 'package:nyota_user/presentation/create_family_tree/add_person/add_person_view.dart';
import 'package:nyota_user/routes/app_routes.dart';
import 'create_tree_screen_state.dart';

class CreateTreeLogic extends GetxController {
  final state = CreateTreeState();

  // Track where user came from
  final RxBool isFromProfileSettings = false.obs;

  void setFromProfileSettings(bool value) {
    isFromProfileSettings.value = value;
  }

  void handleBackNavigation() {
    if (isFromProfileSettings.value) {
      Get.offNamed(AppRoutes.ProfileSettings);
    } else {
      Get.offNamed(AppRoutes.Homescreen);
    }
  }

  void toggleFamilyTreeExpansion() {
    state.isFamilyTreeExpanded.value = !state.isFamilyTreeExpanded.value;
  }

  void toggleOfficeColleaguesExpansion() {
    state.isOfficeColleaguesExpanded.value =
        !state.isOfficeColleaguesExpanded.value;
  }

  void toggleFriendsExpansion() {
    state.isFriendsExpanded.value = !state.isFriendsExpanded.value;
  }

  void navigateToAddPerson() {
    Get.toNamed(AppRoutes.AddPerson);
  }

  void onOptionTapped(String route) {
    if (route == '/family-tree') {
      Get.toNamed(AppRoutes.AddPerson);
    } else {
      Get.toNamed(route);
    }
  }
}
