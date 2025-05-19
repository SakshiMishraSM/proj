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
import 'package:nyota_user/presentation/image_edit/image_edit_binding.dart';
import 'package:nyota_user/presentation/image_edit/image_edit_view.dart';
import 'package:nyota_user/presentation/privacy_policy/privacy_policy.dart';
import 'package:nyota_user/presentation/privacy_policy/terms_conditions.dart';
import 'package:nyota_user/presentation/profile_settings/profile_settings_binding.dart';
import 'package:nyota_user/presentation/profile_settings/profile_settings_view.dart';
import 'package:nyota_user/presentation/searching/searching_binding.dart';
import 'package:nyota_user/presentation/searching/searching_view.dart';
import 'package:nyota_user/presentation/splash_screen/splash_binding.dart';
import 'package:nyota_user/presentation/splash_screen/splash_screen.dart';
import 'package:nyota_user/presentation/view_all/view_all_binding.dart';
import 'package:nyota_user/presentation/view_all/view_all_view.dart';
import 'package:nyota_user/presentation/view_all_subcategory/view_all_subcategory_binding.dart';
import 'package:nyota_user/presentation/view_all_subcategory/view_all_subcategory_view.dart';
import '../presentation/sign_up/sign_up_bindings.dart';
import '../presentation/sign_up/sign_up_screen.dart';
import '../presentation/view_all_category/view_all_category_binding.dart';
import '../presentation/view_all_category/view_all_category_view.dart';
import 'package:nyota_user/presentation/drafts/drafts_binding.dart';
import 'package:nyota_user/presentation/drafts/drafts_screen.dart';
import 'package:nyota_user/presentation/favorites/favorites_binding.dart';
import 'package:nyota_user/presentation/favorites/favorites_view.dart';

class AppRoutes {
  static const String initialRoute = '/';
  static const String SignupScreen = '/login_signup_screen';
  static const String ProfileSettings = '/profile-settings';
  static const String EditProfile = '/profile-details';
  static const String Homescreen = '/home_screen';
  static const String ViewAll = '/view_all';
  static const String ViewCategoryScreen = '/category_screen';
  static const String ViewAllSubCategory = '/view_all_subcategory';
  static const String DisplaySettings = '/display-settings';
  static const String PrivacyPolicy = '/privacy-policy';
  static const String TermsAndConditions = '/terms-conditions';
  static const String ChangePassword = '/change-password';
  static const String ImageEdit = '/image-edit';
  static const String Drafts = '/drafts';
  static const String Favorites = '/favorites';
  static const String searching= '/searching';

  //family tree routes
  static const String CreateTree = '/create-tree';
  static const String AddPerson = '/add-person';
  static const String AddColleague = '/add-colleague';
  static const String AddFriend = '/add-friend';
  static const String FamilyGraph = '/family-graph';

  static List<GetPage> pages = [
    GetPage(
      name: initialRoute,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Homescreen,
      page: () => HomeScreen(),
      bindings: [HomeScreenBinding()],
      transition: Transition.leftToRight,
      // transition: Transition.fadeIn,
      // transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage(
      name: ViewAll,
      page: () => View_allPage(),
      binding: View_allBinding(),
      transition: Transition.leftToRight,
      // transition: Transition.fadeIn,
      // transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage(
      name: ViewCategoryScreen,
      page: () => const View_all_categoryPage(),
      binding: View_all_categoryBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    GetPage(
      name: ViewAllSubCategory,
      page: () => const ViewAllSubCategoryView(),
      binding: ViewAllSubCategoryBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    GetPage(
      name: SignupScreen,
      page: () => SignUpScreen(),
      binding: SignUpBinding(),
      //transition: Transition.leftToRight,
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage(
      name: ProfileSettings,
      page: () => const ProfileSettingsScreen(),
      binding: ProfileSettingsBinding(),
    ),
    GetPage(
      name: DisplaySettings,
      page: () => const DisplaySettingsScreen(),
      binding: DisplaySettingsBinding(),
    ),
    GetPage(
      name: PrivacyPolicy,
      page: () => const PrivacyPolicyScreen(),
      // No binding needed
    ),
    GetPage(
      name: TermsAndConditions,
      page: () => const TermsConditionsScreen(),
    ),
    GetPage(
      name: ChangePassword,
      page: () => const ChangePasswordScreen(),
      binding: ChangePasswordBinding(),
    ),
    GetPage(
      name: EditProfile,
      page: () => const EditProfileScreen(),
      binding: EditProfileBinding(),
    ),
    GetPage(
      name: ImageEdit,
      page: () => ImageEditView(),
      binding: ImageEditBinding(),
    ),

    //family_tree routes
    GetPage(
      name: CreateTree,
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
      name: AddPerson,
      page: () => const AddPersonView(),
      binding: AddPersonBinding(),
    ),
    GetPage(
      name: AddColleague,
      page: () => const AddColleagueView(),
      binding: AddColleagueBinding(),
    ),
    GetPage(
      name: AddFriend,
      page: () => const AddFriendsView(),
      binding: AddFriendsBinding(),
    ),
    GetPage(
      name: FamilyGraph,
      page: () => FamilyTreeStartPage(
        name: 'Your Name',
        imagePath: '',
        description: 'Family Tree',
      ),
    ),
    //searching
    GetPage(
      name: searching,
      page: () =>  SearchingPage(),
      binding: SearchingBinding(),
    ),
    GetPage(
      name: Drafts,
      page: () => const DraftsScreen(),
      binding: DraftsBinding(),
    ),
    GetPage(
      name: Favorites,
      page: () => FavoritesView(),
      binding: FavoritesBinding(),
    ),
  ];
}