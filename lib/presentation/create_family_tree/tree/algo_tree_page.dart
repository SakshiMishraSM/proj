import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:graphview/GraphView.dart';
import 'package:get/get.dart' hide Node;
import 'package:google_fonts/google_fonts.dart';
import 'package:nyota_user/presentation/create_family_tree/utils/family_member_node.dart';

class OrthogonalEdgeRenderer extends EdgeRenderer {
  @override
  void render(Canvas canvas, Graph graph, Paint paint) {
    debugPrint('OrthogonalEdgeRenderer - render');
    debugPrint('Graph: $graph');
    debugPrint('Paint: $paint');

    for (var edge in graph.edges) {
      var source = edge.source;
      var destination = edge.destination;

      var p1 = source.position;
      var p2 = destination.position;

      // Adjust positions to account for node sizes
      p1 = Offset(p1.dx + source.width! / 2, p1.dy + source.height!);
      p2 = Offset(p2.dx + destination.width! / 2, p2.dy);

      // For partner edges (horizontal connections)
      if (edge.paint?.color == Colors.red) {
        // Draw horizontal line at same level for partners
        double y = p1.dy - source.height!;
        canvas.drawLine(
            Offset(p1.dx, y),
            Offset(p2.dx, y),
            paint
              ..color = Colors.red
              ..strokeWidth = 2);
      }
      // For children of partners
      else if (hasPartner(graph, edge.source)) {
        // Draw connections from both parents
        double midY = (p1.dy + p2.dy) / 2;

        // Line from first parent
        var mainPath = Path()
          ..moveTo(p1.dx, p1.dy)
          ..lineTo(p1.dx, midY)
          ..lineTo(p2.dx, midY)
          ..lineTo(p2.dx, p2.dy);

        canvas.drawPath(
          mainPath,
          paint
            ..color = const Color(0xFF865AEE)
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke,
        );

        // Line from partner
        var partner = getPartner(graph, edge.source);
        if (partner != null) {
          var partnerP = partner.position;
          var partnerPath = Path()
            ..moveTo(
                partnerP.dx + partner.width! / 2, partnerP.dy + partner.height!)
            ..lineTo(partnerP.dx + partner.width! / 2, midY);

          canvas.drawPath(
            partnerPath,
            paint
              ..color = const Color(0xFF865AEE)
              ..strokeWidth = 2
              ..style = PaintingStyle.stroke,
          );
        }
      }
      // Regular parent-child or sibling connections
      else {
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

  bool hasPartner(Graph graph, Node node) {
    debugPrint('OrthogonalEdgeRenderer - hasPartner');
    debugPrint('Graph: $graph');
    debugPrint('Node: $node');

    return graph.edges.any((e) =>
    e.paint?.color == Colors.red &&
        (e.source == node || e.destination == node));
  }

  Node? getPartner(Graph graph, Node node) {
    debugPrint('OrthogonalEdgeRenderer - getPartner');
    debugPrint('Graph: $graph');
    debugPrint('Node: $node');

    var partnerEdge = graph.edges.firstWhereOrNull((e) =>
    e.paint?.color == Colors.red &&
        (e.source == node || e.destination == node));
    return partnerEdge != null
        ? (partnerEdge.source == node
        ? partnerEdge.destination
        : partnerEdge.source)
        : null;
  }
}

class AlgoTreePage extends StatefulWidget {
  final FamilyMemberNode rootMember;

  const AlgoTreePage({super.key, required this.rootMember});

  @override
  State<AlgoTreePage> createState() => _AlgoTreePageState();
}

class _AlgoTreePageState extends State<AlgoTreePage> {
  late Graph graph;
  late Map<String, Node> nodes;
  final nodeSize = const Size(150, 80);
  TransformationController? _transformationController;
  double currentScale = 1.0;

  @override
  void initState() {
    super.initState();
    graph = Graph()..isTree = false;
    nodes = {};
    _transformationController = TransformationController();
    _initializeGraph();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _centerView();
    });
  }

  @override
  void dispose() {
    _transformationController?.dispose();
    super.dispose();
  }

  void _initializeGraph() {
    debugPrint('_AlgoTreePageState - _initializeGraph');
    _addMemberNode(widget.rootMember);
    debugPrint('Graph: $graph');
    debugPrint('Nodes: $nodes');
  }

  Node _addMemberNode(FamilyMemberNode member) {
    debugPrint('_AlgoTreePageState - _addMemberNode');
    debugPrint('Member: $member');

    if (nodes.containsKey(member.id)) {
      return nodes[member.id]!;
    }

    final node = Node.Id(member.id);
    nodes[member.id] = node;
    graph.addNode(node);

    debugPrint('Added Node: $node');
    debugPrint('Graph: $graph');
    debugPrint('Nodes: $nodes');

    return node;
  }

  void _centerView([double scale = 1.0]) {
    debugPrint('_AlgoTreePageState - _centerView');
    debugPrint('Scale: $scale');

    if (nodes.isEmpty) return;

    final size = MediaQuery.of(context).size;
    currentScale = scale;

    final x = size.width / 2 - (nodeSize.width * scale / 2);
    final y = size.height / 3;

    final matrix = Matrix4.identity()
      ..translate(x, y)
      ..scale(scale);

    setState(() {
      _transformationController?.value = matrix;
    });

    debugPrint('Transformation Controller: $_transformationController');
  }

  void _showZoomOptions() {
    debugPrint('_AlgoTreePageState - _showZoomOptions');

    Get.dialog(
      AlertDialog(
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

  void _addRelation(String parentId, String childId, {bool isPartner = false}) {
    debugPrint('_AlgoTreePageState - _addRelation');
    debugPrint('Parent ID: $parentId');
    debugPrint('Child ID: $childId');
    debugPrint('Is Partner: $isPartner');

    try {
      if (nodes.containsKey(parentId) && nodes.containsKey(childId)) {
        if (isPartner) {
          // For partner relationships, set a custom edge
          graph.addEdge(
            nodes[parentId]!,
            nodes[childId]!,
            paint: Paint()
              ..color = Colors.red
              ..strokeWidth = 2,
          );

          // Force horizontal positioning for partners
          nodes[childId]!.position = Offset(
              nodes[parentId]!.position.dx + 200, // Fixed horizontal distance
              nodes[parentId]!.position.dy // Same vertical level
          );
        } else {
          // For parent-child relationships
          graph.addEdge(nodes[parentId]!, nodes[childId]!);

          // If this is adding a second parent, adjust position
          var existingParents = graph.edges
              .where((e) =>
          e.destination.key?.value == childId &&
              e.paint?.color != Colors.red)
              .length;

          if (existingParents > 1) {
            // Adjust position for second parent
            nodes[parentId]!.position = Offset(
                nodes[parentId]!.position.dx - 200, // Move left
                nodes[parentId]!.position.dy // Same level
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Error adding relation: $e');
      Get.snackbar(
        'Error',
        'Failed to add relation',
        backgroundColor: Colors.red.shade100,
      );
    }

    debugPrint('Graph: $graph');
    debugPrint('Nodes: $nodes');
  }

  void _addNewMember(FamilyMemberNode currentMember, String relation) {
    debugPrint('_AlgoTreePageState - _addNewMember');
    debugPrint('Current Member: $currentMember');
    debugPrint('Relation: $relation');

    final newMemberId = 'member_${DateTime.now().millisecondsSinceEpoch}';

    Get.dialog(
      AlertDialog(
        title: Text('Add New $relation'),
        content: TextField(
          decoration: const InputDecoration(labelText: 'Name'),
          onSubmitted: (name) {
            if (name.isNotEmpty) {
              setState(() {
                try {
                  final newMember = FamilyMemberNode(
                      id: newMemberId,
                      name: name,
                      imagePath: '',
                      relation: relation,
                      gender: 'unknown',
                      description: ' ');

                  final newNode = _addMemberNode(newMember);

                  switch (relation.toLowerCase()) {
                    case 'parent':
                    // Check if the member already has a parent
                      final existingParents = graph.edges
                          .where((edge) =>
                      edge.destination.key?.value == currentMember.id &&
                          edge.paint?.color != Colors.red)
                          .length;

                      _addRelation(newMemberId, currentMember.id);

                      // If this is the second parent, adjust position
                      if (existingParents > 0) {
                        nodes[newMemberId]!.position = Offset(
                            nodes[newMemberId]!.position.dx + 200, // Move right
                            nodes[newMemberId]!.position.dy // Same level
                        );
                      }
                      break;
                    case 'child':
                      _addRelation(currentMember.id, newMemberId);
                      break;
                    case 'partner':
                      _addRelation(currentMember.id, newMemberId,
                          isPartner: true);
                      break;
                    case 'sibling':
                      final parentEdges = graph.edges.where((edge) =>
                      edge.destination.key?.value == currentMember.id);
                      if (parentEdges.isNotEmpty) {
                        final parentNode = parentEdges.first.source;
                        _addRelation(parentNode.key!.value, newMemberId);
                      } else {
                        _addRelation(currentMember.id, newMemberId);
                      }
                      break;
                  }
                } catch (e) {
                  debugPrint('Error adding member: $e');
                  Get.snackbar(
                    'Error',
                    'Failed to add family member',
                    backgroundColor: Colors.red.shade100,
                  );
                }
              });
              Get.back();
            }
          },
        ),
      ),
    );
  }

  Widget _buildMemberNode(String id) {
    debugPrint('_AlgoTreePageState - _buildMemberNode');
    debugPrint('ID: $id');

    final member = widget.rootMember.id == id
        ? widget.rootMember
        : FamilyMemberNode(
        id: id,
        name: "$id",
        imagePath: '',
        relation: '',
        gender: '',
        description: '');

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFDFD3FE),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF865AEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      constraints: const BoxConstraints(
        minWidth: 100,
        maxWidth: 150,
        minHeight: 60,
        maxHeight: 80,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              member.name,
              style: GoogleFonts.quicksand(
                color: const Color(0xFF865AEE),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          //const SizedBox(height: 2),
          IconButton(
            icon: const Icon(Icons.person_add, size: 20),
            onPressed: () => _showAddMemberOptions(member),
            color: const Color(0xFF865AEE),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  void _showAddMemberOptions(FamilyMemberNode member) {
    debugPrint('_AlgoTreePageState - _showAddMemberOptions');
    debugPrint('Member: $member');

    Get.dialog(
      AlertDialog(
        title: const Text('Add Family Member'),
        backgroundColor: Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Add Parent'),
              onTap: () {
                Get.back();
                _addNewMember(member, 'Parent');
              },
            ),
            ListTile(
              title: const Text('Add Child'),
              onTap: () {
                Get.back();
                _addNewMember(member, 'Child');
              },
            ),
            ListTile(
              title: const Text('Add Partner'),
              onTap: () {
                Get.back();
                _addNewMember(member, 'Partner');
              },
            ),
            ListTile(
              title: const Text('Add Sibling'),
              onTap: () {
                Get.back();
                _addNewMember(member, 'Sibling');
              },
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('_AlgoTreePageState - build');
    final configuration = BuchheimWalkerConfiguration()
      ..siblingSeparation = 200
      ..levelSeparation = 150
      ..subtreeSeparation = 250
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
            'Family Tree',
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
        child: InteractiveViewer(
          transformationController: _transformationController,
          constrained: false,
          boundaryMargin: const EdgeInsets.all(500),
          minScale: 0.01,
          maxScale: 5.6,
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
    );
  }
}