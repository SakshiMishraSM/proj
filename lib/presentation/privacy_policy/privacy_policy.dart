import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/theme_helper.dart';
import '../../core/services/auth_service.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeColor = ThemeHelper().primaryColor;

    return Scaffold(
      backgroundColor: themeColor,
      body: Column(
        children: [
          // Gradient app bar
          Container(
            decoration: ThemeHelper().appBarGradient,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                  title: Text(
                    'Privacy And Policy',
                    style: ThemeHelper().appBarTitleStyle,
                  ),
                ),
              ),
            ),
          ),

          // Main content
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Privacy Policy',
                      style: TextStyle(
                        fontSize: ThemeHelper().headlineSize,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Quicksand',
                        color: const Color.fromRGBO(96, 93, 93, 1),
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildSectionText(
                        'Nyota is committed to protecting your privacy. This Privacy Policy outlines how we collect, use, disclose, and safeguard your personal data when you access or interact with our mobile application ("App"). Please read this policy carefully to understand our practices regarding data usage and protection.'),

                    _buildSectionTitle('1. Information We Collect'),
                    _buildSubSectionTitle('a. Personal Information'),
                    _buildSectionText(
                        'When you register or use the Nyota App, we may collect the following personal details:\n\n'
                            '• Contact Information: Name, email address, phone number\n'
                            '• Demographics: Date of birth or age, gender, preferred language\n'
                            '• Event Information: Event type, date, time, location, and preferences\n'
                            '• Media Content: Photos, videos, audio files, and any media uploaded, edited, or shared by the user\n'
                            '• Referral Program: Referral codes, number of referrals made, and associated reward points (which may be subject to expiration)'),

                    _buildSubSectionTitle('b. Device and Usage Information'),
                    _buildSectionText(
                        'We collect data about your device and interactions with the App, including:\n\n'
                            '• Device Data: Device model, operating system, unique device identifiers\n'
                            '• Usage Data: Features accessed, time spent in the app, clicks, navigation behavior\n'
                            '• Log Data: IP address, browser type, crash reports, and diagnostic logs\n'
                            '• Cookie and Tracking Data: We use cookies and similar technologies to support secure sessions, analyze user behavior, and enhance user experience. (See "Cookie Policy" for details.)'),

                    _buildSubSectionTitle('c. Social & Third-Party Account Information'),
                    _buildSectionText(
                        'With your permission, we may access:\n\n'
                            '• Your contact list to help you connect with others or send invites\n'
                            '• Your Apple, Google, Facebook, or other account profile info, such as your name and email address, for authentication or social sharing'),

                    _buildSubSectionTitle('d. Information About Others'),
                    _buildSectionText(
                        'If you upload content containing personal information of others (e.g., names, images, contact details), it may be collected and processed as part of our service. Please ensure you have the consent of those individuals where applicable.'),

                    _buildSubSectionTitle('e. Device Permissions & Purpose Strings (Apple-Compliant)'),
                    _buildSectionText(
                        'To provide specific features, Nyota requests access to the following device resources, with a clear explanation of how and why this data is used:\n\n'
                            '• Photo Library Access\n'
                            'Purpose: To allow users to upload, personalize, or edit images for event templates and invitations.\n'
                            'Example: Selecting a personal photo for a wedding card background.\n\n'
                            '• Camera Access\n'
                            'Purpose: To enable users to take photos or videos directly within the app for use in event invites.\n'
                            'Example: Capturing a selfie for a birthday card layout.\n\n'
                            '• Microphone Access\n'
                            'Purpose: To record voice notes or add audio overlays to custom invitations.\n'
                            'Example: Recording a voice greeting for a video-based e-invite.\n\n'
                            '• Contacts Access\n'
                            'Purpose: To allow users to invite family or friends via SMS or WhatsApp from their contact list.\n'
                            'Example: Sending wedding invites directly to selected contacts from your phonebook.\n\n'
                            '• Location Access (Optional)\n'
                            'Purpose: To recommend local vendors for events and autofill venue addresses.\n'
                            'Example: Suggesting photographers near the user\'s engagement venue.\n\n'
                            'You will be prompted before any access is granted, and you may change permissions anytime in your device settings.'),

                    _buildSectionTitle('2. How We Use Your Information'),
                    _buildSectionText(
                        'We use your data to:\n\n'
                            '• Deliver Services: Enable event creation, vendor discovery, template customization\n'
                            '• Personalize Experiences: Offer content, vendor suggestions, and features tailored to your usage\n'
                            '• Communicate: Send important app updates, service announcements, and promotional materials\n'
                            '• Improve the App: Analyze usage behavior, troubleshoot issues, and enhance performance\n'
                            '• Ensure Security: Detect, monitor, and prevent fraud or unauthorized activity'),

                    _buildSectionTitle('3. Sharing Your Information'),
                    _buildSectionText(
                        'We do not sell or rent your personal data. Your information may be shared only with:\n\n'
                            '• Service Providers: To assist in operating core features (e.g., image rendering, payment processing)\n'
                            '• Legal or Regulatory Bodies: If required by law or to defend our rights\n'
                            '• Payment Partners: Your transactions are processed via secure third-party gateways; Nyota does not store full payment details'),

                    _buildSectionTitle('4. Referral Program'),
                    _buildSectionText(
                        'Nyota\'s referral rewards:\n\n'
                            '• Are linked to specific actions like new installs or successful transactions\n'
                            '• May have expiry periods and are subject to change\n'
                            '• Are non-transferable and void in cases of abuse\n\n'
                            'Details of referral campaigns are provided in-app or via notification.'),

                    _buildSectionTitle('5. Data Security'),
                    _buildSectionText(
                        'We apply industry-standard security measures, such as encryption and restricted access, to protect your data.\n\n'
                            'Disclaimer: No online system is 100% secure. Please use caution while sharing sensitive information.'),

                    _buildSectionTitle('6. Data Retention'),
                    _buildSectionText(
                        'We retain your data only as long as needed for:\n\n'
                            '• Service fulfillment\n'
                            '• Legal or compliance requirements\n'
                            '• Internal analytics or customer support\n\n'
                            'Post this period, we securely delete or anonymize your data.'),

                    _buildSectionTitle('7. Children\'s Privacy'),
                    _buildSectionText(
                        'Nyota is not intended for users under 13 years old. We do not knowingly collect data from children. If such data is discovered, it will be deleted immediately.'),

                    _buildSectionTitle('8. International Data Transfers'),
                    _buildSectionText(
                        'Your data may be processed on servers outside your country of residence. These locations may not have the same data protection laws as your country, but we take all necessary precautions to safeguard your data.'),

                    _buildSectionTitle('9. Your Rights'),
                    _buildSectionText(
                        'Depending on your jurisdiction, you may:\n\n'
                            '• Request access to your data\n'
                            '• Request corrections to inaccuracies\n'
                            '• Request deletion of your data\n'
                            '• Object to or restrict certain types of processing\n'
                            '• Request your data in a portable format\n\n'
                            'To exercise your rights, email us at info@kpro.co.in.'),

                    // Account Deletion Button
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: ElevatedButton(
                        onPressed: () => _deleteAccount(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade50,
                          foregroundColor: Colors.red.shade700,
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: Colors.red.shade300),
                          ),
                        ),
                        child: const Text(
                          'Delete My Account',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            fontFamily: 'Quicksand',
                          ),
                        ),
                      ),
                    ),

                    _buildSectionTitle('10. User Responsibility'),
                    _buildSectionText(
                        'You are responsible for:\n\n'
                            '• Ensuring content you upload does not violate any laws or infringe on others\' rights\n'
                            '• Avoiding offensive, obscene, or explicit material\n'
                            '• Adhering to our Terms of Service and community guidelines\n\n'
                            'We reserve the right to remove content or suspend accounts that violate these terms.'),

                    _buildSectionTitle('11. Contact Us'),
                    _buildSectionText(
                        'For questions, feedback, or concerns, please contact:\n\n'
                            'KPRO SOLUTIONS PRIVATE LIMITED\n'
                            'Email: info@kpro.co.in\n'
                            'Address: No. E-703, Bren Avalon Apartments, Doddanekundi Ext, Chinnapanahalli, Bengaluru, Karnataka 560062, India\n'
                            'Phone: +91 99724 11879'),

                    _buildSectionTitle('12. Changes to This Privacy Policy'),
                    _buildSectionText(
                        'We may update this policy periodically. The latest version will always be available in the App. Continued use after updates indicates your agreement with the revised terms.'),

                    _buildSectionTitle('13. Legal Use of External Content'),
                    _buildSectionText(
                        'Portions of this policy may be influenced by common industry frameworks. Nyota does not copy proprietary content and ensures all privacy practices follow legal and ethical standards.'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: ThemeHelper().bodyTextSize,
          fontWeight: FontWeight.bold,
          fontFamily: 'Quicksand',
          color: const Color.fromRGBO(96, 93, 93, 1),
        ),
      ),
    );
  }

  Widget _buildSubSectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: ThemeHelper().bodyTextSize,
          fontWeight: FontWeight.bold,
          fontFamily: 'Quicksand',
          color: const Color.fromRGBO(96, 93, 93, 1),
        ),
      ),
    );
  }

  Widget _buildSectionText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        text,
        style: TextStyle(
          fontSize: ThemeHelper().bodyTextSize,
          height: 1.5,
          color: Colors.grey.shade600,
          fontWeight: FontWeight.w500,
          fontFamily: 'Quicksand',
        ),
      ),
    );
  }

  // Handle account deletion
  void _deleteAccount(BuildContext context) {
    // Call the auth service to delete the account
    AuthService.deleteAccount(context: context);
  }
}