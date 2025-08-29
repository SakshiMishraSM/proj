// lib/presentation/qr_code_display/qr_code_display_state.dart
import 'package:get/get.dart';

class QrCodeDisplayState {
  // QR Code Data
  final RxString qrCodeUrl = ''.obs;
  final RxString qrCodeId = ''.obs;

  // Event Information
  final RxString eventName = ''.obs;
  final RxString hostName = ''.obs;
  final RxString eventDate = ''.obs;
  final RxString venue_map_link = ''.obs;
  final RxString venue = ''.obs;
  final RxString upiId = ''.obs;
  final RxString amount = ''.obs;

  // Loading States
  final RxBool isLoading = false.obs;
  final RxBool isSharing = false.obs;
  final RxBool isDownloading = false.obs;
  final RxBool isGeneratingPdf = false.obs;

  // Error States
  final RxString errorMessage = ''.obs;
  final RxBool hasError = false.obs;

  // UI States
  final RxBool showDetails = true.obs;
  final RxBool isImageLoaded = false.obs;

  // Progress States
  final RxDouble downloadProgress = 0.0.obs;
  final RxDouble shareProgress = 0.0.obs;

  QrCodeDisplayState();

  /// Dispose method to clean up resources
  void dispose() {
    // Reset all values
    qrCodeUrl.value = '';
    qrCodeId.value = '';
    eventName.value = '';
    hostName.value = '';
    eventDate.value = '';
    venue_map_link.value = '';
    venue.value = '';
    upiId.value = '';
    amount.value = '';
    errorMessage.value = '';
    hasError.value = false;
    isLoading.value = false;
    isSharing.value = false;
    isDownloading.value = false;
    isGeneratingPdf.value = false;
    showDetails.value = true;
    isImageLoaded.value = false;
    downloadProgress.value = 0.0;
    shareProgress.value = 0.0;
  }

  /// Method to update QR code data
  void updateQrCodeData({
    required String qrCodeUrl,
    required String eventName,
    required String hostName,
    required String eventDate,
    required String venue,
    required String upiId,
    String? amount,
    String? qrCodeId,
  }) {
    this.qrCodeUrl.value = qrCodeUrl;
    this.eventName.value = eventName;
    this.hostName.value = hostName;
    this.eventDate.value = eventDate;
    this.venue.value = venue;
    this.upiId.value = upiId;
    this.amount.value = amount ?? '';
    this.qrCodeId.value = qrCodeId ?? '';
  }

  /// Method to check if all required data is available
  bool get hasValidData {
    return qrCodeUrl.value.isNotEmpty &&
        eventName.value.isNotEmpty &&
        hostName.value.isNotEmpty &&
        eventDate.value.isNotEmpty &&
        venue.value.isNotEmpty &&
        venue_map_link.value.isNotEmpty &&
        upiId.value.isNotEmpty;
  }

  /// Method to get formatted event details
  Map<String, String> get eventDetails {
    final details = <String, String>{
      'Event': eventName.value,
      'Host': hostName.value,
      'Date': eventDate.value,
      'Venue': venue.value,
      'Venue Map Link': venue_map_link.value,
      'UPI ID': upiId.value,
    };

    if (amount.value.isNotEmpty) {
      details['Amount'] = '₹${amount.value}';
    }

    return details;
  }


  /// Method to reset error states
  void clearError() {
    hasError.value = false;
    errorMessage.value = '';
  }

  /// Method to set error state
  void setError(String message) {
    hasError.value = true;
    errorMessage.value = message;
  }

  /// Method to toggle details visibility
  void toggleDetails() {
    showDetails.value = !showDetails.value;
  }

  /// Method to set image loaded state
  void setImageLoaded(bool loaded) {
    isImageLoaded.value = loaded;
  }

  /// Method to update download progress
  void updateDownloadProgress(double progress) {
    downloadProgress.value = progress.clamp(0.0, 1.0);
  }

  /// Method to update share progress
  void updateShareProgress(double progress) {
    shareProgress.value = progress.clamp(0.0, 1.0);
  }

  /// Method to reset progress states
  void resetProgress() {
    downloadProgress.value = 0.0;
    shareProgress.value = 0.0;
  }
}