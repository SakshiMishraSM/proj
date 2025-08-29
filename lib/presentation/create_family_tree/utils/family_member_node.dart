class FamilyMemberNode {
  final String id;
  final String name;
  final String imagePath;
  final String relation;
  final String gender;
  final String description;
  final List<FamilyMemberNode> children;

  FamilyMemberNode({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.relation,
    required this.gender,
    required this.description,
    List<FamilyMemberNode>? children,
  }) : children = children ?? [];

  void addChild(FamilyMemberNode child) {
    children.add(child);
  }
}

