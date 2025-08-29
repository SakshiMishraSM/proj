import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:http/http.dart' as http;
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/app_constant.dart';
import '../../core/services/analytics_service.dart';
import '../../core/analytics_constants.dart';
import '../../core/utils/pref_utils.dart';
import '../../data/apiClient/app_url.dart';
import '../../data/apiClient/base_api.dart';
import 'qrCodeModels.dart';
import 'qr_code_generator_state.dart';

class QrCodeGeneratorLogic extends GetxController with GetTickerProviderStateMixin {
  final QrCodeGeneratorState state = QrCodeGeneratorState();
  final NetworkApiServices _apiServices = NetworkApiServices();

  @override
  void onInit() {
    super.onInit();
    // If in edit mode, populate the form with existing data
    if (isEditMode) {
      _populateFormWithExistingData();
    }
    state.fadeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    state.scaleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Fetch location for venue
    if(!isEditMode) {
      // Only fetch location if not in edit mode
    fetchAndSetVenueFromLocation();
    }
  }

  @override
  void onClose() {
    state.dispose();
    state.fadeAnimationController.dispose();
    state.scaleAnimationController.dispose();
    super.onClose();
  }


  // In QrCodeGeneratorLogic class

  bool get isEditMode => Get.arguments?['isEditMode'] ?? false;
  int? get qrCodeId => Get.arguments?['id'];

  void _populateFormWithExistingData() {
    state.upiIdController.text = Get.arguments?['upiId'] ?? '';
    state.hostNameController.text = Get.arguments?['hostName'] ?? '';
    state.eventNameController.text = Get.arguments?['eventName'] ?? '';
    state.eventDateController.text = Get.arguments?['eventDate'] ?? '';
    state.venueController.text = Get.arguments?['venue'] ?? '';
    state.amountController.text = Get.arguments?['amount'] ?? '';

    // Parse the date if available
    try {
      if (Get.arguments?['eventDate'] != null) {
        state.selectedDate.value = DateTime.parse(Get.arguments['eventDate']);
      }
    } catch (e) {
      debugPrint('Error parsing date: $e');
    }
  }

  /// Generates or updates QR code by calling API
  Future<void> generateQrCode() async {
    // Validate form first
    if (!state.formKey.currentState!.validate()) {
      return;
    }

    try {
      state.isGenerating.value = true;
      state.hasError.value = false;
      state.errorMessage.value = '';

      // Animate progress
      _animateProgress();
      
      // Track QR code generation attempt
      AnalyticsService.to.trackQrCodeGeneration(
        AnalyticsConstants.qrTypeContact, // UPI QR for events
        properties: {
          'is_edit_mode': isEditMode,
          'has_amount': state.amountController.text.trim().isNotEmpty,
        },
      );

      // Get auth token
      final token = PrefUtils.getString(AppConstants.accessToken, '');
      if (token.isEmpty) {
        throw Exception('Authentication token not found. Please login again.');
      }

      // Prepare request data
      final request = QrCodeRequest(
        upiId: state.upiIdController.text.trim(),
        hostName: state.hostNameController.text.trim(),
        eventName: state.eventNameController.text.trim(),
        eventDate: state.eventDateController.text.trim(),
        venue: state.venueController.text.trim(),
        amount: state.amountController.text.trim().isNotEmpty
            ? double.tryParse(state.amountController.text.trim())
            : null,
      );

      dynamic response;

      if (isEditMode && qrCodeId != null) {
        // Update existing QR code
        response = await _apiServices.patchApi(
          request.toJson(),
          '${AppUrl.baseUrl}/masters/upi-qr/$qrCodeId',
          token,
        );
      } else {
        // Create new QR code
        response = await _apiServices.postApi(
          request.toJson(),
          '${AppUrl.baseUrl}/masters/upi-qr',
          token,
        );
      }

      if (response != null) {
        final qrResponse = QrCodeResponse.fromJson(response);

        // Navigate to QR Display Screen with data
        Get.toNamed('/qr-display', arguments: {
          'qrCodeUrl': qrResponse.qrCode,
          'eventName': state.eventNameController.text.trim(),
          'hostName': state.hostNameController.text.trim(),
          'eventDate': state.eventDateController.text.trim(),
          'venue': state.venueController.text.trim(),
          'upiId': state.upiIdController.text.trim(),
          'amount': state.amountController.text.trim(),
          'qrCodeId': qrResponse.user,
        });

        // Show success message
        Get.snackbar(
          'Success',
          isEditMode ? 'QR Code updated successfully!' : 'QR Code generated successfully!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.withValues(alpha: 0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          borderRadius: 8,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
      }
    } catch (e) {
      state.hasError.value = true;
      state.errorMessage.value = e.toString();
      
      // Track QR code generation error
      AnalyticsService.to.trackError(
        AnalyticsConstants.errorTypeApi,
        'QR code ${isEditMode ? 'update' : 'generation'} failed: $e',
        context: 'generateQrCode',
      );
      
      Get.snackbar(
        'Error',
        'Failed to ${isEditMode ? 'update' : 'generate'} QR code: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
        icon: const Icon(Icons.error_outline, color: Colors.white),
      );
    } finally {
      state.isGenerating.value = false;
      state.generationProgress.value = 1.0;
    }
  }

// Update the resetForm method to handle edit mode
  void resetForm() {
    if (isEditMode) {
      // In edit mode, reset to the original values
      _populateFormWithExistingData();
    } else {
      // In create mode, clear all fields
      state.resetForm();
    }
    state.fadeAnimationController.reset();
    state.scaleAnimationController.reset();
  }


  /// Selects date from date picker
  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: state.selectedDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFF8C74EB),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != state.selectedDate.value) {
      state.selectedDate.value = picked;
      // Format date as YYYY-MM-DD for API
      state.eventDateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  /// Validates UPI ID format
  String? validateUpiId(String? value) {
    if (value == null || value.isEmpty) {
      return 'UPI ID is required';
    }
    // Basic UPI ID validation pattern
    final upiPattern = RegExp(r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9]+$');
    if (!upiPattern.hasMatch(value)) {
      return 'Please enter a valid UPI ID (e.g., name@upi)';
    }
    return null;
  }

  /// Validates required fields
  String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Generates QR code by calling API
// Update your existing QrCodeGeneratorLogic file
// Replace the generateQrCode method with this updated version:

  /// Generates QR code by calling API
  // Future<void> generateQrCode() async {
  //   // Validate form first
  //   if (!state.formKey.currentState!.validate()) {
  //     return;
  //   }
  //
  //   try {
  //     state.isGenerating.value = true;
  //     state.hasError.value = false;
  //     state.errorMessage.value = '';
  //
  //     // Animate progress
  //     _animateProgress();
  //
  //     // Get auth token
  //     final token = PrefUtils.getString(AppConstants.accessToken, '');
  //     if (token.isEmpty) {
  //       throw Exception('Authentication token not found. Please login again.');
  //     }
  //
  //     // Prepare request data
  //     final request = QrCodeRequest(
  //       upiId: state.upiIdController.text.trim(),
  //       hostName: state.hostNameController.text.trim(),
  //       eventName: state.eventNameController.text.trim(),
  //       eventDate: state.eventDateController.text.trim(),
  //       venue: state.venueController.text.trim(),
  //       amount: state.amountController.text.trim().isNotEmpty
  //           ? double.tryParse(state.amountController.text.trim())
  //           : null,
  //     );
  //
  //     // Make API call
  //     final response = await _apiServices.postApi(
  //       request.toJson(),
  //       '${AppUrl.baseUrl}/masters/upi-qr',
  //       token,
  //     );
  //
  //     if (response != null) {
  //       final qrResponse = QrCodeResponse.fromJson(response);
  //
  //       // Navigate to QR Display Screen with data
  //       Get.toNamed('/qr-display', arguments: {
  //         'qrCodeUrl': qrResponse.qrCode,
  //         'eventName': state.eventNameController.text.trim(),
  //         'hostName': state.hostNameController.text.trim(),
  //         'eventDate': state.eventDateController.text.trim(),
  //         'venue': state.venueController.text.trim(),
  //         'upiId': state.upiIdController.text.trim(),
  //         'amount': state.amountController.text.trim(),
  //         'qrCodeId': qrResponse.user,
  //       });
  //
  //       // Show success message
  //       Get.snackbar(
  //         'Success',
  //         'QR Code generated successfully!',
  //         snackPosition: SnackPosition.TOP,
  //         backgroundColor: Colors.green.withValues(alpha: 0.9),
  //         colorText: Colors.white,
  //         duration: const Duration(seconds: 2),
  //         margin: const EdgeInsets.all(16),
  //         borderRadius: 8,
  //         icon: const Icon(Icons.check_circle, color: Colors.white),
  //       );
  //     }
  //   } catch (e) {
  //     state.hasError.value = true;
  //     state.errorMessage.value = e.toString();
  //     Get.snackbar(
  //       'Error',
  //       'Failed to generate QR code: ${e.toString()}',
  //       snackPosition: SnackPosition.TOP,
  //       backgroundColor: Colors.red.withValues(alpha: 0.9),
  //       colorText: Colors.white,
  //       duration: const Duration(seconds: 4),
  //       margin: const EdgeInsets.all(16),
  //       borderRadius: 8,
  //       icon: const Icon(Icons.error_outline, color: Colors.white),
  //     );
  //   } finally {
  //     state.isGenerating.value = false;
  //     state.generationProgress.value = 1.0;
  //   }
  // }
  /// Animates the progress indicator
  void _animateProgress() {
    state.generationProgress.value = 0.0;
    // Simulate progress
    Future.delayed(const Duration(milliseconds: 100), () {
      state.generationProgress.value = 0.3;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      state.generationProgress.value = 0.6;
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      state.generationProgress.value = 0.8;
    });
  }


  Future<void> fetchAndSetVenueFromLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar(
          'Location Services Disabled',
          'Please enable location services to autofill the venue or enter it manually.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // Check and request permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.snackbar(
            'Permission Denied',
            'Location permission is needed to autofill the venue. You can still enter it manually.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          'Permission Permanently Denied',
          'Please enable location access from Settings to use this feature, or enter the venue manually.',
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 6),
        );
        return;
      }

      // Fetch current location
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Convert to address
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        final addressParts = [
          place.street,
          place.subLocality,
          place.locality,
          place.administrativeArea,
          place.country,
          place.postalCode
        ].where((e) => e != null && e.isNotEmpty).toList();

        final address = addressParts.join(', ');
        state.venueController.text = address;
      }
    } catch (e) {
      debugPrint('Error fetching location: $e');
      Get.snackbar(
        'Error',
        'Unable to fetch location. Please enter the venue manually.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Downloads QR code image
  Future<void> downloadQrCode() async {
    if (state.qrCodeUrl.value.isEmpty) return;

    try {
      state.isSharing.value = true;
      
      // Track QR code download attempt
      AnalyticsService.to.trackQrCodeAction(AnalyticsConstants.actionSave, AnalyticsConstants.qrTypeContact);

      // Request storage permission
      final status = await Permission.storage.request();
      if (!status.isGranted && !await Permission.photos.request().isGranted) {
        throw Exception('Storage permission denied');
      }

      // Download image
      final response = await http.get(Uri.parse(state.qrCodeUrl.value));
      if (response.statusCode == 200) {
        final result = await ImageGallerySaverPlus.saveImage(
          response.bodyBytes,
          quality: 100,
          name: "QR_${state.eventNameController.text}_${DateTime.now().millisecondsSinceEpoch}",
        );

        if (result['isSuccess']) {
          Get.snackbar(
            'Success',
            'QR Code saved to gallery',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green.withValues(alpha: 0.9),
            colorText: Colors.white,
            icon: const Icon(Icons.download_done, color: Colors.white),
          );
        }
      }
    } catch (e) {
      // Track download error
      AnalyticsService.to.trackError(
        AnalyticsConstants.errorTypeUnknown,
        'QR code download failed: $e',
        context: 'downloadQrCode',
      );
      
      Get.snackbar(
        'Error',
        'Failed to download QR code: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    } finally {
      state.isSharing.value = false;
    }
  }

  /// Shares QR code as image
  Future<void> shareAsImage() async {
    if (state.qrCodeUrl.value.isEmpty) return;

    try {
      state.isSharing.value = true;
      
      // Track QR code image sharing
      AnalyticsService.to.trackQrCodeAction(AnalyticsConstants.actionShare, AnalyticsConstants.qrTypeContact);

      // Download image
      final response = await http.get(Uri.parse(state.qrCodeUrl.value));
      if (response.statusCode == 200) {
        // Save to temporary file
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/qr_code_${DateTime.now().millisecondsSinceEpoch}.png');
        await file.writeAsBytes(response.bodyBytes);

        // Share the file
        await Share.shareXFiles(
          [XFile(file.path)],
          text: 'QR Code for ${state.eventNameController.text}\n'
              'Host: ${state.hostNameController.text}\n'
              'Date: ${state.eventDateController.text}\n'
              'Venue: ${state.venueController.text}',
        );
      }
    } catch (e) {
      // Track share error
      AnalyticsService.to.trackError(
        AnalyticsConstants.errorTypeUnknown,
        'QR code image sharing failed: $e',
        context: 'shareAsImage',
      );
      
      Get.snackbar(
        'Error',
        'Failed to share QR code: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    } finally {
      state.isSharing.value = false;
    }
  }




  /// Shares QR code as PDF
  Future<void> shareAsPdf() async {
    if (state.qrCodeUrl.value.isEmpty) return;

    try {
      state.isSharing.value = true;
      
      // Track QR code PDF sharing
      AnalyticsService.to.trackQrCodeAction('share_pdf', AnalyticsConstants.qrTypeContact);

      // Download QR code image
      final response = await http.get(Uri.parse(state.qrCodeUrl.value));
      if (response.statusCode != 200) throw Exception('Failed to download QR code');

      final imageBytes = response.bodyBytes;

      // Create PDF document
      final pdf = pw.Document();

      // Add page with QR code and event details
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.SizedBox(height: 40),
                // Title
                pw.Text(
                  'Event QR Code',
                  style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 30),
                // QR Code Image
                pw.Container(
                  width: 250,
                  height: 250,
                  child: pw.Image(
                    pw.MemoryImage(imageBytes),
                    fit: pw.BoxFit.contain,
                  ),
                ),
                pw.SizedBox(height: 40),
                // Event Details
                pw.Container(
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      _buildPdfDetailRow('Event', state.eventNameController.text),
                      _buildPdfDetailRow('Host', state.hostNameController.text),
                      _buildPdfDetailRow('Date', state.eventDateController.text),
                      _buildPdfDetailRow('Venue', state.venueController.text),
                      _buildPdfDetailRow('UPI ID', state.upiIdController.text),
                    ],
                  ),
                ),
                pw.Spacer(),
                // Footer
                pw.Text(
                  'Generated on ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey600,
                  ),
                ),
                pw.SizedBox(height: 20),
              ],
            );
          },
        ),
      );

      // Save PDF to temporary file
      final tempDir = await getTemporaryDirectory();
      final pdfFile = File('${tempDir.path}/qr_code_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await pdfFile.writeAsBytes(await pdf.save());

      // Share the PDF
      await Share.shareXFiles(
        [XFile(pdfFile.path)],
        text: 'QR Code for ${state.eventNameController.text}',
      );
    } catch (e) {
      // Track PDF share error
      AnalyticsService.to.trackError(
        AnalyticsConstants.errorTypeUnknown,
        'QR code PDF sharing failed: $e',
        context: 'shareAsPdf',
      );
      
      Get.snackbar(
        'Error',
        'Failed to generate PDF: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    } finally {
      state.isSharing.value = false;
    }
  }

  /// Helper method to build PDF detail row
  pw.Widget _buildPdfDetailRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 80,
            child: pw.Text(
              '$label:',
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: const pw.TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  /// Resets the form and QR code
  // void resetForm() {
  //   state.resetForm();
  //   state.fadeAnimationController.reset();
  //   state.scaleAnimationController.reset();
  // }
}