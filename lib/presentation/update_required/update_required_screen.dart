import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateRequiredScreeen extends StatelessWidget {
  const UpdateRequiredScreeen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get update link from arguments (passed from splash controller)
    final String updateLink = Get.arguments as String? ?? '';
    
    // Fallback to platform-specific links if no argument provided
    final String fallbackLink = updateLink.isEmpty 
        ? (GetPlatform.isAndroid
            ? 'https://play.google.com/store/apps/details?id=com.kpro.nyota'
            : GetPlatform.isIOS
                ? 'https://apps.apple.com/us/app/nyota-user/id6743346384'
                : '')
        : updateLink;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Update Icon
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.system_update,
                    size: 80,
                    color: Colors.deepPurple,
                  ),
                ),

                const SizedBox(height: 32),

                // Title
                const Text(
                  'Update Required',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                // Description
                const Text(
                  'A new version of the app is available. Please update to continue using Nyota.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 32),

                // Update Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(
                      Icons.open_in_new,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Update Now',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    onPressed: () => _handleUpdateTap(fallbackLink),
                  ),
                ),

                const SizedBox(height: 16),

                // Optional: Add a subtle "Later" button for non-critical updates
                // TextButton(
                //   onPressed: () => _handleLaterTap(),
                //   child: const Text(
                //     'Maybe Later',
                //     style: TextStyle(
                //       color: Colors.grey,
                //       fontSize: 16,
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Handles the update button tap
  Future<void> _handleUpdateTap(String updateLink) async {
    if (updateLink.isEmpty) {
      _showErrorSnackbar('Update link not available');
      return;
    }

    try {
      final uri = Uri.parse(updateLink);

      // Validate URI
      if (!uri.hasAbsolutePath) {
        _showErrorSnackbar('Invalid update link');
        return;
      }

      // Check if URL can be launched
      final canLaunch = await canLaunchUrl(uri);
      if (!canLaunch) {
        _showErrorSnackbar('Cannot open the update link');
        return;
      }

      // Launch URL in external application (app store)
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        _showErrorSnackbar('Failed to open the update link');
      }
    } catch (e) {
      debugPrint('Error launching update URL: $e');
      _showErrorSnackbar('Error opening update link');
    }
  }

  /// Handles the "Later" button tap (optional functionality)
  void _handleLaterTap() {
    Get.snackbar(
      'Update Reminder',
      'Please update the app as soon as possible for the best experience.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange.withValues(alpha: 0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  /// Shows error snackbar with consistent styling
  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withValues(alpha: 0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
    );
  }
}
