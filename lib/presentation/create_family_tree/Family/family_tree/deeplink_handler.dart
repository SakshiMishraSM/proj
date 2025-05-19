import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_api_service.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/web_view/familytreescreen.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_utils.dart';

class DeepLinkHandler {
  static bool _isInitialized = false;
  final FamilyTreeApiService _apiService = FamilyTreeApiService();

  late AppLinks _appLinks;

  /// Handles deep links for the family tree app
  /// Format: nyotauser://family_tree/{personId}
  Future<void> handleDeepLink(Uri uri) async {
    try {
      debugPrint('Handling deep link: $uri');

      // Check if this is a family tree deep link
      if (uri.host == 'family_tree' && uri.pathSegments.isNotEmpty) {
        final String personIdStr = uri.pathSegments.first;
        final int? personId = int.tryParse(personIdStr);

        if (personId != null) {
          // Show loading dialog
          Get.dialog(
            const Center(
              child: CircularProgressIndicator(),
            ),
            barrierDismissible: false,
          );

          // Fetch the person and all persons for the tree
          final Person? person = await _apiService.getPersonById(personId);
          final List<Person> allPersons = await _apiService.getAllPersons();

          // Close loading dialog
          if (Get.isDialogOpen ?? false) {
            Get.back();
          }

          // Navigate to family tree screen if person was found
          if (person != null) {
            Get.to(() => FamilyTreeScreen(
              rootPerson: person,
              allPersons: allPersons,
            ));
          } else {
            FamilyTreeUtils.showErrorSnackbar(
                'Error',
                'Person not found in family tree'
            );
          }
        } else {
          FamilyTreeUtils.showErrorSnackbar(
              'Error',
              'Invalid person ID in link'
          );
        }
      }
    } catch (e) {
      debugPrint('Error handling deep link: $e');
      FamilyTreeUtils.showErrorSnackbar(
          'Error',
          'Failed to process family tree link: $e'
      );
    }
  }

  /// Initialize the deep link handler
  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    _appLinks = AppLinks();

    // Get initial link
    try {
      // Get the initial link that opened the app
      final Uri? initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        debugPrint('Initial link: $initialLink');
        handleDeepLink(initialLink);
      }
    } catch (e) {
      debugPrint('Error getting initial link: $e');
    }

    // Listen for new links
    // _appLinks.linkStream.listen((Uri? uri) {
    //   if (uri != null) {
    //     debugPrint('Got new link: $uri');
    //     handleDeepLink(uri);
    //   }
    // });
  }

  /// Static method to create and initialize a handler
  static Future<DeepLinkHandler> init() async {
    final handler = DeepLinkHandler();
    await handler.initialize();
    return handler;
  }
}