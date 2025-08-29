import 'package:get/get.dart';

class FavoriteTemplate {
  final int id;
  final int userId;
  final Map<String, dynamic> template;
  final String createdAt;

  FavoriteTemplate({
    required this.id,
    required this.userId,
    required this.template,
    required this.createdAt,
  });

  factory FavoriteTemplate.fromJson(Map<String, dynamic> json) {
    return FavoriteTemplate(
      id: json['id'] ?? 0,
      userId: json['user'] ?? 0,
      template: json['template'] ?? {},
      createdAt: json['created_at'] ?? '',
    );
  }
}

class FavoritesState {
  // Loading and error states
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;


  // Favorites data
  final RxList<FavoriteTemplate> favorites = <FavoriteTemplate>[].obs;
  final RxBool isAuthenticated = false.obs;

  // Pagination
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 0.obs;
  final RxBool hasMoreItems = false.obs;

  FavoritesState();

  /// Dispose of reactive variables to prevent memory leaks
  void dispose() {
    // Clear all reactive lists and variables
    favorites.clear();
    // The individual RxBool and RxString variables will be disposed automatically by GetX
    // but we can explicitly close them if needed in the future
  }
}
