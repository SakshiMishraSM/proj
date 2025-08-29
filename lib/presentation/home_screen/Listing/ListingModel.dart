// // lib/data/models/listing_model.dart
//
// class ListingResponse<T> {
//   final int count;
//   final String? next;
//   final String? previous;
//   final List<T> results;
//
//   ListingResponse({
//     required this.count,
//     this.next,
//     this.previous,
//     required this.results,
//   });
//
//   factory ListingResponse.fromJson(
//     Map<String, dynamic> json,
//     T Function(Map<String, dynamic>) fromJson,
//   ) {
//     return ListingResponse<T>(
//       count: json['count'] ?? 0,
//       next: json['next'],
//       previous: json['previous'],
//       results:
//           (json['results'] as List?)?.map((x) => fromJson(x)).toList() ?? [],
//     );
//   }
// }
//


import 'package:equatable/equatable.dart';
class ListingItem extends Equatable {
  final int id;
  final String name;
  final String description;
  final String thumbnail;

  const ListingItem({
    required this.id,
    required this.name,
    required this.description,
    required this.thumbnail,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'thumbnail': thumbnail,
    };
  }

  @override
  List<Object?> get props => [id, name, description, thumbnail];

  factory ListingItem.fromJson(Map<String, dynamic> json) {
    return ListingItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
    );
  }

  // lib/presentation/home_screen/Listing/ListingModel.dart
// Add this static method to the ListingItem class:

  static ListingItem fromApiTemplate(Map<String, dynamic> json) {
    return ListingItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      thumbnail: json['preview_image'] ?? '',
    );
  }
}
