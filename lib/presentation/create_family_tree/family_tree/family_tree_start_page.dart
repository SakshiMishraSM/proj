// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:nyota_tree/temp/temp_tree_page.dart';
//
// class FamilyTreeStartPage extends StatelessWidget {
//   final String name;
//   final String imagePath;
//   final String description;
//
//   FamilyTreeStartPage({
//     Key? key,
//     required this.name,
//     required this.imagePath,
//     required this.description,
//   }) : super(key: key);
//
//   void _handleMemberTap(String name, String imagePath, String description) {
//     Get.to(() => TempTreePage(
//           name: name,
//           imagePath: imagePath,
//           description: description,
//         ));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFA98BF3),
//       // Changed to match app bar color
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(90.0),
//         child: AppBar(
//           elevation: 0,
//           backgroundColor: const Color(0xFFA98BF3),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back, color: Colors.white),
//             onPressed: () => Get.back(),
//           ),
//           title: Text(
//             'Family Tree',
//             style: GoogleFonts.quicksand(
//               color: Colors.white,
//               fontSize: 20,
//               fontWeight: FontWeight.w500,
//               height: 1.0,
//             ),
//           ),
//         ),
//       ),
//       body: Center(
//         child: Container(
//           width: double.infinity,
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.only(
//               topLeft: Radius.circular(30),
//               topRight: Radius.circular(30),
//             ),
//           ),
//           child: Stack(
//             children: [
//               Positioned(
//                 top: 219,
//                 left: 130,
//                 child: Material(
//                   color: Colors.transparent,
//                   child: Ink(
//                     decoration: BoxDecoration(
//                       color: const Color.fromRGBO(223, 211, 254, 1),
//                       borderRadius: BorderRadius.horizontal(),
//                       border: Border.all(
//                         color: const Color.fromRGBO(223, 211, 254, 1),
//                         width: 1,
//                       ),
//                     ),
//                     child: InkWell(
//                       onTap: () {
//                         Get.to(TempTreePage(
//                           name: name,
//                           imagePath: imagePath,
//                           description: description,
//                         ));
//                       },
//                       splashFactory: InkRipple.splashFactory,
//                       splashColor: const Color.fromRGBO(134, 90, 238, 0.2),
//                       // Purple with opacity
//                       highlightColor: const Color.fromRGBO(134, 90, 238, 0.1),
//                       // Lighter purple for highlight
//                       borderRadius: BorderRadius.circular(4),
//                       child: Container(
//                         width: 145,
//                         height: 56,
//                         padding: const EdgeInsets.all(4),
//                         child: Row(
//                           children: [
//                             Container(
//                               width: 48,
//                               height: 48,
//                               decoration: BoxDecoration(
//                                 color: const Color.fromRGBO(223, 211, 254, 1),
//                                 image: imagePath.isNotEmpty
//                                     ? DecorationImage(
//                                         image: FileImage(File(imagePath)),
//                                         fit: BoxFit.cover,
//                                       )
//                                     : null,
//                               ),
//                               child: imagePath.isEmpty
//                                   ? Icon(
//                                       Icons.person,
//                                       size: 40,
//                                       color: Colors.grey.shade700,
//                                     )
//                                   : null,
//                             ),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   FittedBox(
//                                     fit: BoxFit.scaleDown,
//                                     child: Text(
//                                       name,
//                                       style: GoogleFonts.quicksand(
//                                         color: const Color(0xFF865AEE),
//                                         fontSize: 14,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                   ),
//                                   Text(
//                                     'My Self',
//                                     style: GoogleFonts.quicksand(
//                                       color: Colors.grey.shade700,
//                                       fontSize: 12,
//                                     ),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:nyota_tree/temp/temp_tree_page.dart';
// import 'package:nyota_tree/tree/family_tree_screen.dart';
// import 'package:nyota_tree/utils/family_member_node.dart';
//
// class FamilyTreeStartPage extends StatelessWidget {
//   final String name;
//   final String imagePath;
//   final String description;
//
//   const FamilyTreeStartPage({
//     Key? key,
//     required this.name,
//     required this.imagePath,
//     required this.description,
//   }) : super(key: key);
//
//   // void _handleMemberTap(String name, String imagePath, String description) {
//   //   Get.to(() => TempTreePage(
//   //     name: name,
//   //     imagePath: imagePath,
//   //     description: description,
//   //   ));
//   // }
//   void _handleMemberTap(String name, String imagePath, String description) {
//     // ✅ Create the root member
//     FamilyMemberNode rootMember = FamilyMemberNode(
//       id: 'root',
//       name: name,
//       imagePath: imagePath,
//       relation: 'Self',
//     );
//
//     // ✅ Pass `rootMember` into TempTreePage
//     Get.to(() => TempTreePage(
//       rootMember: rootMember,
//       name: rootMember.name,
//       imagePath: rootMember.imagePath,
//       description: description,
//     ));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFA98BF3),
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(90.0),
//         child: AppBar(
//           elevation: 0,
//           backgroundColor: const Color(0xFFA98BF3),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back, color: Colors.white),
//             onPressed: () => Get.back(),
//           ),
//           title: Text(
//             'Family Tree',
//             style: GoogleFonts.quicksand(
//               color: Colors.white,
//               fontSize: 20,
//               fontWeight: FontWeight.w500,
//               height: 1.0,
//             ),
//           ),
//         ),
//       ),
//       body: Container(
//         width: double.infinity,
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(30),
//             topRight: Radius.circular(30),
//           ),
//         ),
//         child: Center( // Wrap Stack with Center
//           child: Stack(
//             alignment: Alignment.center, // Center align the stack's children
//             children: [
//               Material(
//                 color: Colors.transparent,
//                 child: Ink(
//                   decoration: BoxDecoration(
//                     color: const Color.fromRGBO(223, 211, 254, 1),
//                     borderRadius: BorderRadius.circular(8), // Added rounded corners
//                     border: Border.all(
//                       color: const Color.fromRGBO(223, 211, 254, 1),
//                       width: 1,
//                     ),
//                   ),
//                   // child: InkWell(
//                   //   onTap: () {
//                   //     Get.to(() => TempTreePage(
//                   //       name: name,
//                   //       imagePath: imagePath,
//                   //       description: description,
//                   //     ));
//                   //   },
//                   //   splashFactory: InkRipple.splashFactory,
//                   //   splashColor: const Color.fromRGBO(134, 90, 238, 0.2),
//                   //   highlightColor: const Color.fromRGBO(134, 90, 238, 0.1),
//                   //   borderRadius: BorderRadius.circular(8),
//                   //   child: Container(
//                   //     width: 145,
//                   //     height: 56,
//                   //     padding: const EdgeInsets.all(4),
//                   //     child: Row(
//                   //       children: [
//                   //         Container(
//                   //           width: 48,
//                   //           height: 48,
//                   //           decoration: BoxDecoration(
//                   //             color: const Color.fromRGBO(223, 211, 254, 1),
//                   //             borderRadius: BorderRadius.circular(4),
//                   //             image: imagePath.isNotEmpty
//                   //                 ? DecorationImage(
//                   //               image: FileImage(File(imagePath)),
//                   //               fit: BoxFit.cover,
//                   //             )
//                   //                 : null,
//                   //           ),
//                   //           child: imagePath.isEmpty
//                   //               ? Icon(
//                   //             Icons.person,
//                   //             size: 40,
//                   //             color: Colors.grey.shade700,
//                   //           )
//                   //               : null,
//                   //         ),
//                   //         const SizedBox(width: 10),
//                   //         Expanded(
//                   //           child: Column(
//                   //             crossAxisAlignment: CrossAxisAlignment.start,
//                   //             mainAxisAlignment: MainAxisAlignment.center,
//                   //             children: [
//                   //               FittedBox(
//                   //                 fit: BoxFit.scaleDown,
//                   //                 child: Text(
//                   //                   name,
//                   //                   style: GoogleFonts.quicksand(
//                   //                     color: const Color(0xFF865AEE),
//                   //                     fontSize: 14,
//                   //                     fontWeight: FontWeight.w600,
//                   //                   ),
//                   //                 ),
//                   //               ),
//                   //               Text(
//                   //                 'My Self',
//                   //                 style: GoogleFonts.quicksand(
//                   //                   color: Colors.grey.shade700,
//                   //                   fontSize: 12,
//                   //                 ),
//                   //                 maxLines: 1,
//                   //                 overflow: TextOverflow.ellipsis,
//                   //               ),
//                   //             ],
//                   //           ),
//                   //         ),
//                   //       ],
//                   //     ),
//                   //   ),
//                   // ),
//                   child: InkWell(
//                     onTap: () {
//
//                       FamilyMemberNode rootMember = FamilyMemberNode(
//                         id: 'root',
//                         name: name,
//                         imagePath: imagePath,
//                         relation: 'Self',
//                       );
//
//                         // Get.to(FamilyTreeScreen());
//                       Get.to(() => TempTreePage(
//                         rootMember: rootMember,
//                         name: rootMember.name,
//                         imagePath: rootMember.imagePath,
//                         description: description,
//                       ));
//                     },
//                     splashFactory: InkRipple.splashFactory,
//                     splashColor: const Color.fromRGBO(134, 90, 238, 0.2),
//                     highlightColor: const Color.fromRGBO(134, 90, 238, 0.1),
//                     borderRadius: BorderRadius.circular(8),
//                     child: Container(
//                       width: 145,
//                       height: 56,
//                       padding: const EdgeInsets.all(4),
//                       child: Row(
//                         children: [
//                           Container(
//                             width: 48,
//                             height: 48,
//                             decoration: BoxDecoration(
//                               color: const Color.fromRGBO(223, 211, 254, 1),
//                               borderRadius: BorderRadius.circular(4),
//                               image: imagePath.isNotEmpty
//                                   ? DecorationImage(
//                                 image: FileImage(File(imagePath)),
//                                 fit: BoxFit.cover,
//                               )
//                                   : null,
//                             ),
//                             child: imagePath.isEmpty
//                                 ? Icon(
//                               Icons.person,
//                               size: 40,
//                               color: Colors.grey.shade700,
//                             )
//                                 : null,
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 FittedBox(
//                                   fit: BoxFit.scaleDown,
//                                   child: Text(
//                                     name,
//                                     style: GoogleFonts.quicksand(
//                                       color: const Color(0xFF865AEE),
//                                       fontSize: 14,
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 ),
//                                 Text(
//                                   'My Self',
//                                   style: GoogleFonts.quicksand(
//                                     color: Colors.grey.shade700,
//                                     fontSize: 12,
//                                   ),
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//----------------------------------------------------------

// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:nyota_tree/tree/graph/family_tree_graph.dart';
// import 'package:nyota_tree/tree/tree/algo_tree_page.dart';
// import 'package:nyota_tree/utils/family_member_node.dart';
// // Import the new FamilyTreeGraph
// //import 'package:nyota_tree/tree/family_tree_graph.dart'; // Create this file path
//
// class FamilyTreeStartPage extends StatelessWidget {
//   final String name;
//   final String imagePath;
//   final String description;
//
//   const FamilyTreeStartPage({
//     Key? key,
//     required this.name,
//     required this.imagePath,
//     required this.description,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFA98BF3),
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(90.0),
//         child: AppBar(
//           elevation: 0,
//           backgroundColor: const Color(0xFFA98BF3),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back, color: Colors.white),
//             onPressed: () => Get.back(),
//           ),
//           title: Text(
//             'Family Tree',
//             style: GoogleFonts.quicksand(
//               color: Colors.white,
//               fontSize: 20,
//               fontWeight: FontWeight.w500,
//               height: 1.0,
//             ),
//           ),
//         ),
//       ),
//       body: Container(
//         width: double.infinity,
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(30),
//             topRight: Radius.circular(30),
//           ),
//         ),
//         child: Center(
//           child: Material(
//             color: Colors.transparent,
//             child: Ink(
//               decoration: BoxDecoration(
//                 color: const Color.fromRGBO(223, 211, 254, 1),
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(
//                   color: const Color.fromRGBO(223, 211, 254, 1),
//                   width: 1,
//                 ),
//               ),
//               child: InkWell(
//                 onTap: () {
//                   // Create root member
//                   FamilyMemberNode rootMember = FamilyMemberNode(
//                       id: 'root',
//                       name: name,
//                       imagePath: imagePath,
//                       relation: 'Self',
//                       gender: 'male'
//                   );
//                   // Navigate to FamilyTreeGraph
//                   Get.to(() => Scaffold(
//                     backgroundColor: const Color(0xFFA98BF3),
//                     appBar: PreferredSize(
//                       preferredSize: const Size.fromHeight(90.0),
//                       child: AppBar(
//                         elevation: 0,
//                         backgroundColor: const Color(0xFFA98BF3),
//                         leading: IconButton(
//                           icon: const Icon(Icons.arrow_back, color: Colors.white),
//                           onPressed: () => Get.back(),
//                         ),
//                         title: Text(
//                           'Family Tree Graph',
//                           style: GoogleFonts.quicksand(
//                             color: Colors.white,
//                             fontSize: 20,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                     ),
//                     body: Container(
//                       decoration: const BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.only(
//                           topLeft: Radius.circular(30),
//                           topRight: Radius.circular(30),
//                         ),
//                       ),
//
//                       // child: FamilyTreeGraph(
//                       //   rootMember: rootMember,
//                       //   onMemberTap: (member) {
//                       //     // Handle member tap
//                       //     Get.dialog(
//                       //       AlertDialog(
//                       //         title: Text(member.name),
//                       //         content: Text('Relation: ${member.relation}'),
//                       //         actions: [
//                       //           TextButton(
//                       //             onPressed: () => Get.back(),
//                       //             child: const Text('Close'),
//                       //           ),
//                       //         ],
//                       //       ),
//                       //     );
//                       //   },
//                       // ),
//                     ),
//                   ));
//                 },
//                 splashFactory: InkRipple.splashFactory,
//                 splashColor: const Color.fromRGBO(134, 90, 238, 0.2),
//                 highlightColor: const Color.fromRGBO(134, 90, 238, 0.1),
//                 borderRadius: BorderRadius.circular(8),
//                 child: Container(
//                   width: 145,
//                   height: 56,
//                   padding: const EdgeInsets.all(4),
//                   child: Row(
//                     children: [
//                       Container(
//                         width: 48,
//                         height: 48,
//                         decoration: BoxDecoration(
//                           color: const Color.fromRGBO(223, 211, 254, 1),
//                           borderRadius: BorderRadius.circular(4),
//                           image: imagePath.isNotEmpty
//                               ? DecorationImage(
//                             image: FileImage(File(imagePath)),
//                             fit: BoxFit.cover,
//                           )
//                               : null,
//                         ),
//                         child: imagePath.isEmpty
//                             ? Icon(
//                           Icons.person,
//                           size: 40,
//                           color: Colors.grey.shade700,
//                         )
//                             : null,
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             FittedBox(
//                               fit: BoxFit.scaleDown,
//                               child: Text(
//                                 name,
//                                 style: GoogleFonts.quicksand(
//                                   color: const Color(0xFF865AEE),
//                                   fontSize: 14,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                             ),
//                             Text(
//                               'My Self',
//                               style: GoogleFonts.quicksand(
//                                 color: Colors.grey.shade700,
//                                 fontSize: 12,
//                               ),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//--------------------------------------------------------------------
//---------------------------------------------------------------------

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/presentation/create_family_tree/tree/algo_tree_page.dart';
import 'package:nyota_user/presentation/create_family_tree/utils/family_member_node.dart';

class FamilyTreeStartPage extends StatelessWidget {
  final String name;
  final String imagePath;
  final String description;

  const FamilyTreeStartPage({
    Key? key,
    required this.name,
    required this.imagePath,
    required this.description,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA98BF3),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          elevation: 0,
          backgroundColor: const Color(0xFFA98BF3),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: Text(
            'Family Tree',
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
              height: 1.0,
            ),
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                color: const Color.fromRGBO(223, 211, 254, 1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color.fromRGBO(223, 211, 254, 1),
                  width: 1,
                ),
              ),
              child: InkWell(
                onTap: () {
                  // Create root member
                  FamilyMemberNode rootMember = FamilyMemberNode(
                      id: 'root',
                      name: name,
                      imagePath: imagePath,
                      relation: 'Self',
                      gender: 'male',
                      description: '');
                  // Navigate to AlgoTreePage
                  Get.to(() => AlgoTreePage(rootMember: rootMember));
                  // Get.to(() => FamilyTreeView());
                },
                splashFactory: InkRipple.splashFactory,
                splashColor: const Color.fromRGBO(134, 90, 238, 0.2),
                highlightColor: const Color.fromRGBO(134, 90, 238, 0.1),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 145,
                  height: 56,
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(223, 211, 254, 1),
                          borderRadius: BorderRadius.circular(4),
                          image: imagePath.isNotEmpty
                              ? DecorationImage(
                                  image: FileImage(File(imagePath)),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: imagePath.isEmpty
                            ? Icon(
                                Icons.person,
                                size: 40,
                                color: Colors.grey.shade700,
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                name,
                                style: GoogleFonts.quicksand(
                                  color: const Color(0xFF865AEE),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              'My Self',
                              style: GoogleFonts.quicksand(
                                color: Colors.grey.shade700,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}