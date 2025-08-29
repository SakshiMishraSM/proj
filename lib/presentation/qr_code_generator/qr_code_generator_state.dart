import 'package:flutter/material.dart';
import 'package:get/get.dart';

class QrCodeGeneratorState {
  // Form Controllers
  final TextEditingController upiIdController = TextEditingController();
  final TextEditingController hostNameController = TextEditingController();
  final TextEditingController eventNameController = TextEditingController();
  final TextEditingController eventDateController = TextEditingController();
  final TextEditingController venueController = TextEditingController();
  final TextEditingController amountController = TextEditingController(); // Added amount controller


  // Form Key for validation
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Loading States
  final RxBool isLoading = false.obs;
  final RxBool isGenerating = false.obs;
  final RxBool isSharing = false.obs;

  // QR Code Data
  final RxString qrCodeUrl = ''.obs;
  final RxString qrCodeId = ''.obs;
  final RxDouble generationProgress = 0.0.obs;

  // Error States
  final RxString errorMessage = ''.obs;
  final RxBool hasError = false.obs;

  // Selected Date
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);

  // Animation Controllers (will be initialized in logic)
  late AnimationController fadeAnimationController;
  late AnimationController scaleAnimationController;

  QrCodeGeneratorState() {
    // Initialize with some default values if needed
    eventDateController.text = '';
  }

  // Dispose method to clean up controllers
  void dispose() {
    upiIdController.dispose();
    hostNameController.dispose();
    eventNameController.dispose();
    eventDateController.dispose();
    venueController.dispose();
    amountController.dispose(); // Dispose of the amount controller
  }

  // Method to reset form
  void resetForm() {
    upiIdController.clear();
    hostNameController.clear();
    eventNameController.clear();
    eventDateController.clear();
    venueController.clear();
    amountController.clear(); // Clear the amount controller
    selectedDate.value = null;
    qrCodeUrl.value = '';
    qrCodeId.value = '';
    errorMessage.value = '';
    hasError.value = false;
    generationProgress.value = 0.0;
  }

  // Method to check if form is valid
  bool get isFormValid {
    return upiIdController.text.isNotEmpty &&
        hostNameController.text.isNotEmpty &&
        eventNameController.text.isNotEmpty &&
        eventDateController.text.isNotEmpty &&
        venueController.text.isNotEmpty &&
        (amountController.text.isEmpty || double.tryParse(amountController.text) != null);

  }
}