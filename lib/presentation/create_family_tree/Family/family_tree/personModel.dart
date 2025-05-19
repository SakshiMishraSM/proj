// import 'package:flutter/foundation.dart';
//
// @immutable
// class Person {
//   final int uuid;
//   final String name;
//   final String gender;
//   final String? dateOfBirth;
//   final List<String> profilePicsUrls;
//   final String? dateOfMarriage;
//   final String? dateOfDeathAnniversary;
//   final String? note;
//   final String createdAt;
//   final List<Map<String, dynamic>> relationships;
//   final bool isSynced;
//   final DateTime? lastSyncAttempt;
//
//   const Person({
//     required this.uuid,
//     required this.name,
//     required this.gender,
//     this.dateOfBirth,
//     required this.profilePicsUrls,
//     this.dateOfMarriage,
//     this.dateOfDeathAnniversary,
//     this.note,
//     required this.createdAt,
//     required this.relationships,
//     this.isSynced = true,
//     this.lastSyncAttempt,
//   });
//
//   factory Person.fromJson(Map<String, dynamic> json) {
//     return Person(
//       uuid: json['uuid'] ?? 0,
//       name: json['name'] ?? '',
//       gender: json['gender'] ?? 'male',
//       dateOfBirth: json['date_of_birth'],
//       profilePicsUrls: List<String>.from(json['profile_pics_urls'] ?? []),
//       dateOfMarriage: json['date_of_marriage'],
//       dateOfDeathAnniversary: json['date_of_death_anniversary'],
//       note: json['note'],
//       createdAt: json['created_at'] ?? '',
//       relationships: List<Map<String, dynamic>>.from(json['relationships'] ?? []),
//     );
//   }
//
//   Person copyWith({
//     int? uuid,
//     String? name,
//     String? gender,
//     String? dateOfBirth,
//     List<String>? profilePicsUrls,
//     String? dateOfMarriage,
//     String? dateOfDeathAnniversary,
//     String? note,
//     String? createdAt,
//     List<Map<String, dynamic>>? relationships,
//     bool? isSynced,
//     DateTime? lastSyncAttempt,
//   }) {
//     return Person(
//       uuid: uuid ?? this.uuid,
//       name: name ?? this.name,
//       gender: gender ?? this.gender,
//       dateOfBirth: dateOfBirth ?? this.dateOfBirth,
//       profilePicsUrls: profilePicsUrls ?? this.profilePicsUrls,
//       dateOfMarriage: dateOfMarriage ?? this.dateOfMarriage,
//       dateOfDeathAnniversary: dateOfDeathAnniversary ?? this.dateOfDeathAnniversary,
//       note: note ?? this.note,
//       createdAt: createdAt ?? this.createdAt,
//       relationships: relationships ?? this.relationships,
//       isSynced: isSynced ?? this.isSynced,
//       lastSyncAttempt: lastSyncAttempt ?? this.lastSyncAttempt,
//     );
//   }
//
//   List<int> getChildIds() {
//     final childIds = <int>[];
//     for (final relationship in relationships) {
//       final type = (relationship['relation_type'] ?? '').toString().toLowerCase();
//       if (type.contains(' to ')) {
//         final childId = int.tryParse(relationship['related_person_uuid'].toString());
//         if (childId != null) childIds.add(childId);
//       }
//     }
//     return childIds;
//   }
//
//   List<int> getParentIds() {
//     final parentIds = <int>[];
//     for (final relationship in relationships) {
//       final type = (relationship['relation_type'] ?? '').toString().toLowerCase();
//       if (type.contains(' of ')) {
//         final parentId = int.tryParse(relationship['related_person_uuid'].toString());
//         if (parentId != null) parentIds.add(parentId);
//       }
//     }
//     return parentIds;
//   }
//
//   List<int> getSpouseIds() {
//     final spouseIds = <int>[];
//     for (final relationship in relationships) {
//       final type = (relationship['relation_type'] ?? '').toString().toLowerCase();
//       if (type.contains('spouse')) {
//         final spouseId = int.tryParse(relationship['related_person_uuid'].toString());
//         if (spouseId != null) spouseIds.add(spouseId);
//       }
//     }
//     return spouseIds;
//   }
//
//   @override
//   bool operator ==(Object other) =>
//       identical(this, other) ||
//           other is Person &&
//               runtimeType == other.runtimeType &&
//               uuid == other.uuid &&
//               isSynced == other.isSynced;
//
//   @override
//   int get hashCode => uuid.hashCode ^ isSynced.hashCode;
// }

import 'package:flutter/foundation.dart';

@immutable
class Person {
  final int uuid;
  final int parent_uuid;
  final int tree_id;
  final String name;
  final String gender;
  final String? dateOfBirth;
  final List<String> profilePicsUrls;
  final String? dateOfMarriage;
  final String? dateOfDeathAnniversary;
  final String? note;
  final String createdAt;
  final List<Map<String, dynamic>> relationships;
  final bool isSynced;
  final DateTime? lastSyncAttempt;
  final String? phone;
  final List<String> photos;
  final List<String> images;

  const Person({
    required this.uuid,
    required this.parent_uuid,
    required this.tree_id,
    required this.name,
    required this.gender,
    this.dateOfBirth,
    required this.profilePicsUrls,
    this.dateOfMarriage,
    this.dateOfDeathAnniversary,
    this.note,
    required this.createdAt,
    required this.relationships,
    this.isSynced = true,
    this.lastSyncAttempt,
    this.phone,
    this.photos = const [],
    required this.images,
  });

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      uuid: json['uuid'] ?? 0,
      parent_uuid: json['parent_uuid'] ?? 0,
      tree_id: json['tree_id'] ?? 1,
      name: json['name'] ?? '',
      gender: json['gender'] ?? 'male',
      dateOfBirth: json['date_of_birth'],
      profilePicsUrls: List<String>.from(json['profile_pics_urls'] ?? []),
      dateOfMarriage: json['date_of_marriage'],
      dateOfDeathAnniversary: json['date_of_death_anniversary'],
      note: json['note'],
      createdAt: json['created_at'] ?? '',
      relationships:
          List<Map<String, dynamic>>.from(json['relationships'] ?? []),
      phone: json['phone'],
      photos: List<String>.from(json['image_urls'] ?? []),
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Person copyWith({
    int? uuid,
    int? parent_uuid,
    int? tree_id,
    String? name,
    String? gender,
    String? dateOfBirth,
    List<String>? profilePicsUrls,
    String? dateOfMarriage,
    String? dateOfDeathAnniversary,
    String? note,
    String? createdAt,
    List<Map<String, dynamic>>? relationships,
    bool? isSynced,
    DateTime? lastSyncAttempt,
    String? phone,
    List<String>? photos,
    List<String>? images,
  }) {
    return Person(
      uuid: uuid ?? this.uuid,
      parent_uuid: parent_uuid ?? this.parent_uuid,
      tree_id: tree_id ?? this.tree_id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      profilePicsUrls: profilePicsUrls ?? this.profilePicsUrls,
      dateOfMarriage: dateOfMarriage ?? this.dateOfMarriage,
      dateOfDeathAnniversary:
          dateOfDeathAnniversary ?? this.dateOfDeathAnniversary,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      relationships: relationships ?? this.relationships,
      isSynced: isSynced ?? this.isSynced,
      lastSyncAttempt: lastSyncAttempt ?? this.lastSyncAttempt,
      phone: phone ?? this.phone,
      photos: photos ?? this.photos,
      images: images ?? this.images,
    );
  }

  List<int> getChildIds() {
    final childIds = <int>[];
    for (final relationship in relationships) {
      // Check actual format of relation_type field
      final type =
          (relationship['relation_type'] ?? '').toString().toLowerCase();

      // Handle various parent-to-child relationship types
      // Check for any relation containing "_to"
      if (type.contains("_to")) {
        final childId = _parseId(relationship['related_person_uuid']);
        if (childId != null) childIds.add(childId);
      }
    }
    return childIds;
  }

  List<int> getParentIds() {
    final parentIds = <int>[];
    for (final relationship in relationships) {
      // Get the relation type and handle possible format variations
      final type =
          (relationship['relation_type'] ?? '').toString().toLowerCase();

      // Debug output to diagnose issues
      debugPrint('Checking relation: $type for parenthood');

      // Check for any relation containing "_of" which indicates a child-to-parent relationship
      // or mentions "father" or "mother" or "parent"
      if (type.contains("_of") ||
          type.contains("father") ||
          type.contains("mother") ||
          type.contains("parent")) {
        final parentId = _parseId(relationship['related_person_uuid']);
        if (parentId != null) {
          parentIds.add(parentId);
          debugPrint('Found parent with ID: $parentId and relation: $type');
        }
      }
    }

    // Debug output to show what we found
    debugPrint('Total parents found: ${parentIds.length}');
    return parentIds;
  }

  List<int> getSpouseIds() {
    final spouseIds = <int>[];
    for (final relationship in relationships) {
      final type =
          (relationship['relation_type'] ?? '').toString().toLowerCase();
      if (type.contains("spouse")) {
        final spouseId = _parseId(relationship['related_person_uuid']);
        if (spouseId != null) spouseIds.add(spouseId);
      }
    }
    return spouseIds;
  }

  // Helper method to safely parse IDs from various formats
  int? _parseId(dynamic idValue) {
    if (idValue == null) return null;

    try {
      if (idValue is int) return idValue;

      if (idValue is String) {
        return int.tryParse(idValue);
      }

      return null;
    } catch (e) {
      debugPrint('Error parsing ID: $e from value: $idValue');
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Person &&
          runtimeType == other.runtimeType &&
          uuid == other.uuid &&
          isSynced == other.isSynced;

  @override
  int get hashCode => uuid.hashCode ^ isSynced.hashCode;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['uuid'] = uuid;
    data['parent_uuid'] = parent_uuid;
    data['tree_id'] = tree_id;
    data['name'] = name;
    data['gender'] = gender;
    data['date_of_birth'] = dateOfBirth;
    data['profile_pics_urls'] = profilePicsUrls;
    data['date_of_marriage'] = dateOfMarriage;
    data['date_of_death_anniversary'] = dateOfDeathAnniversary;
    data['note'] = note;
    data['created_at'] = createdAt;
    data['relationships'] = relationships;
    data['isSynced'] = isSynced;
    data['lastSyncAttempt'] = lastSyncAttempt;
    data['phone'] = phone;
    data['image_urls'] = photos;
    data['images'] = images;
    return data;
  }
}
