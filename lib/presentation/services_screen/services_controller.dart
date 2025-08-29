import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:nyota_user/presentation/home_screen/services/servicesModel.dart';
import 'package:nyota_user/presentation/home_screen/services/serviceRepo.dart';
import '../../../common_widgets/under_development_screen.dart';

class ServicesController extends GetxController {
  final ServiceRepository _serviceRepository = ServiceRepository();
  
  // Observable services list
  final RxList<Service> services = <Service>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadServices();
  }

  /// Load all services
  Future<void> loadServices() async {
    if (isLoading.value) return;
    
    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';
      
      final fetchedServices = await _serviceRepository.getServices();
      services.assignAll(fetchedServices);
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to load services. Please try again.';
      debugPrint('Error loading services: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh services list
  Future<void> refreshServices() async {
    await loadServices();
  }

  /// Handle service tap
  void onServiceTap(Service service) {
    debugPrint('Service tapped: ${service.name}');
    debugPrint('Service description: ${service.description}');

    // Reuse the same logic from HomeScreenController
    if (service.description == "Family Tree") {
      Get.toNamed('/create-tree');
    } else if (service.description == "QR Code Generator" && 
               service.name == "QR Code Generator") {
      Get.toNamed('/all-qr-codes');
    } else if (service.description == "invitees") {
      Get.toNamed('/invitees-list');
    } else {
      Get.to(() => ContactSupportScreen(
        title: service.name,
        fromBottomNav: false,
      ));
    }
  }
}