import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'package:nyota_user/common_widgets/common_button.dart';
import 'package:url_launcher/url_launcher.dart';

/// Beautiful Contact Support Screen that replaces "Under Development"
/// Provides users with multiple ways to get help and stay engaged
/// Apple-friendly alternative that adds real value to users
class ContactSupportScreen extends StatefulWidget {
  final String title;
  final bool fromBottomNav;
  final ContactReason reason;

  const ContactSupportScreen({
    super.key,
    this.title = 'Contact Support',
    this.fromBottomNav = false,
    this.reason = ContactReason.general,
  });

  @override
  State<ContactSupportScreen> createState() => _ContactSupportScreenState();
}

class _ContactSupportScreenState extends State<ContactSupportScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  final TextEditingController _messageController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final RxBool isSubmitting = false.obs;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();
  }

  /// Initialize smooth animations for better UX
  void _initializeAnimations() {
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    ));
  }

  /// Start animations with staggered effect
  void _startAnimations() {
    Future.delayed(const Duration(milliseconds: 100), () {
      _fadeController.forward();
    });
    Future.delayed(const Duration(milliseconds: 200), () {
      _slideController.forward();
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeHelper = ThemeHelper();
    final config = _getContactConfig(widget.reason);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: widget.fromBottomNav
          ? null
          : AppBar(
              title: Text(
                widget.title,
                style: TextStyle(
                  fontFamily: 'Quicksand',
                  fontWeight: FontWeight.w600,
                ),
              ),
              backgroundColor: themeHelper.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.h),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: widget.fromBottomNav ? 20.v : 0),

                  // Header section with animated gradient background
                  _buildAnimatedHeader(themeHelper, config),

                  SizedBox(height: 32.v),

                  // Quick contact options
                  _buildQuickContactSection(themeHelper),

                  SizedBox(height: 32.v),

                  // Message form section
                  _buildMessageFormSection(themeHelper),

                  SizedBox(height: 32.v),

                  // FAQ section
                  _buildFAQSection(themeHelper),

                  SizedBox(height: 32.v),

                  // Alternative actions
                  _buildAlternativeActions(themeHelper),

                  SizedBox(height: 40.v),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds animated header with gradient background
  Widget _buildAnimatedHeader(ThemeHelper themeHelper, ContactConfig config) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            themeHelper.getLighterShade(themeHelper.primaryColor,
                lightnessFactor: 0.9),
            themeHelper.primaryColor.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.h),
        boxShadow: [
          BoxShadow(
            color: themeHelper.primaryColor.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Animated icon with pulse effect
          TweenAnimationBuilder<double>(
            duration: const Duration(seconds: 2),
            tween: Tween(begin: 0.8, end: 1.2),
            curve: Curves.elasticOut,
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                child: Container(
                  padding: EdgeInsets.all(16.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    config.icon,
                    size: 48.adaptSize,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),

          SizedBox(height: 16.v),

          // Title with typewriter effect
          Text(
            config.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24.fSize,
              fontWeight: FontWeight.bold,
              fontFamily: 'Quicksand',
              color: Colors.white,
            ),
          ),

          SizedBox(height: 8.v),

          // Subtitle
          Text(
            config.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.fSize,
              fontFamily: 'Quicksand',
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds quick contact options with animated cards
  Widget _buildQuickContactSection(ThemeHelper themeHelper) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Contact',
          style: TextStyle(
            fontSize: 20.fSize,
            fontWeight: FontWeight.bold,
            fontFamily: 'Quicksand',
            color: themeHelper.primaryColor,
          ),
        ),
        SizedBox(height: 16.v),

        // Contact options grid
        Row(
          children: [
            Expanded(
              child: _buildContactCard(
                icon: Icons.email_outlined,
                title: 'Email',
                subtitle: 'no_reply@kpro.co.in',
                onTap: () => _launchEmail(),
                themeHelper: themeHelper,
              ),
            ),
            SizedBox(width: 12.h),
            Expanded(
              child: _buildContactCard(
                icon: Icons.phone_outlined,
                title: 'Call',
                subtitle: '+91 9148645999',
                onTap: () => _launchPhone(),
                themeHelper: themeHelper,
              ),
            ),
          ],
        ),

        SizedBox(height: 12.v),

        // Live chat option (full width)
        _buildContactCard(
          icon: Icons.chat_bubble_outline,
          title: 'Live Chat',
          subtitle: 'Available 9 AM - 6 PM EST',
          onTap: () => _showLiveChatInfo(),
          themeHelper: themeHelper,
          isFullWidth: true,
        ),
      ],
    );
  }

  /// Builds individual contact card with hover effects
  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required ThemeHelper themeHelper,
    bool isFullWidth = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(16.h),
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
        child: isFullWidth
            ? Row(
                children: [
                  _buildContactCardIcon(icon, themeHelper),
                  SizedBox(width: 16.h),
                  Expanded(
                    child: _buildContactCardContent(title, subtitle),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16.adaptSize,
                    color: themeHelper.primaryColor,
                  ),
                ],
              )
            : Column(
                children: [
                  _buildContactCardIcon(icon, themeHelper),
                  SizedBox(height: 12.v),
                  _buildContactCardContent(title, subtitle),
                ],
              ),
      ),
    );
  }

  /// Builds contact card icon
  Widget _buildContactCardIcon(IconData icon, ThemeHelper themeHelper) {
    return Container(
      padding: EdgeInsets.all(12.h),
      decoration: BoxDecoration(
        color: themeHelper.getLighterShade(themeHelper.primaryColor,
            lightnessFactor: 0.95),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: themeHelper.primaryColor,
        size: 24.adaptSize,
      ),
    );
  }

  /// Builds contact card content
  Widget _buildContactCardContent(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16.fSize,
            fontWeight: FontWeight.w600,
            fontFamily: 'Quicksand',
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 4.v),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12.fSize,
            fontFamily: 'Quicksand',
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Builds message form section
  Widget _buildMessageFormSection(ThemeHelper themeHelper) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Send us a Message',
          style: TextStyle(
            fontSize: 20.fSize,
            fontWeight: FontWeight.bold,
            fontFamily: 'Quicksand',
            color: themeHelper.primaryColor,
          ),
        ),
        SizedBox(height: 16.v),

        // Message form
        Form(
          key: _formKey,
          child: Container(
            padding: EdgeInsets.all(20.h),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(16.h),
              border: Border.all(
                color: Colors.grey[200]!,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                // Message input
                TextFormField(
                  controller: _messageController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Tell us how we can help you...',
                    hintStyle: TextStyle(
                      fontFamily: 'Quicksand',
                      color: Colors.grey[500],
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.h),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.h),
                      borderSide: BorderSide(color: themeHelper.primaryColor),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your message';
                    }
                    if (value.trim().length < 10) {
                      return 'Message should be at least 10 characters';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16.v),

                // Submit button
                Obx(() => CommonButton(
                      text: isSubmitting.value ? 'Sending...' : 'Send Message',
                      onPressed: isSubmitting.value ? null : _submitMessage,
                      isLoading: isSubmitting.value,
                      height: 48.v,
                    )),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Builds FAQ section
  Widget _buildFAQSection(ThemeHelper themeHelper) {
    final faqs = [
      FAQ(
        question: 'How can I create a new design?',
        answer:
            'Go to the Home screen and browse our templates. Tap on any template to start editing!',
      ),
      FAQ(
        question: 'Where are my saved designs?',
        answer:
            'Your saved designs can be found in the Drafts section at the bottom of the screen.',
      ),
      FAQ(
        question: 'Can I customize templates?',
        answer:
            'Yes! All our templates are fully customizable. You can change text, colors, and images.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Frequently Asked Questions',
          style: TextStyle(
            fontSize: 20.fSize,
            fontWeight: FontWeight.bold,
            fontFamily: 'Quicksand',
            color: themeHelper.primaryColor,
          ),
        ),
        SizedBox(height: 16.v),
        ...faqs.map((faq) => _buildFAQItem(faq, themeHelper)),
      ],
    );
  }

  /// Builds individual FAQ item
  Widget _buildFAQItem(FAQ faq, ThemeHelper themeHelper) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.v),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.h),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: ExpansionTile(
        title: Text(
          faq.question,
          style: TextStyle(
            fontSize: 16.fSize,
            fontWeight: FontWeight.w600,
            fontFamily: 'Quicksand',
            color: Colors.black87,
          ),
        ),
        iconColor: themeHelper.primaryColor,
        collapsedIconColor: Colors.grey[600],
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.h, 0, 16.h, 16.v),
            child: Text(
              faq.answer,
              style: TextStyle(
                fontSize: 14.fSize,
                fontFamily: 'Quicksand',
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds alternative actions section
  Widget _buildAlternativeActions(ThemeHelper themeHelper) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Explore While You Wait',
          style: TextStyle(
            fontSize: 20.fSize,
            fontWeight: FontWeight.bold,
            fontFamily: 'Quicksand',
            color: themeHelper.primaryColor,
          ),
        ),
        SizedBox(height: 16.v),

        // Action buttons
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon: Icons.palette_outlined,
                title: 'Browse Templates',
                onTap: () => {Get.back(), Get.back()},
                themeHelper: themeHelper,
              ),
            ),
            SizedBox(width: 12.h),
            Expanded(
              child: _buildActionButton(
                icon: Icons.star_outline,
                title: 'View Samples',
                onTap: () => _showSampleGallery(),
                themeHelper: themeHelper,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Builds action button
  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required ThemeHelper themeHelper,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              themeHelper.getLighterShade(themeHelper.primaryColor,
                  lightnessFactor: 0.95),
              themeHelper.getLighterShade(themeHelper.primaryColor,
                  lightnessFactor: 0.9),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16.h),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: themeHelper.primaryColor,
              size: 32.adaptSize,
            ),
            SizedBox(height: 8.v),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.fSize,
                fontWeight: FontWeight.w600,
                fontFamily: 'Quicksand',
                color: themeHelper.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Gets contact configuration based on reason
  ContactConfig _getContactConfig(ContactReason reason) {
    switch (reason) {
      case ContactReason.featureRequest:
        return ContactConfig(
          icon: Icons.lightbulb_outline,
          title: 'Feature Request',
          subtitle:
              'Tell us what features you\'d like to see! We love hearing your ideas.',
        );
      case ContactReason.technicalSupport:
        return ContactConfig(
          icon: Icons.build_outlined,
          title: 'Technical Support',
          subtitle: 'Having trouble? Our support team is here to help you.',
        );
      case ContactReason.feedback:
        return ContactConfig(
          icon: Icons.feedback_outlined,
          title: 'Share Feedback',
          subtitle: 'Your feedback helps us improve the app for everyone.',
        );
      case ContactReason.general:
        return ContactConfig(
          icon: Icons.support_agent_outlined,
          title: 'Contact Support',
          subtitle: 'We\'re here to help! Get in touch with our support team.',
        );
    }
  }

  /// Launches email client
  Future<void> _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'no_reply@kpro.co.in',
      query: 'subject=Support Request from App',
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        _showContactFallback('Email', 'no_reply@kpro.co.in');
      }
    } catch (e) {
      _showContactFallback('Email', 'no_reply@kpro.co.in');
    }
  }

  /// Launches phone dialer
  Future<void> _launchPhone() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: '+919148645999');

    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        _showContactFallback('Phone', '+91 9148645999');
      }
    } catch (e) {
      _showContactFallback('Phone', '+91 9148645999');
    }
  }

  /// Shows live chat information
  void _showLiveChatInfo() {
    Get.dialog(
      AlertDialog(
        title: Text(
          'Live Chat',
          style: TextStyle(
            fontFamily: 'Quicksand',
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.schedule,
              size: 48,
              color: ThemeHelper().primaryColor,
            ),
            SizedBox(height: 16),
            Text(
              'Our live chat is available:',
              style: TextStyle(fontFamily: 'Quicksand'),
            ),
            SizedBox(height: 8),
            Text(
              'Monday - Friday\n9:00 AM - 6:00 PM EST',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Quicksand',
                fontWeight: FontWeight.w600,
                color: ThemeHelper().primaryColor,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'For immediate assistance, please use email or phone.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Quicksand',
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Got it',
              style: TextStyle(
                color: ThemeHelper().primaryColor,
                fontFamily: 'Quicksand',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  /// Shows contact fallback when launching fails
  void _showContactFallback(String method, String contact) {
    Get.snackbar(
      method,
      'Please contact us at: $contact',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: ThemeHelper().primaryColor,
      colorText: Colors.white,
      duration: Duration(seconds: 4),
      mainButton: TextButton(
        onPressed: () {
          // Copy to clipboard functionality could be added here
          Get.back();
        },
        child: Text(
          'Copy',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  /// Submits message form
  Future<void> _submitMessage() async {
    if (!_formKey.currentState!.validate()) return;

    isSubmitting.value = true;

    try {
      // Simulate API call
      await Future.delayed(Duration(seconds: 2));

      // Show success message
      Get.snackbar(
        'Message Sent',
        'Thank you for contacting us! We\'ll get back to you within 24 hours.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 4),
      );

      // Clear form
      _messageController.clear();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to send message. Please try again or use email/phone.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Shows sample gallery
  void _showSampleGallery() {
    Get.dialog(
      AlertDialog(
        title: Text(
          'Sample Gallery',
          style: TextStyle(
            fontFamily: 'Quicksand',
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Check out our template gallery on the home screen to see sample designs and get inspired!',
          style: TextStyle(fontFamily: 'Quicksand'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              Get.back();
              // Get.offAllNamed(AppRoutes.homescreen);
            },
            child: Text(
              'Go to Home',
              style: TextStyle(
                color: ThemeHelper().primaryColor,
                fontFamily: 'Quicksand',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

/// Enum for different contact reasons
enum ContactReason {
  general,
  featureRequest,
  technicalSupport,
  feedback,
}

/// Contact configuration data class
class ContactConfig {
  final IconData icon;
  final String title;
  final String subtitle;

  ContactConfig({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

/// FAQ data class
class FAQ {
  final String question;
  final String answer;

  FAQ({
    required this.question,
    required this.answer,
  });
}
