import 'package:get/get.dart';

class CreateTreeState {
  final RxBool isOfficeColleaguesExpanded = false.obs;
  final RxBool isFriendsExpanded = false.obs;
  final RxBool isFamilyTreeExpanded = false.obs;
  final List<TreeOption> treeOptions = [
    TreeOption(
      title: 'Create Family Tree',
      icon: "assets/icons/Family.svg",
      route: '/family-tree',
    ),
    TreeOption(
      title: 'Office Colleagues',
      icon: 'assets/icons/Icons.svg',
      // route: '/office-colleagues',
      route: '/add-colleague',
    ),
    TreeOption(
      title: 'Friends',
      icon: 'assets/icons/Frame.svg',
      //route: '/friends',
      route: '/add-friend',
    ),
  ];
}

class TreeOption {
  final String title;
  final String icon;
  final String route;

  TreeOption({
    required this.title,
    required this.icon,
    required this.route,
  });
}
