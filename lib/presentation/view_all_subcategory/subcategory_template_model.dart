// lib/presentation/view_all_subcategory/subcategory_template_model.dart

class SubCategoryTemplateResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<SubCategoryTemplateItem> results;

  SubCategoryTemplateResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory SubCategoryTemplateResponse.fromJson(Map<String, dynamic> json) {
    return SubCategoryTemplateResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List?)
              ?.map((x) => SubCategoryTemplateItem.fromJson(x))
              .toList() ??
          [],
    );
  }
}

class SubCategoryTemplateItem {
  final int id;
  final String name;
  final String description;
  final String previewImage;
  final String backgroundImage;
  final SubCategory subCategory;
  final Category category;
  final double? averageRating;
  final int likesCount;

  SubCategoryTemplateItem({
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

  factory SubCategoryTemplateItem.fromJson(Map<String, dynamic> json) {
    return SubCategoryTemplateItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      previewImage: json['preview_image'] ?? '',
      backgroundImage: json['background_image'] ?? '',
      subCategory: SubCategory.fromJson(json['sub_category'] ?? {}),
      category: Category.fromJson(json['category'] ?? {}),
      averageRating: json['average_rating'],
      likesCount: json['likes_count'] ?? 0,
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
