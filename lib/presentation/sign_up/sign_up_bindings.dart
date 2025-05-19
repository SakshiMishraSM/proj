// // lib/presentation/sign_up/sign_up_binding.dart
// import 'package:get/get.dart';
// import 'sign_up_controller.dart';
//
// class SignUpBinding extends Bindings {
//   @override
//   void dependencies() {
//     Get.put(SignupController());
//   }
// }

import 'package:get/get.dart';
import 'package:nyota_user/presentation/sign_up/SocialService.dart';
import 'package:nyota_user/presentation/sign_up/sign_up_controller.dart';

class SignUpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SocialLoginService());
    Get.lazyPut(() => SignUpController());
  }
}
