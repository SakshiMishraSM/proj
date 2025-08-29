import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../core/theme/theme_helper.dart';
import '../../core/utils/size_utils.dart';
import 'qr_code_generator_logic.dart';
import 'qr_code_generator_state.dart';

class QrCodeGeneratorPage extends StatefulWidget {
  const QrCodeGeneratorPage({super.key});

  @override
  State<QrCodeGeneratorPage> createState() => _QrCodeGeneratorPageState();
}

class _QrCodeGeneratorPageState extends State<QrCodeGeneratorPage>
    with TickerProviderStateMixin {
  final QrCodeGeneratorLogic logic = Get.put(QrCodeGeneratorLogic());
  final QrCodeGeneratorState state = Get.find<QrCodeGeneratorLogic>().state;
  final themeHelper = ThemeHelper();

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    // Initialize slide animation for form fields
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    _slideController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.all(16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Section
                _buildHeaderSection(),
                SizedBox(height: 24.v),

                // Form Section
                SlideTransition(
                  position: _slideAnimation,
                  child: _buildFormSection(),
                ),

                SizedBox(height: 24.v),

                // Generation Status (if needed)
                Obx(() => state.isGenerating.value
                    ? _buildGenerationStatus()
                    : const SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ),
    );
  }




// Add this method to show generation status
  Widget _buildGenerationStatus() {
    return Container(
      padding: EdgeInsets.all(20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.h),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          CircularProgressIndicator(
            color: themeHelper.primaryColor,
            strokeWidth: 3,
          ),
          SizedBox(height: 16.v),
          Text(
            'Generating QR Code...',
            style: TextStyle(
              fontSize: 16.fSize,
              fontFamily: 'Quicksand',
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 8.v),
          Text(
            'Please wait while we create your QR code',
            style: TextStyle(
              fontSize: 14.fSize,
              fontFamily: 'Quicksand',
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the app bar with gradient background
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'QR Code Generator',
        style: TextStyle(
          fontFamily: 'Quicksand',
          fontSize: 20.fSize,
          fontWeight: FontWeight.w700,
        ),
      ),
      centerTitle: true,
      flexibleSpace: Container(
        decoration: themeHelper.appBarGradient,
      ),
      // leading: IconButton(
      //   icon: const Icon(Icons.arrow_back_ios_new_rounded),
      //   onPressed: () => Get.back(),
      // ),
      actions: [
        // Reset button
        Obx(() => state.qrCodeUrl.value.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.refresh_rounded),
                onPressed: logic.resetForm,
                tooltip: 'Reset Form',
              )
            : const SizedBox.shrink()),
      ],
    );
  }

  /// Builds the header section with description
  Widget _buildHeaderSection() {
    return Container(
      padding: EdgeInsets.all(16.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            themeHelper.gradientStartColor.withValues(alpha: 0.3),
            themeHelper.primaryColor.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.h),
        boxShadow: [
          BoxShadow(
            color: themeHelper.primaryColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.qr_code_2_rounded,
            size: 48.adaptSize,
            color: themeHelper.primaryColor,
          ),
          SizedBox(height: 12.v),
          Text(
            'Generate UPI QR Code',
            style: TextStyle(
              fontSize: 18.fSize,
              fontWeight: FontWeight.w700,
              fontFamily: 'Quicksand',
              color: themeHelper.primaryColor,
            ),
          ),
          SizedBox(height: 8.v),
          Text(
            'Create a custom QR code for your event to receive payments',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.fSize,
              fontFamily: 'Quicksand',
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the form section with all input fields
  Widget _buildFormSection() {
    return Form(
      key: state.formKey,
      child: Container(
        padding: EdgeInsets.all(20.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.h),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // UPI ID Field
            _buildFormField(
              label: 'UPI ID*',
              hint: 'Enter your UPI ID (e.g., name@upi)',
              controller: state.upiIdController,
              validator: logic.validateUpiId,
              prefixIcon: Icons.account_balance_wallet_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 16.v),

            // Host Name Field
            _buildFormField(
              label: 'Host Name*',
              hint: 'Enter host name',
              controller: state.hostNameController,
              validator: (value) => logic.validateRequired(value, 'Host name'),
              prefixIcon: Icons.person_rounded,
            ),
            SizedBox(height: 16.v),

            // Event Name Field
            _buildFormField(
              label: 'Event Name*',
              hint: 'Enter event name',
              controller: state.eventNameController,
              validator: (value) => logic.validateRequired(value, 'Event name'),
              prefixIcon: Icons.celebration_rounded,
            ),
            SizedBox(height: 16.v),

            // Event Date Field
            _buildDateField(),
            SizedBox(height: 16.v),

            // Venue Field
            _buildFormField(
              label: 'Venue*',
              hint: 'Enter venue location',
              controller: state.venueController,
              validator: (value) => logic.validateRequired(value, 'Venue'),
              prefixIcon: Icons.location_on_rounded,
            ),
            SizedBox(height: 16.v),

            // Amount Field (Optional)
            _buildAmountField(),
            SizedBox(height: 24.v),

            // Generate Button
            _buildGenerateButton(),
          ],
        ),
      ),
    );
  }

  /// Builds a form field with custom styling
  Widget _buildFormField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?)? validator,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.fSize,
            fontWeight: FontWeight.w600,
            fontFamily: 'Quicksand',
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 8.v),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: TextStyle(
            fontSize: 16.fSize,
            fontFamily: 'Quicksand',
            color: Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: 14.fSize,
              fontFamily: 'Quicksand',
            ),
            prefixIcon: Icon(
              prefixIcon,
              color: themeHelper.primaryColor,
              size: 20.adaptSize,
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.h,
              vertical: 14.v,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.h),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.h),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.h),
              borderSide: BorderSide(
                color: themeHelper.primaryColor,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.h),
              borderSide: const BorderSide(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the date picker field
  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Event Date *',
          style: TextStyle(
            fontSize: 14.fSize,
            fontWeight: FontWeight.w600,
            fontFamily: 'Quicksand',
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 8.v),
        TextFormField(
          controller: state.eventDateController,
          readOnly: true,
          validator: (value) => logic.validateRequired(value, 'Event date'),
          style: TextStyle(
            fontSize: 16.fSize,
            fontFamily: 'Quicksand',
            color: Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: 'Select event date',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: 14.fSize,
              fontFamily: 'Quicksand',
            ),
            prefixIcon: Icon(
              Icons.calendar_today_rounded,
              color: themeHelper.primaryColor,
              size: 20.adaptSize,
            ),
            suffixIcon: Icon(
              Icons.arrow_drop_down_rounded,
              color: Colors.grey[600],
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.h,
              vertical: 14.v,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.h),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.h),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.h),
              borderSide: BorderSide(
                color: themeHelper.primaryColor,
                width: 2,
              ),
            ),
          ),
          onTap: () => logic.selectDate(context),
        ),
      ],
    );
  }

  /// Builds the amount field (optional)
  Widget _buildAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Amount',
              style: TextStyle(
                fontSize: 14.fSize,
                fontWeight: FontWeight.w600,
                fontFamily: 'Quicksand',
                color: Colors.grey[800],
              ),
            ),
            SizedBox(width: 8.h),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 8.h,
                vertical: 2.v,
              ),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12.h),
              ),
              child: Text(
                'Optional',
                style: TextStyle(
                  fontSize: 10.fSize,
                  fontFamily: 'Quicksand',
                  color: Colors.blue[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.v),
        TextFormField(
          controller: state.amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
          ],
          style: TextStyle(
            fontSize: 16.fSize,
            fontFamily: 'Quicksand',
            color: Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: 'Enter amount (leave empty for flexible amount)',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: 14.fSize,
              fontFamily: 'Quicksand',
            ),
            prefixIcon: Icon(
              Icons.currency_rupee_rounded,
              color: themeHelper.primaryColor,
              size: 20.adaptSize,
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.h,
              vertical: 14.v,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.h),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.h),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.h),
              borderSide: BorderSide(
                color: themeHelper.primaryColor,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the generate button with loading state
  Widget _buildGenerateButton() {
    return Obx(() => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 48.v,
          child: Stack(
            children: [
              // Progress Indicator Background
              if (state.isGenerating.value)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24.h),
                    child: LinearProgressIndicator(
                      value: state.generationProgress.value,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        themeHelper.primaryColor.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                ),

              // Button
              Positioned.fill(
                child: ElevatedButton(
                  onPressed:
                      state.isGenerating.value ? null : logic.generateQrCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeHelper.primaryColor,
                    disabledBackgroundColor:
                        themeHelper.primaryColor.withValues(alpha: 0.7),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.h),
                    ),
                    elevation: state.isGenerating.value ? 0 : 3,
                    shadowColor: themeHelper.primaryColor.withValues(alpha: 0.3),
                  ),
                  child: state.isGenerating.value
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20.adaptSize,
                              height: 20.adaptSize,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            SizedBox(width: 12.h),
                            Text(
                              'Generating...',
                              style: TextStyle(
                                fontSize: 16.fSize,
                                fontFamily: 'Quicksand',
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.qr_code_rounded,
                              color: Colors.white,
                              size: 20.adaptSize,
                            ),
                            SizedBox(width: 8.h),
                            Text(
                              'Generate QR Code',
                              style: TextStyle(
                                fontSize: 16.fSize,
                                fontFamily: 'Quicksand',
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ));
  }

  /// Builds the QR code display section with sharing options
  // Widget _buildQrCodeSection() {
  //   return AnimatedBuilder(
  //     animation: state.fadeAnimationController,
  //     builder: (context, child) {
  //       return FadeTransition(
  //         opacity: state.fadeAnimationController,
  //         child: ScaleTransition(
  //           scale: state.scaleAnimationController,
  //           child: Container(
  //             padding: EdgeInsets.all(20.h),
  //             decoration: BoxDecoration(
  //               color: Colors.white,
  //               borderRadius: BorderRadius.circular(16.h),
  //               boxShadow: [
  //                 BoxShadow(
  //                   color: Colors.black.withValues(alpha: 0.05),
  //                   blurRadius: 15,
  //                   offset: const Offset(0, 5),
  //                 ),
  //               ],
  //             ),
  //             child: Column(
  //               children: [
  //                 // Success Header
  //                 Container(
  //                   padding: EdgeInsets.all(12.h),
  //                   decoration: BoxDecoration(
  //                     color: Colors.green[50],
  //                     shape: BoxShape.circle,
  //                   ),
  //                   child: Icon(
  //                     Icons.check_circle_rounded,
  //                     color: Colors.green,
  //                     size: 32.adaptSize,
  //                   ),
  //                 ),
  //                 SizedBox(height: 16.v),
  //                 Text(
  //                   'QR Code Generated Successfully!',
  //                   style: TextStyle(
  //                     fontSize: 18.fSize,
  //                     fontWeight: FontWeight.w700,
  //                     fontFamily: 'Quicksand',
  //                     color: Colors.green[700],
  //                   ),
  //                 ),
  //                 SizedBox(height: 24.v),
  //
  //                 // QR Code Image
  //                 _buildQrCodeImage(),
  //                 SizedBox(height: 24.v),
  //
  //                 // Event Details
  //                 _buildEventDetails(),
  //                 SizedBox(height: 24.v),
  //
  //                 // Sharing Options
  //                 _buildSharingOptions(),
  //               ],
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  /// Builds the QR code image widget
  // Widget _buildQrCodeImage() {
  //   return Container(
  //     padding: EdgeInsets.all(16.h),
  //     decoration: BoxDecoration(
  //       color: Colors.grey[50],
  //       borderRadius: BorderRadius.circular(16.h),
  //       border: Border.all(
  //         color: Colors.grey[300]!,
  //         width: 2,
  //       ),
  //     ),
  //     child: CachedNetworkImage(
  //       imageUrl: state.qrCodeUrl.value,
  //       width: 200.adaptSize,
  //       height: 200.adaptSize,
  //       fit: BoxFit.contain,
  //       placeholder: (context, url) => Container(
  //         width: 200.adaptSize,
  //         height: 200.adaptSize,
  //         alignment: Alignment.center,
  //         child: CircularProgressIndicator(
  //           color: themeHelper.primaryColor,
  //         ),
  //       ),
  //       errorWidget: (context, url, error) => Container(
  //         width: 200.adaptSize,
  //         height: 200.adaptSize,
  //         alignment: Alignment.center,
  //         child: Column(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             Icon(
  //               Icons.error_outline_rounded,
  //               color: Colors.red,
  //               size: 48.adaptSize,
  //             ),
  //             SizedBox(height: 8.v),
  //             Text(
  //               'Failed to load QR code',
  //               style: TextStyle(
  //                 color: Colors.red,
  //                 fontSize: 14.fSize,
  //                 fontFamily: 'Quicksand',
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  /// Builds the event details section
  // Widget _buildEventDetails() {
  //   return Container(
  //     padding: EdgeInsets.all(16.h),
  //     decoration: BoxDecoration(
  //       color: Colors.blue[50],
  //       borderRadius: BorderRadius.circular(12.h),
  //     ),
  //     child: Column(
  //       children: [
  //         _buildDetailRow('Event', state.eventNameController.text),
  //         _buildDetailRow('Host', state.hostNameController.text),
  //         _buildDetailRow('Date', state.eventDateController.text),
  //         _buildDetailRow('Venue', state.venueController.text),
  //         if (state.amountController.text.isNotEmpty)
  //           _buildDetailRow('Amount', '₹${state.amountController.text}'),
  //       ],
  //     ),
  //   );
  // }

  /// Builds a detail row
  // Widget _buildDetailRow(String label, String value) {
  //   return Padding(
  //     padding: EdgeInsets.symmetric(vertical: 4.v),
  //     child: Row(
  //       children: [
  //         SizedBox(
  //           width: 80.h,
  //           child: Text(
  //             '$label:',
  //             style: TextStyle(
  //               fontSize: 14.fSize,
  //               fontFamily: 'Quicksand',
  //               fontWeight: FontWeight.w600,
  //               color: Colors.blue[900],
  //             ),
  //           ),
  //         ),
  //         Expanded(
  //           child: Text(
  //             value,
  //             style: TextStyle(
  //               fontSize: 14.fSize,
  //               fontFamily: 'Quicksand',
  //               color: Colors.blue[800],
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  /// Builds the sharing options section
  // Widget _buildSharingOptions() {
  //   return Column(
  //     children: [
  //       Text(
  //         'Share QR Code',
  //         style: TextStyle(
  //           fontSize: 16.fSize,
  //           fontWeight: FontWeight.w600,
  //           fontFamily: 'Quicksand',
  //           color: Colors.grey[800],
  //         ),
  //       ),
  //       SizedBox(height: 16.v),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //         children: [
  //           _buildShareButton(
  //             icon: Icons.download_rounded,
  //             label: 'Download',
  //             color: Colors.green,
  //             onTap: logic.downloadQrCode,
  //           ),
  //           _buildShareButton(
  //             icon: Icons.share_rounded,
  //             label: 'Share',
  //             color: Colors.blue,
  //             onTap: logic.shareAsImage,
  //           ),
  //           _buildShareButton(
  //             icon: Icons.picture_as_pdf_rounded,
  //             label: 'PDF',
  //             color: Colors.red,
  //             onTap: logic.shareAsPdf,
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  /// Builds a share button
  // Widget _buildShareButton({
  //   required IconData icon,
  //   required String label,
  //   required Color color,
  //   required VoidCallback onTap,
  // }) {
  //   return Obx(() => InkWell(
  //         onTap: state.isSharing.value ? null : onTap,
  //         borderRadius: BorderRadius.circular(12.h),
  //         child: Container(
  //           padding: EdgeInsets.symmetric(
  //             horizontal: 16.h,
  //             vertical: 12.v,
  //           ),
  //           decoration: BoxDecoration(
  //             color: state.isSharing.value
  //                 ? Colors.grey[200]
  //                 : color.withValues(alpha: 0.1),
  //             borderRadius: BorderRadius.circular(12.h),
  //             border: Border.all(
  //               color: state.isSharing.value
  //                   ? Colors.grey[300]!
  //                   : color.withValues(alpha: 0.3),
  //             ),
  //           ),
  //           child: Column(
  //             children: [
  //               Icon(
  //                 icon,
  //                 color: state.isSharing.value ? Colors.grey : color,
  //                 size: 24.adaptSize,
  //               ),
  //               SizedBox(height: 4.v),
  //               Text(
  //                 label,
  //                 style: TextStyle(
  //                   fontSize: 12.fSize,
  //                   fontFamily: 'Quicksand',
  //                   fontWeight: FontWeight.w600,
  //                   color: state.isSharing.value ? Colors.grey : color,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ));
  // }

  @override
  void dispose() {
    _slideController.dispose();
    Get.delete<QrCodeGeneratorLogic>();
    super.dispose();
  }
}
