import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:http/http.dart' as http;
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../../core/services/analytics_service.dart';
import '../../core/analytics_constants.dart';
import 'qr_code_display_state.dart';

class QrCodeDisplayLogic extends GetxController {
  final QrCodeDisplayState state = QrCodeDisplayState();

  @override
  void onInit() {
    super.onInit();
    _initializeFromArguments();
  }

  @override
  void onClose() {
    state.dispose();
    super.onClose();
  }

  /// Initialize state from navigation arguments
  void _initializeFromArguments() {
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      state.qrCodeUrl.value = args['qrCodeUrl'] ?? '';
      state.eventName.value = args['eventName'] ?? '';
      state.hostName.value = args['hostName'] ?? '';
      state.eventDate.value = args['eventDate'] ?? '';
      state.venue.value = args['venue'] ?? '';
      state.upiId.value = args['upiId'] ?? '';
      state.amount.value = args['amount'] ?? '';
      state.venue_map_link.value = args['venue_map_link'] ?? '';
    }
  }

  /// Downloads QR code image to device gallery
  Future<void> downloadQrCode() async {
    if (state.qrCodeUrl.value.isEmpty) {
      _showErrorSnackbar('QR Code URL is empty');
      return;
    }

    try {
      state.isSharing.value = true;

      // Show loading indicator
      Get.dialog(
        _buildLoadingDialog('Downloading QR Code...'),
        barrierDismissible: false,
      );

      // Request storage permission
      await _requestStoragePermission();

      // Download image
      final response = await http.get(
        Uri.parse(state.qrCodeUrl.value),
        headers: {'User-Agent': 'Mozilla/5.0'},
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final fileName = "QR_${state.eventName.value.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}";

        final result = await ImageGallerySaverPlus.saveImage(
          response.bodyBytes,
          quality: 100,
          name: fileName,
        );

        Get.back(); // Close loading dialog

        if (result['isSuccess']) {
          // HapticFeedback.notificationFeedback(HapticFeedbackType.success);
          _showSuccessSnackbar(
            'QR Code saved to gallery successfully!',
            'You can find it in your device gallery',
          );
          
          // Track QR code download analytics
          AnalyticsService.to.trackQrCodeAction(
            AnalyticsConstants.actionDownload,
            _getQrCodeType(),
          );
          
          // Track additional QR code download details
          AnalyticsService.to.trackScreenView('qr_code_downloaded', parameters: {
            'event_name': state.eventName.value,
            'has_event_details': state.eventName.value.isNotEmpty,
            'qr_type': _getQrCodeType(),
            'source': 'qr_code_display',
          });
        } else {
          throw Exception('Failed to save image to gallery');
        }
      } else {
        throw Exception('Failed to download QR code: ${response.statusCode}');
      }
    } catch (e) {
      Get.back(); // Close loading dialog
      // HapticFeedback.notificationFeedback(HapticFeedbackType.error);
      _showErrorSnackbar('Failed to download QR code: ${e.toString()}');
    } finally {
      state.isSharing.value = false;
    }
  }

  /// Shares QR code as image
  Future<void> shareAsImage() async {
    if (state.qrCodeUrl.value.isEmpty) {
      _showErrorSnackbar('QR Code URL is empty');
      return;
    }

    try {
      state.isSharing.value = true;

      // Show loading indicator
      // Get.dialog(
      //   _buildLoadingDialog('Preparing image for sharing...'),
      //   barrierDismissible: false,
      // );

      // Download image
      final response = await http.get(
        Uri.parse(state.qrCodeUrl.value),
        headers: {'User-Agent': 'Mozilla/5.0'},
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        // Save to temporary file
        final tempDir = await getTemporaryDirectory();
        final fileName = 'qr_code_${state.eventName.value.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File('${tempDir.path}/$fileName');
        await file.writeAsBytes(response.bodyBytes);

        Get.back(); // Close loading dialog

        // Create share text
        final shareText = _createShareText();

        // Share the file
        await Share.shareXFiles(
          [XFile(file.path)],
          text: shareText,
          subject: 'QR Code for ${state.eventName.value}',
        );

        // Track QR code share analytics
        AnalyticsService.to.trackQrCodeAction(
          AnalyticsConstants.actionShare,
          _getQrCodeType(),
        );
        
        // Track additional QR code share details
        AnalyticsService.to.trackScreenView('qr_code_shared', parameters: {
          'event_name': state.eventName.value,
          'has_event_details': state.eventName.value.isNotEmpty,
          'share_format': 'image',
          'qr_type': _getQrCodeType(),
          'source': 'qr_code_display',
        });

        HapticFeedback.selectionClick();
      } else {
        throw Exception('Failed to download QR code: ${response.statusCode}');
      }
    } catch (e) {
      Get.back(); // Close loading dialog
      // HapticFeedback.notificationFeedback(HapticFeedbackType.error);
      _showErrorSnackbar('Failed to share QR code: ${e.toString()}');
    } finally {
      state.isSharing.value = false;
    }
  }

  /// Shares QR code as PDF
  Future<void> shareAsPdf() async {
    if (state.qrCodeUrl.value.isEmpty) {
      _showErrorSnackbar('QR Code URL is empty');
      return;
    }

    try {
      state.isSharing.value = true;

      // Show loading indicator
      Get.dialog(
        _buildLoadingDialog('Generating PDF...'),
        barrierDismissible: false,
      );

      // Download QR code image
      final response = await http.get(
        Uri.parse(state.qrCodeUrl.value),
        headers: {'User-Agent': 'Mozilla/5.0'},
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('Failed to download QR code: ${response.statusCode}');
      }

      final imageBytes = response.bodyBytes;

      // Create PDF document
      final pdf = pw.Document();

      // Add page with QR code and event details
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // Header
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.blue50,
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      pw.Text(
                        'Event QR Code',
                        style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue800,
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        state.eventName.value,
                        style: pw.TextStyle(
                          fontSize: 18,
                          color: PdfColors.blue700,
                        ),
                        textAlign: pw.TextAlign.center,
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 40),

                // QR Code Image
                pw.Container(
                  width: 280,
                  height: 280,
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400, width: 2),
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Center(
                    child: pw.Image(
                      pw.MemoryImage(imageBytes),
                      fit: pw.BoxFit.contain,
                    ),
                  ),
                ),
                pw.SizedBox(height: 30),

                // Scan Instructions
                pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.green50,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Text(
                    'Scan this QR code with any UPI app to make payment',
                    style: pw.TextStyle(
                      fontSize: 14,
                      color: PdfColors.green800,
                      fontWeight: pw.FontWeight.bold,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                ),
                pw.SizedBox(height: 30),

                // Event Details Section
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Event Details',
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey800,
                        ),
                      ),
                      pw.SizedBox(height: 16),
                      _buildPdfDetailRow('Event Name', state.eventName.value),
                      _buildPdfDetailRow('Host', state.hostName.value),
                      _buildPdfDetailRow('Date', state.eventDate.value),
                      _buildPdfDetailRow('Venue', state.venue.value),
                      _buildPdfDetailRow('UPI ID', state.upiId.value),
                      if (state.amount.value.isNotEmpty)
                        _buildPdfDetailRow('Amount', '₹${state.amount.value}'),
                    ],
                  ),
                ),
                pw.Spacer(),

                // Footer
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(vertical: 16),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      top: pw.BorderSide(color: PdfColors.grey300),
                    ),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'Generated on ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}',
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey600,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Keep this QR code safe and share only with trusted parties',
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: PdfColors.grey500,
                        ),
                        textAlign: pw.TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );

      // Save PDF to temporary file
      final tempDir = await getTemporaryDirectory();
      final fileName = 'qr_code_${state.eventName.value.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final pdfFile = File('${tempDir.path}/$fileName');
      await pdfFile.writeAsBytes(await pdf.save());

      Get.back(); // Close loading dialog

      // Share the PDF
      await Share.shareXFiles(
        [XFile(pdfFile.path)],
        text: 'QR Code PDF for ${state.eventName.value}',
        subject: 'Event QR Code - ${state.eventName.value}',
      );

      // Track QR code PDF share analytics
      AnalyticsService.to.trackQrCodeAction(
        AnalyticsConstants.actionShare,
        _getQrCodeType(),
      );
      
      // Track additional QR code PDF share details
      AnalyticsService.to.trackScreenView('qr_code_shared', parameters: {
        'event_name': state.eventName.value,
        'has_event_details': state.eventName.value.isNotEmpty,
        'share_format': 'pdf',
        'qr_type': _getQrCodeType(),
        'source': 'qr_code_display',
      });

      HapticFeedback.selectionClick();
    } catch (e) {
      Get.back(); // Close loading dialog
      // HapticFeedback.notificationFeedback(HapticFeedbackType.error);
      _showErrorSnackbar('Failed to generate PDF: ${e.toString()}');
    } finally {
      state.isSharing.value = false;
    }
  }

  /// Copies QR code link to clipboard
  Future<void> copyQrCodeLink() async {
    if (state.qrCodeUrl.value.isEmpty) {
      _showErrorSnackbar('QR Code URL is empty');
      return;
    }

    try {
      await Clipboard.setData(ClipboardData(text: state.qrCodeUrl.value));
      HapticFeedback.selectionClick();
      _showSuccessSnackbar(
        'Link copied!',
        'QR code link has been copied to clipboard',
      );
    } catch (e) {
      _showErrorSnackbar('Failed to copy link: ${e.toString()}');
    }
  }

  /// Helper method to build PDF detail row
  pw.Widget _buildPdfDetailRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 6),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 100,
            child: pw.Text(
              '$label:',
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 12,
                color: PdfColors.grey700,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: const pw.TextStyle(
                fontSize: 12,
                color: PdfColors.grey800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Creates share text for social sharing
  String _createShareText() {
    //print all values
    debugPrint('Event Name: ${state.eventName.value}');
    debugPrint('Host Name: ${state.hostName.value}');
    debugPrint('Event Date: ${state.eventDate.value}');
    debugPrint('Venue: ${state.venue.value}');
    debugPrint('UPI ID: ${state.upiId.value}');
    debugPrint('Amount: ${state.amount.value}');
    debugPrint('QR Code URL: ${state.qrCodeUrl.value}');
    debugPrint('Venue Map Link: ${state.venue_map_link.value}');
    debugPrint('QR Code ID: ${state.qrCodeId.value}');


    final buffer = StringBuffer();
    buffer.writeln('🎉 ${state.eventName.value}');
    buffer.writeln('');
    // buffer.writeln('🗓 Event Details:');
    buffer.writeln('👤 Host: ${state.hostName.value}');
    buffer.writeln('🗓️ Date: ${state.eventDate.value}');
    buffer.writeln('📍 Venue: ${state.venue.value}');
    buffer.writeln('🔗 QR Code ID: ${state.venue_map_link.value}');
    if (state.amount.value.isNotEmpty) {
      buffer.writeln('💰 Amount: ₹${state.amount.value}');
    }
    buffer.writeln('');
    buffer.writeln('💳 UPI ID: ${state.upiId.value}');
    buffer.writeln('');
    buffer.writeln('Scan the QR code with any UPI app to make payment!');

    return buffer.toString();
  }

  /// Requests storage permission
  Future<void> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;

      if (androidInfo.version.sdkInt >= 33) {
        // For Android 13+ (API level 33+), request photos permission
        final status = await Permission.photos.request();
        if (!status.isGranted) {
          throw Exception('Photos permission denied');
        }
      } else {
        // For older Android versions, request storage permission
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          throw Exception('Storage permission denied');
        }
      }
    }
  }

  /// Builds loading dialog
  Widget _buildLoadingDialog(String message) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                fontFamily: 'Quicksand',
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Shows success snackbar
  void _showSuccessSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
      shouldIconPulse: false,
    );
  }

  /// Shows error snackbar
  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.error_outline_rounded, color: Colors.white),
      shouldIconPulse: false,
    );
  }

  /// Helper method to determine QR code type for analytics
  String _getQrCodeType() {
    // Determine the type based on available data
    if (state.upiId.value.isNotEmpty && state.amount.value.isNotEmpty) {
      return AnalyticsConstants.qrTypeUrl; // Use URL type for payment QR codes
    } else if (state.eventName.value.isNotEmpty) {
      return AnalyticsConstants.qrTypeLocation; // Use location type for event QR codes
    } else {
      return AnalyticsConstants.qrTypeContact;
    }
  }
}