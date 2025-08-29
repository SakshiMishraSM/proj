import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/theme_helper.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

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
                    'Terms & Conditions',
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
                      'Terms and Conditions',
                      style: TextStyle(
                        fontSize: ThemeHelper().headlineSize,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Quicksand',
                        color: const Color.fromRGBO(96, 93, 93, 1),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionText(
                        'These Terms and Conditions ("Terms") govern your use of Nyota, a mobile application developed and operated by KPRO Solutions Private Limited. By downloading, accessing, or using the Nyota app, you agree to comply with these Terms. If you do not agree, please do not use the app.'
                    ),

                    _buildSectionTitle('1. Application Overview'),
                    _buildSectionText(
                        'Nyota is a dual-purpose platform offering:\n\n'
                            '• Template Creation & Editing: Design and personalize event invitations, posters, and greeting cards.\n\n'
                            '• Event Management Coordination: Connect with verified vendors (cake, catering, decor, etc.) to manage events such as birthdays, weddings, poojas, anniversaries, and more.'
                    ),

                    _buildSectionTitle('2. User Eligibility'),
                    _buildSectionText(
                        '• You must be at least 13 years old to use this app.\n\n'
                            '• By using the app, you represent that you have the legal capacity to enter into these Terms.'
                    ),

                    _buildSectionTitle('3. User Responsibilities'),
                    _buildSectionText(
                        'When using Nyota, you agree to:\n\n'
                            '• Provide accurate and complete information.\n\n'
                            '• Use the app only for lawful purposes.\n\n'
                            '• Not upload or share harmful, abusive, or illegal content.\n\n'
                            '• Respect other users, vendors, and event collaborators.'
                    ),

                    _buildSectionTitle('4. Features and Services'),
                    _buildSubSectionTitle('a. Template Editor'),
                    _buildSectionText(
                        '• Access tools to create or customize invitations and posters.\n\n'
                            '• Upload images from your gallery for personal design.'
                    ),

                    _buildSubSectionTitle('b. Vendor Coordination'),
                    _buildSectionText(
                        '• Browse and select event vendors (cakes, catering, decoration, etc.).\n\n'
                            '• Nyota coordinates with vendors on your behalf for hassle-free execution.'
                    ),

                    _buildSubSectionTitle('c. Refer & Reward System'),
                    _buildSectionText(
                        '• Refer the app to friends and earn reward points on successful installations.\n\n'
                            '• Rewards unlock at milestones (e.g., 500 points = a gift or voucher).\n\n'
                            '• Points are non-transferable, and rewards are subject to availability.'
                    ),

                    _buildSubSectionTitle('d. App Limitations'),
                    _buildSectionText(
                        '• Nyota acts as a facilitator/coordinator and does not guarantee vendor performance or availability.'
                    ),

                    _buildSectionTitle('5. Payment & Bookings'),
                    _buildSectionText(
                        '• Some vendors or services may require payment directly through the vendor or coordinated via Nyota.\n\n'
                            '• Nyota is not liable for disputes or payment issues between you and any third-party vendor.'
                    ),

                    _buildSectionTitle('6. Content Ownership'),
                    _buildSectionText(
                        '• Users retain ownership of original content (e.g., images they upload).\n\n'
                            '• All templates, designs, and features developed by Nyota remain the intellectual property of KPRO Solutions Pvt. Ltd.\n\n'
                            '• You may not reproduce, copy, or exploit any part of the app without permission.'
                    ),

                    _buildSectionTitle('7. Privacy'),
                    _buildSectionText(
                        'Your privacy is important to us. Please review our Privacy Policy for details on how your data is collected, stored, and used.'
                    ),

                    _buildSectionTitle('8. Termination of Use'),
                    _buildSectionText(
                        'We reserve the right to:\n\n'
                            '• Suspend or terminate your account for violation of these Terms.\n\n'
                            '• Restrict access to features or services with or without notice.'
                    ),

                    _buildSectionTitle('9. Changes to the App or Terms'),
                    _buildSectionText(
                        'We may update or change features, services, or these Terms at any time. Continued use of the app means you agree to the updated Terms.'
                    ),

                    _buildSectionTitle('10. Disclaimer & Limitation of Liability'),
                    _buildSectionText(
                        '• Nyota makes no guarantees on service quality or availability of third-party vendors.\n\n'
                            '• Nyota shall not be liable for any indirect, incidental, or consequential damages arising from the use of the app.'
                    ),

                    _buildSectionTitle('11. Governing Law'),
                    _buildSectionText(
                        'These Terms shall be governed by and interpreted in accordance with the laws of India, without regard to its conflict of laws principles.'
                    ),

                    _buildSectionTitle('12. Contact Information'),
                    _buildSectionText(
                        'For any questions or concerns:\n\n'
                            'KPRO SOLUTIONS PRIVATE LIMITED\n'
                            'Email: info@kpro.co.in\n'
                            'Address: No. E-703, Bren Avalon Apartments, Doddanekundi Ext Chinnapanahalli, Bengaluru, Karnataka 560037\n'
                            'Phone: +91 9148645999\n\n'
                            'By using the Nyota app, you agree to the above Terms and Conditions.'
                    ),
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
}