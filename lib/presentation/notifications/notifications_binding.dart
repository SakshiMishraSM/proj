import 'package:get/get.dart';
import 'notifications_controller.dart';
import '../../data/repositories/notifications_repository.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationsRepository>(() => NotificationsRepository());
    Get.lazyPut<NotificationsController>(() => NotificationsController());
  }
}