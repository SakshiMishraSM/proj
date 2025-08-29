import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/theme_helper.dart';
import '../../core/utils/size_utils.dart';
import 'allQrCodeModels.dart';
import 'all_qr_codes_logic.dart';
import 'all_qr_codes_state.dart';
import '../../common_widgets/shimmer/shimmer_grid_loading.dart';
import '../../common_widgets/shimmer/shimmer_image.dart';

class AllQrCodesPage extends StatefulWidget {
  const AllQrCodesPage({super.key});

  @override
  State<AllQrCodesPage> createState() => _AllQrCodesPageState();
}

class _AllQrCodesPageState extends State<AllQrCodesPage>
    with SingleTickerProviderStateMixin {
  final AllQrCodesLogic logic = Get.put(AllQrCodesLogic());
  final AllQrCodesState state = Get.find<AllQrCodesLogic>().state;
  final themeHelper = ThemeHelper();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  /// Helper method to sanitize and format text for display
  String _sanitizeText(String? text) {
    if (text == null || text.isEmpty) return '';

    // Replace common problematic characters with their proper Unicode equivalents
    String sanitized = text
        .replaceAll('×', '×')  // Multiplication sign
        // .replaceAll(''', "'")  // Curly apostrophe to straight
        .replaceAll('\u2019', "'")  // Curly apostrophe to straight
    .replaceAll('‘', "'")  // Left single quote to straight apostrophe
    .replaceAll('×', "x")
        .replaceAll('"', '"')  // Left double quote
        .replaceAll('"', '"')  // Right double quote
        .replaceAll('–', '-')  // En dash to hyphen
        .replaceAll('—', '-')  // Em dash to hyphen
        .replaceAll('…', '...')  // Ellipsis
        .replaceAll('«', '"')  // Left guillemet
        .replaceAll('»', '"')  // Right guillemet
        .replaceAll('‚', ',')  // Single low quotation mark
        .replaceAll('„', '"')  // Double low quotation mark
        .replaceAll('‹', '<')  // Single left angle quotation mark
        .replaceAll('›', '>')  // Single right angle quotation mark
        .trim();

    // Remove any remaining non-printable characters except common symbols
    sanitized = sanitized.replaceAll(RegExp(r'[^\x20-\x7E\u00A0-\u017F\u2000-\u206F]'), '');

    return sanitized;
  }

  /// Enhanced text widget with fallback font support
  Widget _buildEnhancedText(
    String text, {
    required TextStyle style,
    int? maxLines,
    TextOverflow? overflow,
    TextAlign? textAlign,
  }) {
    final sanitizedText = _sanitizeText(text);

    return Text(
      sanitizedText,
      style: style.copyWith(
        // Use system font as fallback for better special character support
        fontFamily: 'Quicksand',
        fontFamilyFallback: const [
          'Roboto',
          'Arial',
          'Helvetica',
          'sans-serif',
        ],
        // Ensure proper font feature settings
        fontFeatures: const [
          FontFeature.enable('kern'), // Kerning
          FontFeature.enable('liga'), // Ligatures
        ],
      ),
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.visible,
      textAlign: textAlign,
      // Add text direction for better RTL support
      textDirection: TextDirection.ltr,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Search and Filter Section
          _buildSearchSection(),

          // QR Codes List
          Expanded(
            child: Obx(() {
              if (state.isLoading.value && state.qrCodes.isEmpty) {
                return _buildLoadingState();
              }

              if (state.hasError.value && state.qrCodes.isEmpty) {
                return _buildErrorState();
              }

              if (state.filteredQrCodes.isEmpty && !state.isLoading.value) {
                return _buildEmptyState();
              }

              return _buildQrCodesList();
            }),
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  /// Build app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: _buildEnhancedText(
        'My QR Codes',
        style: TextStyle(
          fontSize: 20.fSize,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      flexibleSpace: Container(
        decoration: themeHelper.appBarGradient,
      ),
      actions: [
        // Sort button
        PopupMenuButton<String>(
          icon: const Icon(Icons.sort_rounded, color: Colors.white),
          onSelected: logic.changeSortOption,
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'recent',
              child: Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 18.adaptSize,
                    color: state.sortBy.value == 'recent'
                        ? themeHelper.primaryColor
                        : Colors.grey[700],
                  ),
                  SizedBox(width: 8.h),
                  _buildEnhancedText(
                    'Most Recent',
                    style: TextStyle(
                      color: state.sortBy.value == 'recent'
                          ? themeHelper.primaryColor
                          : Colors.grey[700],
                      fontSize: 14.fSize,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'name',
              child: Row(
                children: [
                  Icon(
                    Icons.sort_by_alpha_rounded,
                    size: 18.adaptSize,
                    color: state.sortBy.value == 'name'
                        ? themeHelper.primaryColor
                        : Colors.grey[700],
                  ),
                  SizedBox(width: 8.h),
                  _buildEnhancedText(
                    'Event Name',
                    style: TextStyle(
                      color: state.sortBy.value == 'name'
                          ? themeHelper.primaryColor
                          : Colors.grey[700],
                      fontSize: 14.fSize,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'date',
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 18.adaptSize,
                    color: state.sortBy.value == 'date'
                        ? themeHelper.primaryColor
                        : Colors.grey[700],
                  ),
                  SizedBox(width: 8.h),
                  _buildEnhancedText(
                    'Event Date',
                    style: TextStyle(
                      color: state.sortBy.value == 'date'
                          ? themeHelper.primaryColor
                          : Colors.grey[700],
                      fontSize: 14.fSize,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build search section
  Widget _buildSearchSection() {
    return Container(
      padding: EdgeInsets.all(16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48.v,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(24.h),
              ),
              child: TextField(
                controller: state.searchController,
                onChanged: logic.onSearchChanged,
                style: TextStyle(
                  fontSize: 16.fSize,
                  fontFamily: 'Quicksand',
                  fontFamilyFallback: const ['Roboto', 'Arial'],
                ),
                decoration: InputDecoration(
                  hintText: 'Search by event, host, or venue...',
                  hintStyle: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14.fSize,
                    fontFamily: 'Quicksand',
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Colors.grey[600],
                    size: 20.adaptSize,
                  ),
                  suffixIcon: Obx(() => state.searchQuery.value.isNotEmpty
                      ? IconButton(
                    icon: Icon(
                      Icons.clear_rounded,
                      color: Colors.grey[600],
                      size: 20.adaptSize,
                    ),
                    onPressed: logic.clearSearch,
                  )
                      : const SizedBox.shrink()),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.h,
                    vertical: 12.v,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.h),
          // QR Code count badge
          Obx(() => Container(
            padding: EdgeInsets.symmetric(
              horizontal: 12.h,
              vertical: 8.v,
            ),
            decoration: BoxDecoration(
              color: themeHelper.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16.h),
            ),
            child: _buildEnhancedText(
              '${state.totalCount.value} QR${state.totalCount.value != 1 ? 's' : ''}',
              style: TextStyle(
                color: themeHelper.primaryColor,
                fontSize: 14.fSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          )),
        ],
      ),
    );
  }

  /// Build QR codes list
  Widget _buildQrCodesList() {
    return RefreshIndicator(
      onRefresh: logic.refreshQrCodes,
      color: themeHelper.primaryColor,
      child: ListView.builder(
        controller: state.scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.h),
        itemCount:
        state.filteredQrCodes.length + (state.isLoadingMore.value ? 1 : 0),
        itemBuilder: (context, index) {
          // Show loading indicator at the bottom
          if (index == state.filteredQrCodes.length) {
            return _buildLoadMoreIndicator();
          }

          final qrCode = state.filteredQrCodes[index];
          return FadeTransition(
            opacity: _fadeAnimation,
            child: _buildQrCodeCard(qrCode, index),
          );
        },
      ),
    );
  }

  /// Build QR code card with enhanced text rendering
  Widget _buildQrCodeCard(QrCodeItem qrCode, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.v),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.h),
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        child: InkWell(
          onTap: () => logic.onQrCodeTap(qrCode),
          borderRadius: BorderRadius.circular(16.h),
          child: Container(
            padding: EdgeInsets.all(16.h),
            child: Column(
              children: [
                Row(
                  children: [
                    // QR Code Preview with Hero Animation
                    Hero(
                      tag: 'qr_${qrCode.qrCode}',
                      child: Container(
                        width: 80.adaptSize,
                        height: 80.adaptSize,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12.h),
                          border: Border.all(
                            color: themeHelper.primaryColor.withValues(alpha: 0.2),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: themeHelper.primaryColor.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: CachedNetworkImage(
                          imageUrl: qrCode.qrCode,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => ShimmerImage(
                            width: double.infinity,
                            height: double.infinity,
                            borderRadius: 8,
                          ),
                          errorWidget: (context, url, error) => Icon(
                            Icons.qr_code_rounded,
                            color: Colors.grey[400],
                            size: 40.adaptSize,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 16.h),

                    // Event Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Event Name with Status Badge
                          Row(
                            children: [
                              Expanded(
                                child: _buildEnhancedText(
                                  qrCode.eventName,
                                  style: TextStyle(
                                    fontSize: 16.fSize,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black87,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 6.v),

                          // Host Name with enhanced text rendering
                          Row(
                            children: [
                              Icon(
                                Icons.person_outline_rounded,
                                size: 14.adaptSize,
                                color: Colors.grey[600],
                              ),
                              SizedBox(width: 4.h),
                              Expanded(
                                child: _buildEnhancedText(
                                  qrCode.hostName,
                                  style: TextStyle(
                                    fontSize: 14.fSize,
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4.v),

                          // Date and Venue
                          Row(
                            children: [
                              // Date
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 14.adaptSize,
                                color: Colors.grey[600],
                              ),
                              SizedBox(width: 4.h),
                              _buildEnhancedText(
                                logic.getFormattedDate(qrCode.eventDate),
                                style: TextStyle(
                                  fontSize: 12.fSize,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(width: 12.h),

                              // Venue
                              Icon(
                                Icons.location_on_outlined,
                                size: 14.adaptSize,
                                color: Colors.grey[600],
                              ),
                              SizedBox(width: 4.h),
                              Expanded(
                                child: _buildEnhancedText(
                                  qrCode.venue,
                                  style: TextStyle(
                                    fontSize: 12.fSize,
                                    color: Colors.grey[600],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),

                          // Amount if available
                          if (qrCode.amount != null && qrCode.amount!.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 4.v),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.currency_rupee_rounded,
                                    size: 14.adaptSize,
                                    color: Colors.green[600],
                                  ),
                                  SizedBox(width: 4.h),
                                  _buildEnhancedText(
                                    '₹${qrCode.amount}',
                                    style: TextStyle(
                                      fontSize: 14.fSize,
                                      color: Colors.green[600],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Action Button
                    IconButton(
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: Colors.grey[600],
                        size: 20.adaptSize,
                      ),
                      onPressed: () => _showQrCodeOptions(qrCode),
                    ),
                  ],
                ),

                // Quick Action Buttons
                SizedBox(height: 12.v),
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => logic.onQrCodeTap(qrCode),
                        icon: Icon(
                          Icons.qr_code_scanner_rounded,
                          size: 16.adaptSize,
                          color: themeHelper.primaryColor,
                        ),
                        label: _buildEnhancedText(
                          'View QR',
                          style: TextStyle(
                            fontSize: 12.fSize,
                            fontWeight: FontWeight.w600,
                            color: themeHelper.primaryColor,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: themeHelper.primaryColor.withValues(alpha: 0.1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.h),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 8.v),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Show QR code options menu with enhanced text rendering
  void _showQrCodeOptions(QrCodeItem qrCode) {
    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16.h),
        ),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 40.h,
                height: 4.v,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.h),
                ),
              ),
              SizedBox(height: 20.v),

              // Title with enhanced text rendering
              _buildEnhancedText(
                qrCode.eventName,
                style: TextStyle(
                  fontSize: 18.fSize,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[800],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.v),

              // View & Share Details
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8.h),
                  decoration: BoxDecoration(
                    color: themeHelper.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.h),
                  ),
                  child: Icon(
                    Icons.qr_code_2_rounded,
                    color: themeHelper.primaryColor,
                    size: 20.adaptSize,
                  ),
                ),
                title: _buildEnhancedText(
                  'View & Share QR Code',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16.fSize,
                  ),
                ),
                subtitle: _buildEnhancedText(
                  'Open QR code with sharing options',
                  style: TextStyle(
                    fontSize: 12.fSize,
                    color: Colors.grey[600],
                  ),
                ),
                onTap: () {
                  Get.back();
                  logic.onQrCodeTap(qrCode);
                },
              ),

              SizedBox(height: 8.v),
              // Delete
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8.h),
                  decoration: BoxDecoration(
                    color: Colors.yellow.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.h),
                  ),
                  child: Icon(
                    Icons.edit,
                    color: Colors.yellow.shade600,
                    size: 20.adaptSize,
                  ),
                ),
                title: _buildEnhancedText(
                  'Edit Your QR Code',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16.fSize,
                  ),
                ),
                subtitle: _buildEnhancedText(
                  'Permanently remove this QR code',
                  style: TextStyle(
                    fontSize: 12.fSize,
                    color: Colors.grey[600],
                  ),
                ),
                onTap: () {
                  Get.back();
                  logic.editQrCode(qrCode);
                },
              ),

              SizedBox(height: 8.v),



              // Delete
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8.h),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.h),
                  ),
                  child: Icon(
                    Icons.delete_rounded,
                    color: Colors.red,
                    size: 20.adaptSize,
                  ),
                ),
                title: _buildEnhancedText(
                  'Delete QR Code',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16.fSize,
                  ),
                ),
                subtitle: _buildEnhancedText(
                  'Permanently remove this QR code',
                  style: TextStyle(
                    fontSize: 12.fSize,
                    color: Colors.grey[600],
                  ),
                ),
                onTap: () {
                  Get.back();
                  logic.deleteQrCode(qrCode);
                },
              ),

              SizedBox(height: 8.v),

              // Cancel
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Get.back(),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12.v),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.h),
                    ),
                  ),
                  child: _buildEnhancedText(
                    'Cancel',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16.fSize,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ),

              SizedBox(height: 8.v),
            ],
          ),
        );
      },
    );
  }

  /// Build loading state widget
  Widget _buildLoadingState() {
    return const ResponsiveShimmerGrid(
      childAspectRatio: 1.0,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shimmerItemCount: 6,
      showBottomSection: false,
    );
  }

  /// Build error state widget
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64.adaptSize,
              color: Colors.red[400],
            ),
            SizedBox(height: 16.v),
            _buildEnhancedText(
              'Error Loading QR Codes',
              style: TextStyle(
                fontSize: 20.fSize,
                fontWeight: FontWeight.w700,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 8.v),
            _buildEnhancedText(
              state.errorMessage.value,
              style: TextStyle(
                fontSize: 14.fSize,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.v),
            ElevatedButton(
              onPressed: logic.refreshQrCodes,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeHelper.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.h),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: 32.h,
                  vertical: 12.v,
                ),
              ),
              child: _buildEnhancedText(
                'Please Login to use this functionality',
                style: TextStyle(
                  fontSize: 16.fSize,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build empty state widget
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.qr_code_scanner_rounded,
              size: 80.adaptSize,
              color: Colors.grey[300],
            ),
            SizedBox(height: 24.v),
            _buildEnhancedText(
              state.searchQuery.value.isNotEmpty
                  ? 'No QR codes found'
                  : 'No QR Codes Yet',
              style: TextStyle(
                fontSize: 20.fSize,
                fontWeight: FontWeight.w700,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 8.v),
            _buildEnhancedText(
              state.searchQuery.value.isNotEmpty
                  ? 'Try a different search term'
                  : 'Create your first QR code to get started',
              style: TextStyle(
                fontSize: 14.fSize,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.v),
            if (state.searchQuery.value.isEmpty)
              ElevatedButton.icon(
                onPressed: logic.navigateToGenerator,
                icon: Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                ),
                label: _buildEnhancedText(
                  'Create QR Code',
                  style: TextStyle(
                    fontSize: 16.fSize,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeHelper.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.h),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.h,
                    vertical: 12.v,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Build load more indicator
  Widget _buildLoadMoreIndicator() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.v),
      child: Center(
        child: SizedBox(
          width: 24.adaptSize,
          height: 24.adaptSize,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: themeHelper.primaryColor,
          ),
        ),
      ),
    );
  }

  /// Build floating action button
  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: logic.navigateToGenerator,
      backgroundColor: themeHelper.primaryColor,
      icon: Icon(
        Icons.add_rounded,
        size: 24.adaptSize,
        color: Colors.white,
      ),
      label: _buildEnhancedText(
        'Create',
        style: TextStyle(
          fontSize: 16.fSize,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.h),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    Get.delete<AllQrCodesLogic>();
    super.dispose();
  }
}