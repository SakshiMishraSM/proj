// // lib/tree_circle/tree_circle_state.dart
// import 'package:get/get.dart';
// import 'package:flutter/material.dart';
//
// class TreeCircleState {
//   late final RxString nickname = ''.obs;
//   late final RxList<MenuOption> menuItems = <MenuOption>[
//     MenuOption(
//       label: 'Add\nGrandparents',
//       angle: -60,
//       icon: Icons.elderly_outlined,
//       color: const Color(0xFFDFD3FE),
//     ),
//     MenuOption(
//       label: 'Add\nParents',
//       angle: 0,
//       icon: Icons.family_restroom,
//       color: const Color(0xFFDFD3FE),
//     ),
//     MenuOption(
//       label: 'Add\nChild',
//       angle: 60,
//       icon: Icons.child_care_outlined,
//       color: const Color(0xFFDFD3FE),
//     ),
//     MenuOption(
//       label: 'Add\nSiblings',
//       angle: 120,
//       icon: Icons.people_outline,
//       color: const Color(0xFFDFD3FE),
//     ),
//     MenuOption(
//       label: 'Add\nSpouse',
//       angle: 180,
//       icon: Icons.favorite_border,
//       color: const Color(0xFFDFD3FE),
//     ),
//     MenuOption(
//       label: 'Delete',
//       angle: -120,
//       icon: Icons.delete_outline,
//       color: const Color(0xFFDFD3FE),
//     ),
//   ].obs;
// }
//
// class MenuOption {
//   final String label;
//   final double angle;
//   final IconData icon;
//   final Color color;
//
//   MenuOption({
//     required this.label,
//     required this.angle,
//     required this.icon,
//     required this.color,
//   });
// }

import 'package:get/get.dart';

class MenuOption {
  final String label;
  final String frameAsset;
  final String iconAsset;
  final double angle;
  final String direction;

  MenuOption({
    required this.label,
    required this.frameAsset,
    required this.iconAsset,
    required this.angle,
    required this.direction,
  });
}

class TreeCircleState {
  final RxString nickname = 'Jaismine'.obs;
  final List<MenuOption> menuItems = [
    MenuOption(
      label: 'Add Parents',
      frameAsset: 'assets/icons/treecircle/ne.svg',
      iconAsset: 'assets/icons/treecircle/parents.svg',
      angle: 300,
      direction: 'northeast',
    ),
    MenuOption(
      label: 'Add Child',
      frameAsset: 'assets/icons/treecircle/e.svg',
      iconAsset: 'assets/icons/treecircle/child.svg',
      angle: 0,
      direction: 'east',
    ),
    MenuOption(
      label: 'Add Siblings',
      frameAsset: 'assets/icons/treecircle/se.svg',
      iconAsset: 'assets/icons/treecircle/siblings.svg',
      angle: 60,
      direction: 'southeast',
    ),
    MenuOption(
      label: 'Add Partner',
      frameAsset: 'assets/icons/treecircle/sw.svg',
      iconAsset: 'assets/icons/treecircle/partner.svg',
      angle: 120,
      direction: 'southwest',
    ),
    MenuOption(
      label: 'Delete',
      frameAsset: 'assets/icons/treecircle/w.svg',
      iconAsset: 'assets/icons/treecircle/delete.svg',
      angle: 180,
      direction: 'west',
    ),
    MenuOption(
      label: 'Add Grandparents',
      frameAsset: 'assets/icons/treecircle/nw.svg',
      iconAsset: 'assets/icons/treecircle/grandparents.svg',
      angle: 240,
      direction: 'northwest',
    ),
  ];
}