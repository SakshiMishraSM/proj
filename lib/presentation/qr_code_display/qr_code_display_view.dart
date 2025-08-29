// lib/presentation/qr_code_display/qr_code_display_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/theme_helper.dart';
import '../../core/utils/size_utils.dart';
import 'qr_code_display_logic.dart';
import 'qr_code_display_state.dart';

class QrCodeDisplayPage extends StatefulWidget {
  const QrCodeDisplayPage({super.key});

  @override
  State<QrCodeDisplayPage> createState() => _QrCodeDisplayPageState();
}

class _QrCodeDisplayPageState extends State<QrCodeDisplayPage>
    with TickerProviderStateMixin {
  final QrCodeDisplayLogic logic = Get.put(QrCodeDisplayLogic());
  final QrCodeDisplayState state = Get.find<QrCodeDisplayLogic>().state;
  final themeHelper = ThemeHelper();

  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();

    // Add haptic feedback
    HapticFeedback.lightImpact();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
  }

  void _startAnimations() {
    Future.delayed(const Duration(milliseconds: 100), () {
      _fadeController.forward();
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      _scaleController.forward();
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      _slideController.forward();
    });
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
              children: [
                // Success Header with Animation
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildSuccessHeader(),
                ),
                SizedBox(height: 24.v),

                // QR Code Section with Scale Animation
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: _buildQrCodeSection(),
                ),
                SizedBox(height: 24.v),

                // Event Details with Slide Animation
                SlideTransition(
                  position: _slideAnimation,
                  child: _buildEventDetails(),
                ),
                SizedBox(height: 32.v),

                // Sharing Options with Staggered Animation
                _buildSharingOptions(),
                SizedBox(height: 24.v),

                // Footer Actions
                _buildFooterActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the app bar with gradient background
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'Generated QR Code',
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
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => Get.back(),
      ),
      // actions: [
      //   IconButton(
      //     icon: const Icon(Icons.home_rounded),
      //     onPressed: () => Get.offAllNamed('/home'),
      //     tooltip: 'Go to Home',
      //   ),
      // ],
    );
  }

  /// Builds the success header section
  Widget _buildSuccessHeader() {
    return Container(
      padding: EdgeInsets.all(24.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green[400]!.withValues(alpha: 0.1),
            Colors.green[100]!.withValues(alpha: 0.3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.h),
        border: Border.all(
          color: Colors.green[200]!,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Animated Success Icon
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 1200),
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Container(
                  padding: EdgeInsets.all(16.h),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green[600],
                    size: 48.adaptSize,
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 16.v),
          Text(
            'QR Code Generated Successfully!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22.fSize,
              fontWeight: FontWeight.w800,
              fontFamily: 'Quicksand',
              color: Colors.green[700],
            ),
          ),
          SizedBox(height: 8.v),
          Text(
            'Your UPI payment QR code is ready to use',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.fSize,
              fontFamily: 'Quicksand',
              color: Colors.green[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the QR code display section
  Widget _buildQrCodeSection() {
    return Container(
      padding: EdgeInsets.all(24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.h),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Scan to Pay',
            style: TextStyle(
              fontSize: 18.fSize,
              fontWeight: FontWeight.w700,
              fontFamily: 'Quicksand',
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 20.v),

          // QR Code Image with Border and Shadow
          Container(
            padding: EdgeInsets.all(20.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.h),
              border: Border.all(
                color: themeHelper.primaryColor.withValues(alpha: 0.2),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: themeHelper.primaryColor.withValues(alpha: 0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: _buildQrCodeImage(),
          ),
          SizedBox(height: 16.v),

          // QR Code Status
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 16.h,
              vertical: 8.v,
            ),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(20.h),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.qr_code_scanner_rounded,
                  color: Colors.blue[600],
                  size: 16.adaptSize,
                ),
                SizedBox(width: 8.h),
                Text(
                  'Active & Ready to Use',
                  style: TextStyle(
                    fontSize: 12.fSize,
                    fontFamily: 'Quicksand',
                    fontWeight: FontWeight.w600,
                    color: Colors.blue[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the QR code image widget
  Widget _buildQrCodeImage() {
    return Obx(() => CachedNetworkImage(
      imageUrl: state.qrCodeUrl.value,
      width: 220.adaptSize,
      height: 220.adaptSize,
      fit: BoxFit.contain,
      placeholder: (context, url) => Container(
        width: 220.adaptSize,
        height: 220.adaptSize,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: themeHelper.primaryColor,
              strokeWidth: 3,
            ),
            SizedBox(height: 16.v),
            Text(
              'Loading QR Code...',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14.fSize,
                fontFamily: 'Quicksand',
              ),
            ),
          ],
        ),
      ),
      errorWidget: (context, url, error) => Container(
        width: 220.adaptSize,
        height: 220.adaptSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(12.h),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Colors.red[400],
              size: 48.adaptSize,
            ),
            SizedBox(height: 12.v),
            Text(
              'Failed to load QR code',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red[600],
                fontSize: 14.fSize,
                fontFamily: 'Quicksand',
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8.v),
            TextButton(
              onPressed: () => setState(() {}),
              child: Text(
                'Retry',
                style: TextStyle(
                  color: Colors.red[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ));
  }

  /// Builds the event details section
  Widget _buildEventDetails() {
    return Container(
      padding: EdgeInsets.all(20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.h),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: themeHelper.primaryColor,
                size: 20.adaptSize,
              ),
              SizedBox(width: 8.h),
              Text(
                'Event Details',
                style: TextStyle(
                  fontSize: 16.fSize,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Quicksand',
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.v),
          _buildDetailCard(),
        ],
      ),
    );
  }

  /// Builds the detail card with event information
  Widget _buildDetailCard() {
    return Container(
      padding: EdgeInsets.all(16.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            themeHelper.primaryColor.withValues(alpha: 0.05),
            themeHelper.primaryColor.withValues(alpha: 0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12.h),
        border: Border.all(
          color: themeHelper.primaryColor.withValues(alpha: 0.1),
        ),
      ),
      child: Obx(() => Column(
        children: [
          _buildDetailRow(
            Icons.celebration_rounded,
            'Event',
            state.eventName.value,
          ),
          _buildDetailRow(
            Icons.person_rounded,
            'Host',
            state.hostName.value,
          ),
          _buildDetailRow(
            Icons.calendar_today_rounded,
            'Date',
            state.eventDate.value,
          ),
          _buildDetailRow(
            Icons.location_on_rounded,
            'Venue',
            state.venue.value,
          ),
          _buildDetailRow(
            Icons.account_balance_wallet_rounded,
            'UPI ID',
            state.upiId.value,
          ),
          if (state.amount.value.isNotEmpty)
            _buildDetailRow(
              Icons.currency_rupee_rounded,
              'Amount',
              '₹${state.amount.value}',
            ),
        ],
      )),
    );
  }

  /// Builds a detail row
  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.v),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.h),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: themeHelper.primaryColor,
              size: 16.adaptSize,
            ),
          ),
          SizedBox(width: 12.h),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.fSize,
                    fontFamily: 'Quicksand',
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 2.v),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14.fSize,
                    fontFamily: 'Quicksand',
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the sharing options section with staggered animation
  Widget _buildSharingOptions() {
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
          Row(
            children: [
              Icon(
                Icons.share_rounded,
                color: themeHelper.primaryColor,
                size: 20.adaptSize,
              ),
              SizedBox(width: 8.h),
              Text(
                'Share QR Code',
                style: TextStyle(
                  fontSize: 16.fSize,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Quicksand',
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.v),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildShareButton(
                icon: Icons.download_rounded,
                label: 'Download',
                color: Colors.green,
                onTap: logic.downloadQrCode,
                delay: 0,
              ),
              _buildShareButton(
                icon: Icons.share_rounded,
                label: 'Share Image',
                color: Colors.blue,
                onTap: logic.shareAsImage,
                delay: 200,
              ),
              _buildShareButton(
                icon: Icons.picture_as_pdf_rounded,
                label: 'Share PDF',
                color: Colors.red,
                onTap: logic.shareAsPdf,
                delay: 400,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds a share button with staggered animation
  Widget _buildShareButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required int delay,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 800 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Obx(() => InkWell(
            onTap: state.isSharing.value ? null : () {
              HapticFeedback.selectionClick();
              onTap();
            },
            borderRadius: BorderRadius.circular(16.h),
            child: Container(
              width: 90.h,
              padding: EdgeInsets.symmetric(
                horizontal: 12.h,
                vertical: 16.v,
              ),
              decoration: BoxDecoration(
                color: state.isSharing.value
                    ? Colors.grey[200]
                    : color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16.h),
                border: Border.all(
                  color: state.isSharing.value
                      ? Colors.grey[300]!
                      : color.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.h),
                    decoration: BoxDecoration(
                      color: state.isSharing.value
                          ? Colors.grey[100]
                          : color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: state.isSharing.value ? Colors.grey : color,
                      size: 24.adaptSize,
                    ),
                  ),
                  SizedBox(height: 8.v),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.fSize,
                      fontFamily: 'Quicksand',
                      fontWeight: FontWeight.w600,
                      color: state.isSharing.value ? Colors.grey : color,
                    ),
                  ),
                ],
              ),
            ),
          )),
        );
      },
    );
  }

  /// Builds footer actions
  Widget _buildFooterActions() {
    return Column(
      children: [
        // Generate New QR Button
        SizedBox(
          width: double.infinity,
          height: 48.v,
          child: ElevatedButton.icon(
            onPressed: () => Get.back(),
            icon: Icon(
              Icons.add_rounded,
              color: Colors.white,
              size: 20.adaptSize,
            ),
            label: Text(
              'Generate New QR Code',
              style: TextStyle(
                fontSize: 16.fSize,
                fontFamily: 'Quicksand',
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: themeHelper.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.h),
              ),
              elevation: 3,
              shadowColor: themeHelper.primaryColor.withValues(alpha: 0.3),
            ),
          ),
        ),
        SizedBox(height: 12.v),

        // Copy Link Button
        SizedBox(
          width: double.infinity,
          height: 48.v,
          child: OutlinedButton.icon(
            onPressed: logic.copyQrCodeLink,
            icon: Icon(
              Icons.link_rounded,
              color: themeHelper.primaryColor,
              size: 20.adaptSize,
            ),
            label: Text(
              'Copy QR Code Link',
              style: TextStyle(
                fontSize: 16.fSize,
                fontFamily: 'Quicksand',
                fontWeight: FontWeight.w600,
                color: themeHelper.primaryColor,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: themeHelper.primaryColor,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.h),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _slideController.dispose();
    Get.delete<QrCodeDisplayLogic>();
    super.dispose();
  }
}