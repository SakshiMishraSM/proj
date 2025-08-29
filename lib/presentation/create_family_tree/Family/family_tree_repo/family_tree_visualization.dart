import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart' hide Node;
import 'package:google_fonts/google_fonts.dart';
import 'package:graphview/GraphView.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree/personModel.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/api_configs.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_dialogs.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_utils.dart';
import 'package:nyota_user/presentation/create_family_tree/Family/family_tree_repo/family_tree_api_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

/// A custom edge renderer that draws orthogonal connections between nodes
class FamilyTreeEdgeRenderer extends EdgeRenderer {
  @override
  void render(Canvas canvas, Graph graph, Paint paint) {
    for (var edge in graph.edges) {
      var source = edge.source;
      var destination = edge.destination;

      var p1 = source.position;
      var p2 = destination.position;

      // Adjust start and end points based on node dimensions
      p1 = Offset(p1.dx + source.width / 2, p1.dy + source.height);
      p2 = Offset(p2.dx + destination.width / 2, p2.dy);

      final midY = (p1.dy + p2.dy) / 2;

      // Draw orthogonal path with right angles
      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p1.dx, midY)
        ..lineTo(p2.dx, midY)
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

/// A custom implementation of Reingold-Tilford algorithm for family trees
class ReingoldTilfordFamilyTreeAlgorithm extends Algorithm {
  @override
  EdgeRenderer? renderer;

  final double nodeSeparation;
  final double levelSeparation;
  final double subtreeSeparation;
  Map<Node, _TreeNodeData> nodeData = {};
  double minNodeHeight = double.infinity;
  double minNodeWidth = double.infinity;

  ReingoldTilfordFamilyTreeAlgorithm({
    this.nodeSeparation = 50.0,
    this.levelSeparation = 100.0,
    this.subtreeSeparation = 50.0,
  }) {
    renderer = FamilyTreeEdgeRenderer();
  }

  @override
  Size run(Graph? graph, double shiftX, double shiftY) {
    if (graph == null || graph.nodes.isEmpty) return Size.zero;

    // Clear previous node data
    nodeData.clear();

    // Initialize node data
    for (var node in graph.nodes) {
      nodeData[node] = _TreeNodeData();
      minNodeHeight = node.height < minNodeHeight ? node.height : minNodeHeight;
      minNodeWidth = node.width < minNodeWidth ? node.width : minNodeWidth;
    }

    // Find the root node (node with no incoming edges)
    var rootNode = _findRootNode(graph);
    if (rootNode == null) {
      rootNode = graph.nodes.first; // Fallback to first node if no clear root
    }

    // First pass: assign depths to nodes and calculate initial x positions
    _assignDepthsAndPositions(graph, rootNode, 0);

    // Second pass: adjust positions to avoid overlapping
    _resolveOverlaps(graph);

    // Apply final positions
    _applyCoordinates(graph, shiftX, shiftY);

    return _calculateGraphSize(graph);
  }

  /// Find the node with no incoming edges (root)
  Node? _findRootNode(Graph graph) {
    // Use a set to track nodes with incoming edges
    var hasParents = <Node>{};
    for (var edge in graph.edges) {
      hasParents.add(edge.destination);
    }

    // Return first node that doesn't have incoming edges
    for (var node in graph.nodes) {
      if (!hasParents.contains(node)) {
        return node;
      }
    }
    return null;
  }

  /// Assign depths and initial x positions
  void _assignDepthsAndPositions(Graph graph, Node node, int depth) {
    nodeData[node]!.depth = depth;

    // Get all children
    var children = graph.successorsOf(node);
    if (children.isEmpty) return;

    // Recursively process all children
    for (var child in children) {
      _assignDepthsAndPositions(graph, child, depth + 1);
    }

    // Initialize x position as average of children's positions
    if (children.isNotEmpty) {
      double sum = 0;
      for (var child in children) {
        sum += nodeData[child]!.prelimX;
      }
      nodeData[node]!.prelimX = sum / children.length;
    }
  }

  /// Resolve overlapping nodes within the same level
  void _resolveOverlaps(Graph graph) {
    // Group nodes by depth
    Map<int, List<Node>> nodesByDepth = {};
    for (var node in graph.nodes) {
      var depth = nodeData[node]!.depth;
      if (!nodesByDepth.containsKey(depth)) {
        nodesByDepth[depth] = [];
      }
      nodesByDepth[depth]!.add(node);
    }

    // Sort depths in order
    var depths = nodesByDepth.keys.toList()..sort();

    // Process each level
    for (var depth in depths) {
      var nodesAtDepth = nodesByDepth[depth]!;

      // Sort nodes by preliminary x position
      nodesAtDepth.sort((a, b) {
        return nodeData[a]!.prelimX.compareTo(nodeData[b]!.prelimX);
      });

      // Adjust positions to ensure minimum separation
      double nextPos = 0;
      for (var i = 0; i < nodesAtDepth.length; i++) {
        var node = nodesAtDepth[i];
        nodeData[node]!.finalX = nextPos;
        nextPos += node.width + nodeSeparation;
      }
    }
  }

  /// Apply final coordinates to all nodes
  void _applyCoordinates(Graph graph, double shiftX, double shiftY) {
    for (var node in graph.nodes) {
      var data = nodeData[node]!;
      node.position = Offset(
          data.finalX + shiftX,
          data.depth * (minNodeHeight + levelSeparation) + shiftY
      );
    }
  }

  /// Calculate the overall size of the graph
  Size _calculateGraphSize(Graph graph) {
    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    for (var node in graph.nodes) {
      minX = node.x < minX ? node.x : minX;
      minY = node.y < minY ? node.y : minY;
      maxX = (node.x + node.width) > maxX ? (node.x + node.width) : maxX;
      maxY = (node.y + node.height) > maxY ? (node.y + node.height) : maxY;
    }

    return Size(maxX - minX, maxY - minY);
  }

  @override
  void init(Graph? graph) {
    // Just run the algorithm once
    run(graph, 0, 0);
  }

  @override
  void setDimensions(double width, double height) {
    // Not needed for this implementation
  }

  @override
  void setFocusedNode(Node node) {
    // Not needed for this implementation
  }

  @override
  void step(Graph? graph) {
    // Re-run the algorithm if needed
    run(graph, 0, 0);
  }
}

/// Helper class to store node data during algorithm execution
class _TreeNodeData {
  int depth = 0;
  double prelimX = 0.0;
  double finalX = 0.0;
  double modifier = 0.0;
}

class FamilyTreeVisualization extends StatefulWidget {
  final Person rootPerson;
  final List<Person> allPersons;

  const FamilyTreeVisualization({
    Key? key,
    required this.rootPerson,
    required this.allPersons,
  }) : super(key: key);

  @override
  State<FamilyTreeVisualization> createState() => _FamilyTreeVisualizationState();
}

class _FamilyTreeVisualizationState extends State<FamilyTreeVisualization> {
  // Core components
  late Graph graph;
  late Map<int, Node> nodes;
  final nodeSize = const Size(145, 56);

  // Track persons by ID for easy lookup
  late Map<int, Person> personMap = {};

  // Track expanded/collapsed state
  final Map<int, bool> expandedNodes = {};

  // Controllers
  TransformationController? _transformationController;
  double currentScale = 1.0;
  bool isLoading = false;

  // Algorithm
  late ReingoldTilfordFamilyTreeAlgorithm algorithm;

  // Services
  final FamilyTreeApiService _apiService = FamilyTreeApiService();

  // Image capture
  final GlobalKey _globalKey = GlobalKey();
  Image? _previewImage;

  @override
  void initState() {
    super.initState();
    graph = Graph()..isTree = true; // Set as tree for better algorithm results
    nodes = {};
    _transformationController = TransformationController();

    // Initialize our custom algorithm
    algorithm = ReingoldTilfordFamilyTreeAlgorithm(
      nodeSeparation: 75.0,
      levelSeparation: 100.0,
      subtreeSeparation: 100.0,
    );

    // Initialize the person map for quick lookups
    _initializePersonMap();

    // By default all nodes are expanded
    for (var person in widget.allPersons) {
      expandedNodes[person.uuid] = true;
    }

    // Initialize graph
    _initializeGraph();

    // Center view once layout is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _centerView();
    });
  }

  @override
  void dispose() {
    _transformationController?.dispose();
    super.dispose();
  }

  /// Initialize the personMap for quick lookups
  void _initializePersonMap() {
    personMap.clear();
    for (var person in widget.allPersons) {
      personMap[person.uuid] = person;
      debugPrint('Added to personMap: ${person.name} (UUID: ${person.uuid})');
    }
  }

  /// Initialize the graph with nodes and connections
  void _initializeGraph() {
    // Clear existing graph
    graph = Graph()..isTree = true;
    nodes.clear();

    // First add all nodes to ensure they exist
    for (var person in personMap.values) {
      _addPersonNode(person);
    }

    // Then add all connections
    for (var person in personMap.values) {
      // Skip collapsed nodes
      if (!(expandedNodes[person.uuid] ?? true)) continue;

      // Add child connections
      for (var childId in person.getChildIds()) {
        if (personMap.containsKey(childId)) {
          _addRelation(person.uuid, childId);
        }
      }

      // Add parent connections (but don't create cycles)
      for (var parentId in person.getParentIds()) {
        if (personMap.containsKey(parentId)) {
          // Only add this edge if the parent's children include this person
          // This prevents creating cycles which can break the layout
          if (personMap[parentId]!.getChildIds().contains(person.uuid)) {
            _addRelation(parentId, person.uuid);
          }
        }
      }
    }

    debugPrint("Graph initialized with ${graph.nodes.length} nodes and ${graph.edges.length} edges");
    _debugGraphStructure();

    setState(() {});
  }

  /// Print debug information about the graph structure
  void _debugGraphStructure() {
    debugPrint("===== GRAPH STRUCTURE DEBUG =====");
    debugPrint("Total nodes in graph: ${graph.nodes.length}");
    debugPrint("Total edges in graph: ${graph.edges.length}");

    // Print all nodes
    debugPrint("NODES:");
    for (var node in graph.nodes) {
      final id = node.key?.value;
      final person = personMap[int.parse(id.toString())];
      final pos = node.position;
      debugPrint("Node $id (${person?.name}) at position: (${pos.dx}, ${pos.dy}), size: ${node.width}x${node.height}");
    }

    // Print all edges
    debugPrint("EDGES:");
    for (var edge in graph.edges) {
      final sourceId = edge.source.key?.value;
      final destId = edge.destination.key?.value;
      final sourcePerson = personMap[int.parse(sourceId.toString())];
      final destPerson = personMap[int.parse(destId.toString())];
      debugPrint("Edge: ${sourcePerson?.name} ($sourceId) -> ${destPerson?.name} ($destId)");
    }

    debugPrint("================================");
  }

  /// Add a new person node to the graph
  Node _addPersonNode(Person person) {
    if (nodes.containsKey(person.uuid)) {
      return nodes[person.uuid]!;
    }

    final node = Node.Id(person.uuid.toString());
    node.size = nodeSize; // Set size for layout calculations
    nodes[person.uuid] = node;
    graph.addNode(node);
    return node;
  }

  /// Add a relation (edge) between parent and child nodes
  void _addRelation(int parentId, int childId) {
    try {
      if (nodes.containsKey(parentId) && nodes.containsKey(childId)) {
        // Check if edge already exists to avoid duplicates
        if (!graph.edges.any((edge) =>
        edge.source == nodes[parentId] &&
            edge.destination == nodes[childId])) {
          graph.addEdge(nodes[parentId]!, nodes[childId]!);
          debugPrint("Added relation: $parentId -> $childId");
        }
      } else {
        debugPrint("Cannot add relation: nodes missing. Parent: $parentId, Child: $childId");
      }
    } catch (e) {
      debugPrint('Error adding relation: $e');
    }
  }

  /// Toggle expand/collapse for a node
  void _toggleNodeExpanded(int personId) {
    setState(() {
      expandedNodes[personId] = !(expandedNodes[personId] ?? true);
      _initializeGraph(); // Rebuild the graph with the new state
    });
  }

  /// Refresh graph data from backend
  Future<void> _refreshGraph() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Fetch updated data from backend
      final List<Person> updatedPersons = await _apiService.getAllPersons();
      debugPrint('Fetched ${updatedPersons.length} persons from API');

      // Update our local data
      widget.allPersons.clear();
      widget.allPersons.addAll(updatedPersons);

      // Rebuild person map
      _initializePersonMap();

      // Rebuild the graph
      _initializeGraph();

      FamilyTreeUtils.showSuccessSnackbar('Success', 'Family tree refreshed');
    } catch (e) {
      debugPrint('Error refreshing data: $e');
      FamilyTreeUtils.showErrorSnackbar('Error', 'Failed to refresh data: ${e.toString()}');
    } finally {
      setState(() {
        isLoading = false;
      });

      // Re-center the view
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _centerView(currentScale);
      });
    }
  }

  /// Center the view on the graph
  void _centerView([double scale = 1.0]) {
    if (nodes.isEmpty) return;

    // Center on root node if available
    Node? rootNode;
    if (nodes.containsKey(widget.rootPerson.uuid)) {
      rootNode = nodes[widget.rootPerson.uuid];
    } else if (graph.nodes.isNotEmpty) {
      rootNode = graph.nodes.first;
    } else {
      return; // No nodes to center on
    }

    final size = MediaQuery.of(context).size;
    currentScale = scale;

    // Calculate position to center the root node
    final nodePosition = rootNode!.position;
    final centerX = size.width / 2 - (nodePosition.dx + nodeSize.width / 2) * scale;
    final centerY = size.height / 3 - nodePosition.dy * scale;

    final matrix = Matrix4.identity()
      ..translate(centerX, centerY)
      ..scale(scale);

    setState(() {
      _transformationController?.value = matrix;
    });

    debugPrint("Centered view on root node at ${nodePosition.dx}, ${nodePosition.dy} with scale $scale");
  }

  /// Show zoom options dialog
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

  /// Capture the tree as an image
  Future<Uint8List?> _captureTreeAsImage() async {
    try {
      RenderRepaintBoundary boundary = _globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0); // Higher pixel ratio for better quality
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error capturing image: $e');
      FamilyTreeUtils.showErrorSnackbar('Error', 'Failed to capture image');
      return null;
    }
  }

  /// Save the captured image
  Future<void> _saveImage(Uint8List imageBytes) async {
    try {
      // For Android, save to Pictures directory
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          FamilyTreeUtils.showErrorSnackbar('Permission Denied', 'Storage permission is required to save images');
          return;
        }

        final directory = Directory('/storage/emulated/0/Pictures/FamilyTree');
        // Create directory if it doesn't exist
        if (!await directory.exists()) {
          await directory.create(recursive: true);
        }

        final fileName = 'family_tree_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File('${directory.path}/$fileName');
        await file.writeAsBytes(imageBytes);

        FamilyTreeUtils.showSuccessSnackbar(
          'Success',
          'Image saved to Pictures/FamilyTree',
        );
      } else {
        // For iOS, save to app documents directory
        final directory = await getApplicationDocumentsDirectory();
        final fileName = 'family_tree_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File('${directory.path}/$fileName');
        await file.writeAsBytes(imageBytes);

        FamilyTreeUtils.showSuccessSnackbar(
          'Success',
          'Image saved successfully',
        );
      }
    } catch (e) {
      debugPrint('Error saving image: $e');
      FamilyTreeUtils.showErrorSnackbar(
        'Error',
        'Failed to save image: ${e.toString()}',
      );
    }
  }

  /// Show the image preview dialog before saving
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

  /// Build person node widget
  Widget _buildPersonNode(String id) {
    final personId = int.tryParse(id);
    if (personId == null || !personMap.containsKey(personId)) {
      return Container();
    }

    final person = personMap[personId]!;
    final isExpanded = expandedNodes[personId] ?? true;

    // Determine if this person has children
    final hasChildren = person.getChildIds().isNotEmpty;

    // Determine gender-based styling
    final backgroundColor = person.gender.toLowerCase() == 'female'
        ? const Color.fromRGBO(223, 211, 254, 1)
        : const Color.fromRGBO(238, 228, 254, 1);

    // Special styling for root person
    final bool isRootPerson = person.uuid == widget.rootPerson.uuid;
    final borderSide = isRootPerson
        ? const BorderSide(color: Colors.amber, width: 2.0)
        : BorderSide(color: backgroundColor, width: 1.0);

    // Determine profile image
    String? imagePath;
    bool isLocalFile = false;

    if (person.profilePicsUrls.isNotEmpty && person.profilePicsUrls[0].isNotEmpty) {
      final String path = person.profilePicsUrls[0];
      if (path.startsWith('/')) {
        // Server URL with relative path
        imagePath = ApiConfig.imageBaseUrl + path;
      } else if (path.startsWith('http')) {
        // Already a full URL
        imagePath = path;
      } else {
        // Local file path
        imagePath = path;
        isLocalFile = true;
      }
    }

    // Format birth date for display
    String birthDateText = FamilyTreeUtils.formatDateForDisplay(person.dateOfBirth);

    return Container(
      width: nodeSize.width,
      height: nodeSize.height,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.fromBorderSide(borderSide),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Main node content
              InkWell(
                onTap: () => FamilyTreeDialogs.showAddMemberOptions(person, _refreshGraph),
                onDoubleTap: hasChildren ? () => _toggleNodeExpanded(personId) : null,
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
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(4),
                          image: imagePath != null
                              ? DecorationImage(
                            image: isLocalFile
                                ? FileImage(File(imagePath)) as ImageProvider
                                : NetworkImage(imagePath),
                            fit: BoxFit.cover,
                            onError: (exception, stackTrace) {
                              // On error, fall back to default image
                              debugPrint("Image loading error: $exception");
                            },
                          )
                              : null,
                        ),
                        child: imagePath == null || imagePath.isEmpty
                            ? Image.asset(
                          person.gender.toLowerCase() == 'female'
                              ? 'assets/icons/female.png'
                              : 'assets/icons/male.png',
                          fit: BoxFit.contain,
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
                                person.name,
                                style: GoogleFonts.quicksand(
                                  color: const Color(0xFF865AEE),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              birthDateText.isNotEmpty ? birthDateText : 'No birth date',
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

              // Expand/collapse indicator
              if (hasChildren)
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        isExpanded ? Icons.remove : Icons.add,
                        size: 12,
                        color: const Color(0xFF865AEE),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Draw spouse lines separate from the tree structure
  Widget _drawSpouseConnections() {
    return CustomPaint(
      painter: SpouseConnectionPainter(
        nodes: nodes,
        personMap: personMap,
        nodeSize: nodeSize,
      ),
      child: Container(),
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("Building tree with ${graph.nodes.length} nodes, ${graph.edges.length} edges");

    return Scaffold(
        backgroundColor: const Color(0xFF8C74EB),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(90.0),
          child: AppBar(
              elevation: 0,
              backgroundColor: const Color(0xFF8C74EB),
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
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: _refreshGraph,
        ),
        IconButton(
          icon: const Icon(Icons.save_alt, color: Colors.white),
          onPressed: _showPreviewDialog,
        ),
        IconButton(
        icon: const Icon(Icons.bug_report, color: Colors.white),
    onPressed: () {
      onPressed:
          () {
        _debugGraphStructure();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Graph debug info output to console')),
        );
      };

    }),
    ],
    ),
    ),
    body: Stack(
    children: [
    Container(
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
    child: Stack(
    children: [
    // Main tree
    Center(
    child: GraphView(
    graph: graph,
    algorithm: algorithm,
    paint: Paint()
    ..color = const Color(0xFF865AEE)
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke,
    builder: (Node node) {
    return _buildPersonNode(node.key?.value as String);
    },
    ),
    ),

    // Spouse connections (drawn separately)
    _drawSpouseConnections(),
    ],
    ),
    ),
    ),
    ),

    // Loading indicator
    if (isLoading)
    Container(
    color: Colors.black.withOpacity(0.3),
    child: const Center(
    child: CircularProgressIndicator(
    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF865AEE)),
    ),
    ),
    ),

    // Empty state message if no nodes
    if (!isLoading && graph.nodes.isEmpty)
    Center(
    child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    const Icon(
    Icons.family_restroom,
    size: 80,
    color: Color(0xFFDFD3FE),
    ),
    const SizedBox(height: 24),
    Text(
    'Your Family Tree is Empty',
    style: GoogleFonts.quicksand(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: const Color(0xFF865AEE),
    ),
    ),
    const SizedBox(height: 16),
    Padding(
    padding: const EdgeInsets.symmetric(horizontal: 40),
    child: Text(
    'Add family members to build your family tree',
    textAlign: TextAlign.center,
    style: GoogleFonts.quicksand(
    fontSize: 16,
    color: Colors.grey.shade600,
    ),
    ),
    ),
    ],
    ),
    ),

    // Tips overlay
    Positioned(
    left: 16,
    bottom: 16,
    child: Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
    color: Colors.white.withOpacity(0.8),
    borderRadius: BorderRadius.circular(8),
    boxShadow: [
    BoxShadow(
    color: Colors.black.withOpacity(0.1),
    blurRadius: 4,
    offset: const Offset(0, 2),
    ),
    ],
    ),
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
    Text(
    'Tips:',
    style: GoogleFonts.quicksand(
    fontWeight: FontWeight.bold,
    color: const Color(0xFF865AEE),
    ),
    ),
    const SizedBox(height: 4),
    Text(
    '• Tap a person to add family members',
    style: GoogleFonts.quicksand(fontSize: 12),
    ),
    Text(
    '• Double-tap to expand/collapse',
    style: GoogleFonts.quicksand(fontSize: 12),
    ),
    Text(
    '• Pinch to zoom in/out',
    style: GoogleFonts.quicksand(fontSize: 12),
    ),
    ],
    ),
    ),
    ),
    ],
    ),
    );
    }
  }

  /// Custom painter for spouse connections
  class SpouseConnectionPainter extends CustomPainter {
  final Map<int, Node> nodes;
  final Map<int, Person> personMap;
  final Size nodeSize;

  SpouseConnectionPainter({
  required this.nodes,
  required this.personMap,
  required this.nodeSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
  final paint = Paint()
  ..color = const Color(0xFF865AEE)
  ..strokeWidth = 2
  ..style = PaintingStyle.stroke;

  // Draw all spouse connections
  for (var person in personMap.values) {
  if (!nodes.containsKey(person.uuid)) continue;

  final spouseIds = person.getSpouseIds();
  for (var spouseId in spouseIds) {
  // Only draw each spouse connection once
  if (spouseId < person.uuid) continue;

  if (personMap.containsKey(spouseId) && nodes.containsKey(spouseId)) {
  final personNode = nodes[person.uuid]!;
  final spouseNode = nodes[spouseId]!;

  // Draw a horizontal line connecting spouses
  final personPos = personNode.position;
  final spousePos = spouseNode.position;

  // Only draw if nodes are at the same level
  if (personPos.dy == spousePos.dy) {
  final personRight = personPos.dx + nodeSize.width;
  final spouseLeft = spousePos.dx;

  // Draw horizontal line
  if (personRight < spouseLeft) {
  // Person is to the left of spouse
  canvas.drawLine(
  Offset(personRight, personPos.dy + nodeSize.height / 2),
  Offset(spouseLeft, spousePos.dy + nodeSize.height / 2),
  paint,
  );
  } else if (spouseLeft + nodeSize.width < personPos.dx) {
  // Spouse is to the left of person
  canvas.drawLine(
  Offset(spouseLeft + nodeSize.width, spousePos.dy + nodeSize.height / 2),
  Offset(personPos.dx, personPos.dy + nodeSize.height / 2),
  paint,
  );
  }
  }
  }
  }
  }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
  }