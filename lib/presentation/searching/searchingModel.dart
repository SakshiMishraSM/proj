// lib/data/models/template_model.dart

class TemplateModel {
  final int id;
  final String name;
  final String description;
  final String previewImage;
  final String backgroundImage;
  final SubCategory subCategory;
  final Category category;
  final dynamic averageRating;
  final int likesCount;

  TemplateModel({
    required this.id,
    required this.name,
    required this.description,
    required this.previewImage,
    required this.backgroundImage,
    required this.subCategory,
    required this.category,
    this.averageRating,
    required this.likesCount,
  });

  factory TemplateModel.fromJson(Map<String, dynamic> json) {
    return TemplateModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      previewImage: json['preview_image'],
      backgroundImage: json['background_image'],
      subCategory: SubCategory.fromJson(json['sub_category']),
      category: Category.fromJson(json['category']),
      averageRating: json['average_rating'],
      likesCount: json['likes_count'],
    );
  }

  // Convert to ListingItem format if needed for UI reuse
  Map<String, dynamic> toListingItem() {
    return {
      'id': id,
      'title': name,
      'description': description,
      'imageUrl': previewImage,
      'backgroundImage': backgroundImage,
      'subCategory': subCategory.toJson(),
      'category': category.toJson(),
    };
  }
}

class SubCategory {
  final int id;
  final String name;

  SubCategory({
    required this.id,
    required this.name,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class Category {
  final int id;
  final String name;

  Category({
    required this.id,
    required this.name,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

// Class to handle pagination response
class TemplateResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<TemplateModel> results;

  TemplateResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory TemplateResponse.fromJson(Map<String, dynamic> json) {
    return TemplateResponse(
      count: json['count'],
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List)
          .map((item) => TemplateModel.fromJson(item))
          .toList(),
    );
  }
}