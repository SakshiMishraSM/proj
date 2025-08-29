// lib/models/company_member.dart

class CompanyMember {
  final String id;
  String name;
  String imagePath;
  String relation;
  String title;
  String gender;
  String description;
  bool isExpanded;
  List<String> childrenIds;

  CompanyMember({
    required this.id,
    required this.name,
    this.imagePath = '',
    required this.relation,
    required this.title,
    this.gender = '',
    this.description = '',
    this.isExpanded = true,
    this.childrenIds = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'imagePath': imagePath,
        'relation': relation,
        'gender': gender,
        'description': description,
        'isExpanded': isExpanded,
        'childrenIds': childrenIds,
      };

  factory CompanyMember.fromJson(Map<String, dynamic> json) {
    return CompanyMember(
      id: json['id'],
      name: json['name'],
      imagePath: json['imagePath'] ?? '',
      relation: json['relation'],
      gender: json['gender'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      isExpanded: json['isExpanded'] ?? true,
      childrenIds: List<String>.from(json['childrenIds'] ?? []),
    );
  }
}