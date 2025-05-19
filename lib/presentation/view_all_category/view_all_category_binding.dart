import 'package:get/get.dart';

import '../../data/apiClient/base_api.dart';
import 'TemplateApiService.dart';
import 'view_all_category_logic.dart';

class View_all_categoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TemplateService>(() => TemplateService(Get.find<NetworkApiServices>()));
    Get.lazyPut<View_all_categoryLogic>(() => View_all_categoryLogic());
  }
}
