// lib/presentation/searching/searching_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyota_user/core/theme/theme_helper.dart';
import 'package:nyota_user/core/utils/size_utils.dart';
import 'searching_logic.dart';
import '../../common_widgets/shimmer/shimmer_grid_loading.dart';
import '../../common_widgets/shimmer/shimmer_image.dart';

class SearchingPage extends StatefulWidget {
  const SearchingPage({super.key});

  @override
  State<SearchingPage> createState() => _SearchingPageState();
}

class _SearchingPageState extends State<SearchingPage> {
  final SearchingLogic logic = Get.put(SearchingLogic());
  final themeHelper = ThemeHelper();

  // ScrollController for pagination
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Add scroll listener for pagination
    _scrollController.addListener(_onScroll);
  }

  // Handle scroll for infinite loading
  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      // User scrolled near end, load more if available
      logic.loadMoreResults();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: themeHelper.primaryColor,
        elevation: 0,
        title: const Text(
          'Search Templates',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Quicksand',
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          // Search header with gradient background
          Container(
            decoration: BoxDecoration(
              color: themeHelper.getLighterShade(themeHelper.primaryColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 10.v),
            child: _buildSearchBar(),
          ),

          // Main content with search results or placeholder
          Expanded(
            child: Obx(() {
              // Show loading indicator when first loading
              if (logic.state.isLoading.value && logic.state.searchResults.isEmpty) {
                return const ResponsiveShimmerGrid(
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shimmerItemCount: 6,
                  showBottomSection: true,
                );
              }

              // Show error state
              if (logic.state.hasError.value) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        logic.state.errorMessage.value,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.red[700],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => logic.searchByQuery(logic.state.searchQuery.value),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: themeHelper.primaryColor,
                        ),
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                );
              }

              // Show empty initial state when no query
              if (logic.state.searchQuery.value.isEmpty) {
                return _buildSearchInitialState();
              }

              // Show empty results state
              if (logic.state.searchResults.isEmpty) {
                return _buildEmptyResultsState();
              }

              // Show search results
              return _buildSearchResults();
            }),
          ),
        ],
      ),
    );
  }

  // Search bar widget
  Widget _buildSearchBar() {
    return TextField(
      controller: logic.state.searchController.value,
      autofocus: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        hintText: 'Search templates...',
        hintStyle: TextStyle(
          color: Colors.grey[400],
          fontFamily: 'Quicksand',
        ),
        prefixIcon: const Icon(Icons.search, color: Colors.grey),
        suffixIcon: Obx(() => logic.state.searchController.value.text.isNotEmpty
            ? IconButton(
          icon: const Icon(Icons.clear),
          onPressed: logic.state.clearSearch,
        )
            : const SizedBox.shrink(),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
      ),
      style: const TextStyle(
        fontFamily: 'Quicksand',
        fontSize: 16,
      ),
    );
  }

  // Initial state with search history
  Widget _buildSearchInitialState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Searches',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Quicksand',
                  color: Colors.grey[800],
                ),
              ),
              Obx(() => logic.state.searchHistory.isNotEmpty
                  ? TextButton(
                onPressed: logic.clearSearchHistory,
                child: Text(
                  'Clear All',
                  style: TextStyle(
                    color: themeHelper.primaryColor,
                    fontFamily: 'Quicksand',
                  ),
                ),
              )
                  : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Obx(() {
            if (logic.state.searchHistory.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search,
                      size: 80,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No recent searches',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontFamily: 'Quicksand',
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: logic.state.searchHistory.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final query = logic.state.searchHistory[index];
                return ListTile(
                  leading: const Icon(Icons.history),
                  title: Text(
                    query,
                    style: const TextStyle(
                      fontFamily: 'Quicksand',
                    ),
                  ),
                  trailing: const Icon(Icons.north_west),
                  contentPadding: EdgeInsets.zero,
                  onTap: () => logic.searchByQuery(query),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  // Empty results state
  Widget _buildEmptyResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'No results found for "${logic.state.searchQuery.value}"',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontFamily: 'Quicksand',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Try different keywords or check spelling',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
              fontFamily: 'Quicksand',
            ),
          ),
        ],
      ),
    );
  }

  // Search results grid
  Widget _buildSearchResults() {
    return Column(
      children: [
        // Results count
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 10.v),
          child: Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Showing ${logic.state.searchResults.length} of ${logic.state.totalItems} results',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  fontFamily: 'Quicksand',
                ),
              ),
              if (logic.state.isLoading.value && logic.state.searchResults.isNotEmpty)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(themeHelper.primaryColor),
                  ),
                ),
            ],
          )),
        ),

        // Results grid
        Expanded(
          child: GridView.builder(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 8.v),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 10.h,
              mainAxisSpacing: 10.v,
            ),
            itemCount: logic.state.searchResults.length,
            itemBuilder: (context, index) {
              final template = logic.state.searchResults[index];
              return _buildTemplateCard(template);
            },
          ),
        ),

        // Loading indicator at bottom
        Obx(() => logic.state.isLoading.value && logic.state.currentPage.value > 1
            ? Padding(
          padding: EdgeInsets.only(bottom: 10.v),
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(themeHelper.primaryColor),
            ),
          ),
        )
            : const SizedBox.shrink(),
        ),
      ],
    );
  }

  // Template card widget
  Widget _buildTemplateCard(final template) {
    return GestureDetector(
      onTap: () => logic.onTemplateTap(template),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12),bottom: Radius.circular(12)),
          child: CachedNetworkImage(
            imageUrl: template.previewImage,
            height: 150,
            width: double.infinity,
            fit: BoxFit.fill, // Changed from BoxFit.cover to BoxFit.fill
            placeholder: (context, url) => ShimmerImage(
              width: double.infinity,
              height: 150,
              borderRadius: 12,
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[200],
              child: const Icon(Icons.error),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    Get.delete<SearchingLogic>();
    super.dispose();
  }
}