import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Optimized ListView builders to improve scrolling performance and reduce frame drops
class OptimizedListBuilder {
  /// Create optimized ListView.builder with performance improvements
  static Widget listView<T>({
    required RxList<T> items,
    required Widget Function(BuildContext context, T item, int index) itemBuilder,
    ScrollController? scrollController,
    EdgeInsetsGeometry? padding,
    bool shrinkWrap = false,
    ScrollPhysics? physics,
    double? cacheExtent,
    Widget? separator,
  }) {
    return Obx(() {
      final currentItems = items.toList(); // Create immutable copy
      
      if (separator != null) {
        return ListView.separated(
          controller: scrollController,
          padding: padding,
          shrinkWrap: shrinkWrap,
          physics: physics ?? const AlwaysScrollableScrollPhysics(),
          cacheExtent: cacheExtent ?? 250.0, // Optimized cache extent
          itemCount: currentItems.length,
          itemBuilder: (context, index) => itemBuilder(context, currentItems[index], index),
          separatorBuilder: (context, index) => separator,
        );
      }
      
      return ListView.builder(
        controller: scrollController,
        padding: padding,
        shrinkWrap: shrinkWrap,
        physics: physics ?? const AlwaysScrollableScrollPhysics(),
        cacheExtent: cacheExtent ?? 250.0, // Optimized cache extent
        itemCount: currentItems.length,
        itemBuilder: (context, index) => itemBuilder(context, currentItems[index], index),
      );
    });
  }

  /// Create optimized GridView.builder with performance improvements
  static Widget gridView<T>({
    required RxList<T> items,
    required Widget Function(BuildContext context, T item, int index) itemBuilder,
    required SliverGridDelegate gridDelegate,
    ScrollController? scrollController,
    EdgeInsetsGeometry? padding,
    bool shrinkWrap = false,
    ScrollPhysics? physics,
    double? cacheExtent,
  }) {
    return Obx(() {
      final currentItems = items.toList(); // Create immutable copy
      
      return GridView.builder(
        controller: scrollController,
        padding: padding,
        shrinkWrap: shrinkWrap,
        physics: physics ?? const AlwaysScrollableScrollPhysics(),
        cacheExtent: cacheExtent ?? 400.0, // Larger cache for grid
        gridDelegate: gridDelegate,
        itemCount: currentItems.length,
        itemBuilder: (context, index) => itemBuilder(context, currentItems[index], index),
      );
    });
  }

  /// Create optimized SliverList for use in CustomScrollView
  static Widget sliverList<T>({
    required RxList<T> items,
    required Widget Function(BuildContext context, T item, int index) itemBuilder,
    Widget? separator,
  }) {
    return Obx(() {
      final currentItems = items.toList();
      
      if (separator != null) {
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final itemIndex = index ~/ 2;
              if (index.isEven) {
                return itemBuilder(context, currentItems[itemIndex], itemIndex);
              } else {
                return separator;
              }
            },
            childCount: currentItems.length * 2 - 1,
          ),
        );
      }
      
      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => itemBuilder(context, currentItems[index], index),
          childCount: currentItems.length,
        ),
      );
    });
  }

  /// Create optimized ListView with pull-to-refresh functionality
  static Widget refreshableListView<T>({
    required RxList<T> items,
    required Widget Function(BuildContext context, T item, int index) itemBuilder,
    required Future<void> Function() onRefresh,
    ScrollController? scrollController,
    EdgeInsetsGeometry? padding,
    Widget? separator,
    Color? refreshIndicatorColor,
  }) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: refreshIndicatorColor,
      child: listView<T>(
        items: items,
        itemBuilder: itemBuilder,
        scrollController: scrollController,
        padding: padding,
        separator: separator,
        physics: const AlwaysScrollableScrollPhysics(),
      ),
    );
  }

  /// Create optimized ListView with infinite scroll/pagination
  static Widget paginatedListView<T>({
    required RxList<T> items,
    required Widget Function(BuildContext context, T item, int index) itemBuilder,
    required Future<void> Function() onLoadMore,
    required RxBool isLoadingMore,
    ScrollController? scrollController,
    EdgeInsetsGeometry? padding,
    Widget? separator,
    double loadMoreThreshold = 200.0, // Load more when 200px from bottom
  }) {
    final controller = scrollController ?? ScrollController();
    
    // Set up scroll listener for pagination
    controller.addListener(() {
      if (controller.position.pixels >= 
          controller.position.maxScrollExtent - loadMoreThreshold) {
        if (!isLoadingMore.value) {
          onLoadMore();
        }
      }
    });

    return Column(
      children: [
        Expanded(
          child: listView<T>(
            items: items,
            itemBuilder: itemBuilder,
            scrollController: controller,
            padding: padding,
            separator: separator,
          ),
        ),
        Obx(() {
          if (isLoadingMore.value) {
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  /// Create optimized ListView with search functionality
  static Widget searchableListView<T>({
    required RxList<T> allItems,
    required RxString searchQuery,
    required bool Function(T item, String query) searchFilter,
    required Widget Function(BuildContext context, T item, int index) itemBuilder,
    ScrollController? scrollController,
    EdgeInsetsGeometry? padding,
    Widget? separator,
    Widget? emptySearchWidget,
  }) {
    return Obx(() {
      final query = searchQuery.value.toLowerCase();
      final filteredItems = query.isEmpty 
          ? allItems.toList()
          : allItems.where((item) => searchFilter(item, query)).toList();

      if (filteredItems.isEmpty && query.isNotEmpty) {
        return emptySearchWidget ?? 
               const Center(child: Text('No items found'));
      }

      return ListView.builder(
        controller: scrollController,
        padding: padding,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: separator != null ? filteredItems.length * 2 - 1 : filteredItems.length,
        itemBuilder: (context, index) {
          if (separator != null) {
            final itemIndex = index ~/ 2;
            if (index.isEven) {
              return itemBuilder(context, filteredItems[itemIndex], itemIndex);
            } else {
              return separator;
            }
          }
          return itemBuilder(context, filteredItems[index], index);
        },
      );
    });
  }
}