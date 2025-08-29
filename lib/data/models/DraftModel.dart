// Model class for Draft items returned from the API
class DraftModel {
  final int id;
  final String previewImage;
  final String updatedAt;

  DraftModel({
    required this.id,
    required this.previewImage,
    this.updatedAt = '',
  });

  factory DraftModel.fromJson(Map<String, dynamic> json) {
    return DraftModel(
      id: json['id'] ?? 0,
      previewImage: json['preview_image'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  // Convert to Map for API requests
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'preview_image': previewImage,
      'updated_at': updatedAt,
    };
  }
}

// Model class for API response containing list of drafts
class DraftsResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<DraftModel> results;

  DraftsResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory DraftsResponse.fromJson(Map<String, dynamic> json) {
    return DraftsResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List<dynamic>?)
              ?.map((item) => DraftModel.fromJson(item))
              .toList() ??
          [],
    );
  }
}
