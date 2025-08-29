// lib/data/models/home_section_model.dart

import 'package:nyota_user/presentation/home_screen/Listing/ListingModel.dart';

class HomeSectionResponse {
  final Map<String, HomeSection> sections;

  HomeSectionResponse({required this.sections});

  factory HomeSectionResponse.fromJson(Map<String, dynamic> json) {
    final sections = <String, HomeSection>{};

    json.forEach((key, value) {
      sections[key] = HomeSection.fromJson(value);
    });

    return HomeSectionResponse(sections: sections);
  }
}

class HomeSection {
  final int sectionId;
  final List<TemplateItem> data;

  HomeSection({required this.sectionId, required this.data});

  factory HomeSection.fromJson(Map<String, dynamic> json) {
    return HomeSection(
      sectionId: json['section_id'] ?? 0,
      data: (json['data'] as List?)
          ?.map((x) => TemplateItem.fromJson(x))
          .toList() ?? [],
    );
  }
}

class TemplateItem {
  final int id;
  final String name;
  final String description;
  final String previewImage;
  final String backgroundImage;
  final SubCategory subCategory;
  final Category category;
  final double? averageRating;
  final int likesCount;
  final bool favourite;

  TemplateItem({
    required this.id,
    required this.name,
    required this.description,
    required this.previewImage,
    required this.backgroundImage,
    required this.subCategory,
    required this.category,
    this.averageRating,
    required this.likesCount,
    required this.favourite
  });

  factory TemplateItem.fromJson(Map<String, dynamic> json) {
    return TemplateItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      previewImage: json['preview_image'] ?? '',
      subCategory: SubCategory.fromJson(json['sub_category'] ?? {}),
      category: Category.fromJson(json['category'] ?? {}),
      averageRating: json['average_rating'],
      likesCount: json['likes_count'] ?? 0,
      backgroundImage: json['background_image'] ?? '',
      favourite: json['favourite'] ?? false,
    );
  }

  // Convert to ListingItem for compatibility with existing UI components
  ListingItem toListingItem() {
    return ListingItem(
      id: id,
      name: name,
      description: description,
      thumbnail: previewImage,
    );
  }
}

class SubCategory {
  final int id;
  final String name;

  SubCategory({required this.id, required this.name});

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}

class Category {
  final int id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}