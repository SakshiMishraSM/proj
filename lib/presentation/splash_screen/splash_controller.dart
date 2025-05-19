import 'package:get/get.dart';
import 'package:nyota_user/core/app_constant.dart';

import 'package:nyota_user/core/utils/pref_utils.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    nav();
  }

  Future<void> nav() async {
    Future.delayed(const Duration(seconds: 3), () async {
      String token= PrefUtils.getString(AppConstants.accessToken);
      print(token);
      print(token.isEmpty);
      if (token.isEmpty) {
        Get.offAllNamed(AppRoutes.SignupScreen);
      } else {
        Get.offAllNamed(AppRoutes.Homescreen);
      }
    });
  }

  @override
  void dispose() {
    Get.find<SplashController>().dispose();
    super.dispose();
  }
}
