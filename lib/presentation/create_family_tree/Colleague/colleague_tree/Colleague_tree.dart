import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart' hide Node;
import 'package:google_fonts/google_fonts.dart';
import 'package:graphview/GraphView.dart';
import 'package:nyota_user/presentation/create_family_tree/Colleague/colleague_tree/colleague_member.dart';
import 'package:nyota_user/presentation/create_family_tree/Colleague/edit_colleague_details/edit_colleague_details_view.dart';

import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class OrthogonalEdgeRenderer extends EdgeRenderer {
  @override
  void render(Canvas canvas, Graph graph, Paint paint) {
    for (var edge in graph.edges) {
      var source = edge.source;
      var destination = edge.destination;

      var p1 = source.position;
      var p2 = destination.position;

      p1 = Offset(p1.dx + source.width! / 2, p1.dy + source.height!);
      p2 = Offset(p2.dx + destination.width! / 2, p2.dy);

      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p1.dx, (p1.dy + p2.dy) / 2)
        ..lineTo(p2.dx, (p1.dy + p2.dy) / 2)
        ..lineTo(p2.dx, p2.dy);

      canvas.drawPath(
        path,
        paint
          ..color = const Color(0xFF865AEE)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }
  }
}

class CompanyTree extends StatefulWidget {
  final CompanyMember rootMember;

  const CompanyTree({Key? key, required this.rootMember}) : super(key: key);

  @override
  State<CompanyTree> createState() => _CompanyTreeState();
}

class _CompanyTreeState extends State<CompanyTree> {
  late Graph graph;
  late Map<String, Node> nodes;
  final nodeSize = const Size(145, 56);

  TransformationController? _transformationController;
  double currentScale = 1.0;

  // Store members in memory
  final Map<String, CompanyMember> members = {};

  final GlobalKey _globalKey = GlobalKey();
  Image? _previewImage;

  @override
  void initState() {
    super.initState();
    graph = Graph();
    nodes = {};
    _transformationController = TransformationController();

    // Initialize with root member
    members[widget.rootMember.id] = widget.rootMember;
    _initializeGraph();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _centerView();
    });
  }

  // @override
  // void dispose() {
  //   _transformationController?.dispose();
  //   super.dispose();
  // }

  Future<Uint8List?> _captureTreeAsImage() async {
    try {
      RenderRepaintBoundary boundary = _globalKey.currentContext!
          .findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(
          pixelRatio: 3.0); // Higher pixel ratio for better quality
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error capturing image: $e');
      Get.snackbar(
        'Error',
        'Failed to capture image',
        backgroundColor: Colors.red.shade100,
      );
      return null;
    }
  }

  Future<void> _saveImage(Uint8List imageBytes) async {
    try {
      // For Android, save to Pictures directory
      if (Platform.isAndroid) {
        final directory = Directory('/storage/emulated/0/Pictures/CompanyTree');
        // Create directory if it doesn't exist
        if (!await directory.exists()) {
          await directory.create(recursive: true);
        }

        final fileName =
            'company_tree_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File('${directory.path}/$fileName');
        await file.writeAsBytes(imageBytes);

        Get.snackbar(
          'Success',
          'Image saved to Pictures',
          colorText: Colors.green,
          backgroundColor: Colors.white,
          duration: const Duration(seconds: 3),
          snackPosition: SnackPosition.TOP,
        );
      } else {
        // For iOS, save to app documents directory
        final directory = await getApplicationDocumentsDirectory();
        final fileName =
            'company_tree_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File('${directory.path}/$fileName');
        await file.writeAsBytes(imageBytes);

        Get.snackbar(
          'Success',
          'Image saved successfully',
          colorText: Colors.green,
          backgroundColor: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('Error saving image: $e');
      Get.snackbar(
        'Error',
        'Failed to save image: ${e.toString()}',
        colorText: Colors.red,
        backgroundColor: Colors.white,
        duration: const Duration(seconds: 4),
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  void _showPreviewDialog() async {
    final imageBytes = await _captureTreeAsImage();
    if (imageBytes == null) return;

    setState(() {
      _previewImage = Image.memory(imageBytes);
    });

    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'Preview Image',
          style: GoogleFonts.quicksand(
            color: const Color(0xFF865AEE),
            fontWeight: FontWeight.w600,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                  maxWidth: MediaQuery.of(context).size.width * 0.8,
                ),
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: _previewImage!,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Zoom in/out to check image quality',
                style: GoogleFonts.quicksand(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: GoogleFonts.quicksand(
                color: Colors.grey,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _saveImage(imageBytes);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF865AEE),
            ),
            child: Text(
              'Save Image',
              style: GoogleFonts.quicksand(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _initializeGraph() {
    // Clear existing graph
    graph = Graph();
    nodes.clear();

    // Add root node first
    final rootNode = Node.Id(widget.rootMember.id);
    graph.addNode(rootNode);
    nodes[widget.rootMember.id] = rootNode;

    setState(() {});
  }

  void _rebuildGraph() {
    graph.nodes.clear();
    nodes.clear();

    // First add all nodes
    for (var member in members.values) {
      _addMemberNode(member);
    }

    // Then add all edges
    for (var member in members.values) {
      for (var childId in member.childrenIds) {
        final childMember = members[childId];
        if (childMember != null) {
          _addRelation(member.id, childId);
        }
      }
    }

    setState(() {});
  }

  Node _addMemberNode(CompanyMember member) {
    if (nodes.containsKey(member.id)) {
      return nodes[member.id]!;
    }

    final node = Node.Id(member.id);
    nodes[member.id] = node;
    graph.addNode(node);
    return node;
  }

  void _addRelation(String parentId, String childId) {
    try {
      if (nodes.containsKey(parentId) && nodes.containsKey(childId)) {
        graph.addEdge(nodes[parentId]!, nodes[childId]!);
      }
    } catch (e) {
      debugPrint('Error adding relation: $e');
      Get.snackbar(
        'Error',
        'Failed to add relation',
        backgroundColor: Colors.red.shade100,
      );
    }
  }

  void _centerView([double scale = 1.0]) {
    if (nodes.isEmpty) return;

    final size = MediaQuery.of(context).size;
    currentScale = scale;

    final x = size.width / 2 - (nodeSize.width * scale / 2);
    final y = size.height / 4;

    final matrix = Matrix4.identity()
      ..translate(x, y)
      ..scale(scale);

    setState(() {
      _transformationController?.value = matrix;
    });
  }

  void _showZoomOptions() {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Zoom Options'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Center (1x)'),
              onTap: () {
                Get.back();
                _centerView(1.0);
              },
            ),
            ListTile(
              title: const Text('Zoom Out (0.5x)'),
              onTap: () {
                Get.back();
                _centerView(0.5);
              },
            ),
            ListTile(
              title: const Text('Zoom Out (0.3x)'),
              onTap: () {
                Get.back();
                _centerView(0.3);
              },
            ),
            ListTile(
              title: const Text('Zoom Out (0.1x)'),
              onTap: () {
                Get.back();
                _centerView(0.1);
              },
            ),
          ],
        ),
      ),
    );
  }

  // void _editMemberDetails(CompanyMember member) {
  //   final nameController = TextEditingController(text: member.name);
  //   final descriptionController =
  //       TextEditingController(text: member.description);
  //   String selectedGender = member.gender.isNotEmpty ? member.gender : 'Male';
  //
  //   Get.dialog(
  //     AlertDialog(
  //       backgroundColor: Colors.white,
  //       title: const Text('Edit Member Details'),
  //       content: StatefulBuilder(
  //         builder: (context, setState) {
  //           return SingleChildScrollView(
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 TextField(
  //                   controller: nameController,
  //                   decoration: const InputDecoration(
  //                     labelText: 'Name',
  //                     border: OutlineInputBorder(),
  //                   ),
  //                 ),
  //                 const SizedBox(height: 16),
  //                 Container(
  //                   color: Colors.white,
  //                   child: DropdownButtonFormField<String>(
  //                     value: selectedGender,
  //                     decoration: const InputDecoration(
  //                       labelText: 'Gender',
  //                       border: OutlineInputBorder(),
  //                     ),
  //                     items: ['Male', 'Female', 'Other']
  //                         .map(
  //                             (g) => DropdownMenuItem(value: g, child: Text(g)))
  //                         .toList(),
  //                     onChanged: (value) {
  //                       setState(() => selectedGender = value!);
  //                     },
  //                   ),
  //                 ),
  //                 const SizedBox(height: 16),
  //                 TextField(
  //                   controller: descriptionController,
  //                   decoration: const InputDecoration(
  //                     labelText: 'Title',
  //                     border: OutlineInputBorder(),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           );
  //         },
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Get.back(),
  //           child: const Text('Cancel'),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             if (nameController.text.isNotEmpty) {
  //               member.name = nameController.text;
  //               member.gender = selectedGender;
  //               member.description = descriptionController.text;
  //               setState(() {
  //                 _rebuildGraph();
  //               });
  //               Get.back();
  //             }
  //           },
  //           child: const Text('Save'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // void _showAddMemberOptions(CompanyMember member) {
  //   const purpleTextStyle = TextStyle(
  //     color: Color.fromRGBO(134, 90, 238, 1),
  //   );
  //
  //   Get.dialog(
  //     AlertDialog(
  //       backgroundColor: Colors.white,
  //       title: Text('Add Company Employees', style: purpleTextStyle),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           ListTile(
  //             title: Text('Add Senior', style: purpleTextStyle),
  //             onTap: () {
  //               Get.back();
  //               _addNewMember(member, 'Senior', true);
  //             },
  //           ),
  //           ListTile(
  //             title: Text('Add Junior', style: purpleTextStyle),
  //             onTap: () {
  //               Get.back();
  //               _addNewMember(member, 'Junior', false);
  //             },
  //           ),
  //           ListTile(
  //             title: Text('Add Colleague', style: purpleTextStyle),
  //             onTap: () {
  //               Get.back();
  //               _addNewMember(member, 'Colleague', false);
  //             },
  //           ),
  //           ListTile(
  //             title: Text('Edit Details', style: purpleTextStyle),
  //             onTap: () {
  //               Get.back(); // Close the dialog
  //               Get.to(() => EditColleagueDetailsView(
  //                     existingName: member.name,
  //                     existingImagePath: member.imagePath,
  //                     existingDescription: member.description,
  //                     onSave: (updatedData) {
  //                       setState(() {
  //                         member.name = updatedData['name'];
  //                         member.imagePath = updatedData['imagePath'];
  //                         member.description = updatedData['description'];
  //                         _rebuildGraph();
  //                       });
  //                     },
  //                   ));
  //             },
  //           ),
  //           if (member.id != widget.rootMember.id)
  //             ListTile(
  //               title:
  //                   const Text('Delete', style: TextStyle(color: Colors.red)),
  //               onTap: () {
  //                 Get.back();
  //                 _showDeleteConfirmation(member);
  //               },
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  void _showAddMemberOptions(CompanyMember member) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF865AEE).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.people_alt_rounded,
                      color: Color(0xFF865AEE),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Manage Team',
                    style: GoogleFonts.quicksand(
                      color: const Color(0xFF865AEE),
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Options List
              _buildOptionTile(
                icon: Icons.arrow_upward_rounded,
                title: 'Add Senior',
                //subtitle: 'Add a senior team member',
                onTap: () {
                  Get.back();
                  _addNewMember(member, 'Senior', true);
                },
              ),
              _buildDivider(),
              _buildOptionTile(
                icon: Icons.arrow_downward_rounded,
                title: 'Add Junior',
                //subtitle: 'Add a junior team member',
                onTap: () {
                  Get.back();
                  _addNewMember(member, 'Junior', false);
                },
              ),
              _buildDivider(),
              _buildOptionTile(
                icon: Icons.group_add_rounded,
                title: 'Add Colleague',
                //subtitle: 'Add a colleague at same level',
                onTap: () {
                  Get.back();
                  _addNewMember(member, 'Colleague', false);
                },
              ),
              _buildDivider(),
              _buildOptionTile(
                icon: Icons.edit_rounded,
                title: 'Edit Details',
                //subtitle: 'Modify member information',
                onTap: () {
                  Get.back();
                  Get.to(() => EditColleagueDetailsView(
                        existingName: member.name,
                        existingImagePath: member.imagePath,
                        existingDescription: member.description,
                        onSave: (updatedData) {
                          setState(() {
                            member.name = updatedData['name'];
                            member.imagePath = updatedData['imagePath'];
                            member.description = updatedData['description'];
                            _rebuildGraph();
                          });
                        },
                      ));
                },
              ),

              // Delete Option (if not root)
              if (member.id != widget.rootMember.id) ...[
                _buildDivider(),
                _buildOptionTile(
                  icon: Icons.delete_outline_rounded,
                  title: 'Delete Member',
                  //subtitle: 'Remove this team member',
                  isDestructive: true,
                  onTap: () {
                    Get.back();
                    _showDeleteConfirmation(member);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      transitionCurve: Curves.easeInOutCubic,
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    //required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? Colors.red : const Color(0xFF865AEE);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.quicksand(
                      color: color,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // Text(
                  //   subtitle,
                  //   style: GoogleFonts.quicksand(
                  //     color: Colors.grey[600],
                  //     fontSize: 13,
                  //   ),
                  // ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: color.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Divider(
        color: Colors.grey[200],
        height: 1,
      ),
    );
  }

  // void _editMemberDetails(CompanyMember member) {
  //   // Handle edit functionality here if needed
  //   // Or navigate to EditDetailsView with proper parameters
  // }

  void _showDeleteConfirmation(CompanyMember member) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Confirm Delete',
          style: TextStyle(color: Color.fromRGBO(134, 90, 238, 1)),
        ),
        content: const Text(
          'Are you sure you want to delete this member?',
          style: TextStyle(color: Color.fromRGBO(134, 90, 238, 1)),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color.fromRGBO(134, 90, 238, 1)),
            ),
          ),
          TextButton(
            onPressed: () {
              // Remove the member and its subtree
              _deleteNodeAndSubtree(member);
              Get.back();
              setState(() {
                _rebuildGraph();
              });
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteNodeAndSubtree(CompanyMember member) {
    // First remove all children recursively
    List<String> childrenToRemove = List.from(member.childrenIds);
    for (var childId in childrenToRemove) {
      var child = members[childId];
      if (child != null) {
        _deleteNodeAndSubtree(child);
      }
    }

    // Remove this member from its parent's children list
    for (var parentMember in members.values) {
      parentMember.childrenIds.remove(member.id);
    }

    // Finally remove the member itself
    members.remove(member.id);
  }

  void _addNewMember(
      CompanyMember currentMember, String relation, bool isSenior) {
    final nameController = TextEditingController();
    final titleController = TextEditingController();
    String selectedGender = 'Male';

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    const Icon(
                      Icons.person_add,
                      color: Color(0xFF865AEE),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Add New $relation',
                      style: GoogleFonts.quicksand(
                        color: const Color(0xFF865AEE),
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Name Field
                Text(
                  'Name',
                  style: GoogleFonts.quicksand(
                    color: Colors.grey[700],
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    hintText: 'Enter full name',
                    hintStyle: GoogleFonts.quicksand(color: Colors.grey),
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF865AEE)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Gender Selection
                Text(
                  'Gender',
                  style: GoogleFonts.quicksand(
                    color: Colors.grey[700],
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                StatefulBuilder(
                  builder: (context, setState) => GenderSelector(
                    value: selectedGender,
                    onChanged: (value) {
                      setState(() => selectedGender = value);
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Title Field
                Text(
                  'Title',
                  style: GoogleFonts.quicksand(
                    color: Colors.grey[700],
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: 'Enter position/title',
                    hintStyle: GoogleFonts.quicksand(color: Colors.grey),
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF865AEE)),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.quicksand(
                          color: Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () {
                        if (nameController.text.isNotEmpty) {
                          // Your existing add member logic
                          final newMemberId =
                              'member_${DateTime.now().millisecondsSinceEpoch}';
                          final newMember = CompanyMember(
                            id: newMemberId,
                            name: nameController.text,
                            relation: relation,
                            title: titleController.text,
                            gender: selectedGender,
                            description: '',
                            childrenIds: [],
                            imagePath: '',
                          );

                          final newNode = Node.Id(newMemberId);

                          setState(() {
                            graph.addNode(newNode);
                            nodes[newMemberId] = newNode;
                            members[newMemberId] = newMember;

                            if (relation == 'Colleague') {
                              Node? parentNode;
                              for (var edge in graph.edges) {
                                if (edge.destination.key?.value ==
                                    currentMember.id) {
                                  parentNode = edge.source;
                                  break;
                                }
                              }

                              if (parentNode != null) {
                                graph.addEdge(parentNode, newNode);
                              } else {
                                graph.addEdge(
                                    nodes[widget.rootMember.id]!, newNode);
                              }
                            } else if (isSenior) {
                              graph.addEdge(newNode, nodes[currentMember.id]!);
                            } else {
                              graph.addEdge(nodes[currentMember.id]!, newNode);
                            }
                          });

                          Get.back();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF865AEE),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Add Member',
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // void _addNewMember(
  //     CompanyMember currentMember, String relation, bool isSenior) {
  //   final nameController = TextEditingController();
  //   final titleController = TextEditingController();
  //   String selectedGender = 'Male';
  //
  //   Get.dialog(
  //     AlertDialog(
  //       backgroundColor: Colors.white,
  //       title: Text('Add New $relation'),
  //       content: StatefulBuilder(
  //         builder: (context, setDialogState) {
  //           return SingleChildScrollView(
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 TextField(
  //                   controller: nameController,
  //                   decoration: const InputDecoration(
  //                     labelText: 'Name',
  //                     border: OutlineInputBorder(),
  //                   ),
  //                 ),
  //                 const SizedBox(height: 16),
  //                 Container(
  //                   color: Colors.white,
  //                   child: DropdownButtonFormField<String>(
  //                     value: selectedGender,
  //                     decoration: const InputDecoration(
  //                       labelText: 'Gender',
  //                       border: OutlineInputBorder(),
  //                     ),
  //                     items: ['Male', 'Female', 'Other']
  //                         .map(
  //                             (g) => DropdownMenuItem(value: g, child: Text(g)))
  //                         .toList(),
  //                     onChanged: (value) {
  //                       setDialogState(() => selectedGender = value!);
  //                     },
  //                   ),
  //                 ),
  //                 const SizedBox(height: 16),
  //                 TextField(
  //                   controller: titleController,
  //                   decoration: const InputDecoration(
  //                     labelText: 'Title',
  //                     border: OutlineInputBorder(),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           );
  //         },
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Get.back(),
  //           child: const Text('Cancel'),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             if (nameController.text.isNotEmpty) {
  //               final newMemberId =
  //                   'member_${DateTime.now().millisecondsSinceEpoch}';
  //               final newMember = CompanyMember(
  //                 id: newMemberId,
  //                 name: nameController.text,
  //                 relation: relation,
  //                 title: titleController.text,
  //                 gender: selectedGender,
  //                 description: '',
  //                 childrenIds: [],
  //                 imagePath: '',
  //               );
  //
  //               final newNode = Node.Id(newMemberId);
  //
  //               setState(() {
  //                 graph.addNode(newNode);
  //                 nodes[newMemberId] = newNode;
  //                 members[newMemberId] = newMember;
  //
  //                 // Find the parent node for proper hierarchy
  //                 if (relation == 'Colleague') {
  //                   // For colleagues, find the parent of current member
  //                   Node? parentNode;
  //                   for (var edge in graph.edges) {
  //                     if (edge.destination.key?.value == currentMember.id) {
  //                       parentNode = edge.source;
  //                       break;
  //                     }
  //                   }
  //
  //                   if (parentNode != null) {
  //                     // Add new node as child of the same parent (making it a sibling)
  //                     graph.addEdge(parentNode, newNode);
  //                   } else {
  //                     // If no parent found, add as child of root
  //                     graph.addEdge(nodes[widget.rootMember.id]!, newNode);
  //                   }
  //                 } else if (isSenior) {
  //                   // For senior, make current member a child of new member
  //                   graph.addEdge(newNode, nodes[currentMember.id]!);
  //                 } else {
  //                   // For junior, make new member a child of current member
  //                   graph.addEdge(nodes[currentMember.id]!, newNode);
  //                 }
  //               });
  //
  //               Get.back();
  //             }
  //           },
  //           child: const Text('Add'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildMemberNode(String id) {
    final member = members[id];
    if (member == null) return Container();

    final backgroundColor = member.gender == 'Female'
        ? const Color.fromRGBO(223, 211, 254, 1)
        : const Color.fromRGBO(238, 228, 254, 1);

    return Container(
      width: 145,
      height: 56,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            //color: const Color.fromRGBO(223, 211, 254, 1),
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              //color: const Color.fromRGBO(223, 211, 254, 1),
              color: backgroundColor,
              width: 1,
            ),
          ),
          child: InkWell(
            onTap: () => _showAddMemberOptions(member),
            splashFactory: InkRipple.splashFactory,
            splashColor: const Color.fromRGBO(134, 90, 238, 0.2),
            highlightColor: const Color.fromRGBO(134, 90, 238, 0.1),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      //color: const Color.fromRGBO(223, 211, 254, 1),
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Image.asset(
                      member.gender == 'Female'
                          ? 'assets/icons/female.png'
                          : 'assets/icons/male.png',
                      fit: BoxFit.contain,
                    ),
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
                            member.name,
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFF865AEE),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          member.title,
                          style: GoogleFonts.quicksand(
                            color: Colors.grey.shade900,
                            fontSize: 14,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final configuration = BuchheimWalkerConfiguration()
      ..siblingSeparation = 100
      ..levelSeparation = 75
      ..subtreeSeparation = 125
      ..orientation = BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM;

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
            'Company Tree',
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.zoom_out_map, color: Colors.white),
              onPressed: _showZoomOptions,
            ),
            IconButton(
              icon: const Icon(Icons.save_alt, color: Colors.white),
              onPressed: _showPreviewDialog,
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: RepaintBoundary(
          key: _globalKey,
          child: InteractiveViewer(
            transformationController: _transformationController,
            constrained: false,
            boundaryMargin: const EdgeInsets.all(500),
            minScale: 0.01,
            maxScale: 5.6,
            child: Center(
              child: GraphView(
                graph: graph,
                algorithm: BuchheimWalkerAlgorithm(
                  configuration,
                  OrthogonalEdgeRenderer(),
                ),
                paint: Paint()
                  ..color = const Color(0xFF865AEE)
                  ..strokeWidth = 2
                  ..style = PaintingStyle.stroke,
                builder: (Node node) {
                  return _buildMemberNode(node.key?.value as String);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GenderSelector extends StatelessWidget {
  final String value;
  final Function(String) onChanged;

  const GenderSelector({
    Key? key,
    required this.value,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildGenderOption('Male', Icons.male, value == 'Male'),
          _buildGenderOption('Female', Icons.female, value == 'Female'),
          _buildGenderOption('Other', Icons.person_outline, value == 'Other'),
        ],
      ),
    );
  }

  Widget _buildGenderOption(String gender, IconData icon, bool isSelected) {
    return InkWell(
      onTap: () => onChanged(gender),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEEE6FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF865AEE) : Colors.grey[600],
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              gender,
              style: GoogleFonts.quicksand(
                color: isSelected ? const Color(0xFF865AEE) : Colors.grey[800],
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: const Color(0xFF865AEE),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
