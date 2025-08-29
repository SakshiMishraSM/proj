// lib/data/models/category_model.dart

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

// Main category response model
class CategoryResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Category> results;

  CategoryResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    return CategoryResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List?)
              ?.map((x) => Category.fromJson(x))
              .toList() ??
          [],
    );
  }
}

// Individual category model
class Category extends Equatable {
  final int id;
  final String name;
  final String description;
  final String thumbnail;
  // Computed property for gradient colors
  List<Color> get gradientColors => _getGradientColors();

  const Category({
    required this.id,
    required this.name,
    required this.description,
    required this.thumbnail,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'thumbnail': thumbnail,
    };
  }

  // Static gradient color pairs that will alternate
  // Static gradient color pairs with opacity added
  static const List<List<Color>> gradientPairs = [
    [
      Color(0x80D2BFFD), // Purple gradient with 50% opacity
      Color(0x80FEF8FF), // Purple gradient with 50% opacity
    ],
    [
      Color(0x80AFF5FA), // Blue gradient with 50% opacity
      Color(0x80FCF1FA), // Blue gradient with 50% opacity
    ],
  ];


  // Method to get gradient colors based on category ID
  List<Color> _getGradientColors() {
    // Use modulo to alternate between gradient pairs
    return gradientPairs[id % gradientPairs.length];
  }

  @override
  List<Object?> get props => [id, name, description, thumbnail];
}
