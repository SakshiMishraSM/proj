// lib/data/models/template_model.dart

import 'package:equatable/equatable.dart';

/// Model for the home template response
class HomeTemplateResponse {
  final Map<String, SubCategoryTemplates> templates;

  HomeTemplateResponse({required this.templates});

  factory HomeTemplateResponse.fromJson(Map<String, dynamic> json) {
    Map<String, SubCategoryTemplates> templates = {};

    json.forEach((key, value) {
      templates[key] = SubCategoryTemplates.fromJson(value);
    });

    return HomeTemplateResponse(templates: templates);
  }
}

/// Model for subcategory templates with metadata
class SubCategoryTemplates {
  final int subCategoryId;
  final List<Template> data;

  SubCategoryTemplates({
    required this.subCategoryId,
    required this.data,
  });

  factory SubCategoryTemplates.fromJson(Map<String, dynamic> json) {
    return SubCategoryTemplates(
      subCategoryId: json['sub_category_id'] ?? 0,
      data:
          (json['data'] as List?)?.map((x) => Template.fromJson(x)).toList() ??
              [],
    );
  }
}

/// Model for individual template
class Template extends Equatable {
  final int id;
  final String name;
  final String description;
  final String previewImage;
  final String background_image;
  final SubCategory subCategory;
  final Category category;
  final double? averageRating;
  int likesCount;

  Template({
    required this.id,
    required this.name,
    required this.description,
    required this.previewImage,
    required this.background_image,
    required this.subCategory,
    required this.category,
    this.averageRating,
    required this.likesCount,
  });

  factory Template.fromJson(Map<String, dynamic> json) {
    return Template(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      previewImage: json['preview_image'] ?? '',
      background_image: json['background_image'] ?? '',
      subCategory: SubCategory.fromJson(json['sub_category'] ?? {}),
      category: Category.fromJson(json['category'] ?? {}),
      averageRating: json['average_rating'],
      likesCount: json['likes_count'] ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        previewImage,
        background_image,
        subCategory,
        category,
        averageRating,
        likesCount,
      ];
}

/// Model for subcategory information
class SubCategory extends Equatable {
  final int id;
  final String name;

  const SubCategory({
    required this.id,
    required this.name,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  @override
  List<Object?> get props => [id, name];
}

/// Model for category information
class Category extends Equatable {
  final int id;
  final String name;

  const Category({
    required this.id,
    required this.name,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  @override
  List<Object?> get props => [id, name];
}
