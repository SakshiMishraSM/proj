import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_user/presentation/change_password/change_password_binding.dart';
import 'package:nyota_user/presentation/change_password/change_password_screen.dart';
import 'package:nyota_user/presentation/create_family_tree/Colleague/add_colleague/add_colleague_binding.dart';
import 'package:nyota_user/presentation/create_family_tree/Colleague/add_colleague/add_colleague_view.dart';
import 'package:nyota_user/presentation/create_family_tree/add_friends/add_friends_binding.dart';
import 'package:nyota_user/presentation/create_family_tree/add_friends/add_friends_view.dart';
import 'package:nyota_user/presentation/create_family_tree/add_person/add_person_binding.dart';
import 'package:nyota_user/presentation/create_family_tree/add_person/add_person_view.dart';
import 'package:nyota_user/presentation/create_family_tree/create_tree_screen/create_tree_screen_binding.dart';
import 'package:nyota_user/presentation/create_family_tree/create_tree_screen/create_tree_screen_logic.dart';
import 'package:nyota_user/presentation/create_family_tree/create_tree_screen/create_tree_screen_view.dart';
import 'package:nyota_user/presentation/create_family_tree/family_tree/family_tree_start_page.dart';
import 'package:nyota_user/presentation/display_settings/display_settings_binding.dart';
import 'package:nyota_user/presentation/display_settings/display_settings_screen.dart';
import 'package:nyota_user/presentation/edit_profile/edit_profile_binding.dart';
import 'package:nyota_user/presentation/edit_profile/edit_profile_screen.dart';
import 'package:nyota_user/presentation/home_screen/home_screen_binding.dart';
import 'package:nyota_user/presentation/home_screen/home_screen.dart';
// import 'package:nyota_user/presentation/image_edit/frames/frameBindings.dart';
import 'package:nyota_user/presentation/image_edit/image_edit_binding.dart';
import 'package:nyota_user/presentation/image_edit/image_edit_view.dart';
import 'package:nyota_user/presentation/privacy_policy/privacy_policy.dart';
import 'package:nyota_user/presentation/privacy_policy/terms_conditions.dart';
import 'package:nyota_user/presentation/profile_settings/profile_settings_binding.dart';
import 'package:nyota_user/presentation/profile_settings/profile_settings_view.dart';
import 'package:nyota_user/presentation/qr_code_generator/qr_code_generator_binding.dart';
import 'package:nyota_user/presentation/qr_code_generator/qr_code_generator_view.dart';
import 'package:nyota_user/presentation/searching/searching_binding.dart';
import 'package:nyota_user/presentation/searching/searching_view.dart';
import 'package:nyota_user/presentation/splash_screen/splash_binding.dart';
import 'package:nyota_user/presentation/splash_screen/splash_screen.dart';
import 'package:nyota_user/presentation/view_all/view_all_binding.dart';
import 'package:nyota_user/presentation/view_all/view_all_view.dart';
import 'package:nyota_user/presentation/view_all_subcategory/view_all_subcategory_binding.dart';
import 'package:nyota_user/presentation/view_all_subcategory/view_all_subcategory_view.dart';
import '../presentation/all_qr_codes/all_qr_codes_binding.dart';
import '../presentation/all_qr_codes/all_qr_codes_view.dart';
// import '../presentation/image_edit/frames/frameEditorScreen.dart';
import '../presentation/grid/gridcollage.dart';
import '../presentation/qr_code_display/qr_code_display_binding.dart';
import '../presentation/qr_code_display/qr_code_display_view.dart';
import '../presentation/refer_and_earn_refer/refer_and_earn_binding.dart';
import '../presentation/refer_and_earn_refer/refer_and_earn_view.dart';
import '../presentation/sign_up/sign_up_bindings.dart';
import '../presentation/sign_up/sign_up_screen.dart';
import '../presentation/view_all_category/view_all_category_binding.dart';
import '../presentation/view_all_category/view_all_category_view.dart';
import 'package:nyota_user/presentation/drafts/drafts_binding.dart';
import 'package:nyota_user/presentation/drafts/drafts_screen.dart';
import 'package:nyota_user/presentation/favorites/favorites_binding.dart';
import 'package:nyota_user/presentation/favorites/favorites_view.dart';
import 'package:nyota_user/presentation/update_required/update_required_screen.dart';
import 'package:nyota_user/presentation/invitees/invitees_list_screen.dart';
import 'package:nyota_user/presentation/invitees/invitees_binding.dart';
import 'package:nyota_user/presentation/set_watermark/set_watermark_binding.dart';
import 'package:nyota_user/presentation/set_watermark/set_watermark_view.dart';
import 'package:nyota_user/presentation/services_screen/services_screen.dart';
import 'package:nyota_user/presentation/services_screen/services_binding.dart';
import 'package:nyota_user/presentation/notifications/notifications_binding.dart';
import 'package:nyota_user/presentation/notifications/notifications_view.dart';
import 'package:nyota_user/presentation/feature_showcase/feature_showcase_screen.dart';
import 'package:nyota_user/presentation/feature_showcase/feature_showcase_binding.dart';

class AppRoutes {
  static const String initialRoute = '/';
  static const String signupScreen = '/login_signup_screen';
  static const String profileSettings = '/profile-settings';
  static const String editProfile = '/profile-details';
  static const String homescreen = '/home_screen';
  static const String viewAll = '/view_all';
  static const String viewCategoryScreen = '/category_screen';
  static const String viewAllSubCategory = '/view_all_subcategory';
  static const String displaySettings = '/display-settings';
  static const String privacyPolicy = '/privacy-policy';
  static const String termsAndConditions = '/terms-conditions';
  static const String changePassword = '/change-password';
  static const String imageEdit = '/image-edit';
  static const String drafts = '/drafts';
  static const String favorites = '/favorites';
  static const String searching = '/searching';
  static const String updateRequiredScreen = '/update-required';
  static const String qrCodeGenerator = '/qr-code-generator';
  static const String allQrCodes = '/all-qr-codes';
  static const String qrCodeDisplay = '/qr-display';
  static const String frameEditor = '/frame-editor';
  static const String collage = '/collage';
  static const String inviteesList = '/invitees-list';
  static const String setWatermark = '/set-watermark';
  static const String services = '/services';
  static const String notifications = '/notifications';
  static const String featureShowcase = '/feature-showcase';

  //family tree routes
  static const String createTree = '/create-tree';
  static const String addPerson = '/add-person';
  static const String addColleague = '/add-colleague';
  static const String addFriend = '/add-friend';
  static const String familyGraph = '/family-graph';
  static const String referEarn = '/refer-earn';

  static List<GetPage> pages = [
    GetPage(
      name: initialRoute,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: homescreen,
      page: () => HomeScreen(),
      bindings: [HomeScreenBinding()],
      transition: Transition.leftToRight,
      // transition: Transition.fadeIn,
      // transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage(
      name: viewAll,
      page: () => View_allPage(),
      binding: View_allBinding(),
      transition: Transition.leftToRight,
      // transition: Transition.fadeIn,
      // transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage(
      name: viewCategoryScreen,
      page: () => const View_all_categoryPage(),
      binding: View_all_categoryBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    GetPage(
      name: viewAllSubCategory,
      page: () => const ViewAllSubCategoryView(),
      binding: ViewAllSubCategoryBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    GetPage(
      name: signupScreen,
      page: () => SignUpScreen(),
      binding: SignUpBinding(),
      //transition: Transition.leftToRight,
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage(
      name: profileSettings,
      page: () => const ProfileSettingsScreen(),
      binding: ProfileSettingsBinding(),
    ),
    GetPage(
      name: displaySettings,
      page: () => const DisplaySettingsScreen(),
      binding: DisplaySettingsBinding(),
    ),
    GetPage(
      name: privacyPolicy,
      page: () => const PrivacyPolicyScreen(),
      // No binding needed
    ),
    GetPage(
      name: termsAndConditions,
      page: () => const TermsConditionsScreen(),
    ),
    GetPage(
      name: changePassword,
      page: () => const ChangePasswordScreen(),
      binding: ChangePasswordBinding(),
    ),
    GetPage(
      name: editProfile,
      page: () => const EditProfileScreen(),
      binding: EditProfileBinding(),
    ),
    GetPage(
      name: imageEdit,
      page: () => ImageEditView(),
      binding: ImageEditBinding(),
    ),

    //family_tree routes
    GetPage(
      name: createTree,
      page: () {
        final controller = Get.find<CreateTreeLogic>();
        final args = Get.arguments;
        if (args != null && args['fromProfileSettings'] == true) {
          controller.setFromProfileSettings(true);
        } else {
          controller.setFromProfileSettings(false);
        }
        return const CreateTreeView();
      },
      binding: CreateTreeBinding(),
    ),
    GetPage(
      name: addPerson,
      page: () => const AddPersonView(),
      binding: AddPersonBinding(),
    ),
    GetPage(
      name: addColleague,
      page: () => const AddColleagueView(),
      binding: AddColleagueBinding(),
    ),
    GetPage(
      name: addFriend,
      page: () => const AddFriendsView(),
      binding: AddFriendsBinding(),
    ),
    GetPage(
      name: familyGraph,
      page: () => FamilyTreeStartPage(
        name: 'Your Name',
        imagePath: '',
        description: 'Family Tree',
      ),
    ),
    //searching
    GetPage(
      name: searching,
      page: () => SearchingPage(),
      binding: SearchingBinding(),
    ),
    GetPage(
      name: drafts,
      page: () => const DraftsScreen(),
      binding: DraftsBinding(),
    ),
    GetPage(
      name: favorites,
      page: () => FavoritesView(),
      binding: FavoritesBinding(),
    ),
    GetPage(
      name: qrCodeGenerator,
      page: () => QrCodeGeneratorPage(),
      binding: QrCodeGeneratorBinding(),
    ),
    GetPage(
      name: allQrCodes,
      page: () => const AllQrCodesPage(),
      binding: AllQrCodesBinding(),
    ),

    // GetPage(
    //   name: frameEditor,
    //   page: () => FrameEditorScreen(),
    //   binding: FrameEditorBindings(),
    //   transition: Transition.cupertino,
    //   transitionDuration: const Duration(milliseconds: 300),
    // ),

    // QR Code Display Route
    GetPage(
      name: qrCodeDisplay,
      page: () => QrCodeDisplayPage(),
      binding: QrCodeDisplayBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    GetPage(
        name: referEarn,
        page: () => ReferEarnScreen(),
        binding: Refer_and_earn_referBinding()),
    GetPage(
      name: updateRequiredScreen,
      page: () => UpdateRequiredScreeen(),
    ),
    GetPage(
      name: collage,
      page: () => NyotaGridCollage(),
    ),
    GetPage(
      name: inviteesList,
      page: () => InviteesListScreen(),
      binding: InviteesBinding(),
    ),
    GetPage(
      name: setWatermark,
      page: () {
        final args = Get.arguments;
        if (args != null && args['imageFile'] != null) {
          return SetWatermarkPage(imageFile: args['imageFile']);
        } else {
          // Fallback: show error or placeholder
          return const Scaffold(
            body: Center(child: Text('No image provided for watermarking.')),
          );
        }
      },
      binding: SetWatermarkBinding(),
    ),
    GetPage(
      name: services,
      page: () => const ServicesScreen(),
      binding: ServicesBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: notifications,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: featureShowcase,
      page: () => const FeatureShowcaseScreen(),
      binding: FeatureShowcaseBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
  ];
}
