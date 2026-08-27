import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/catalog_repository.dart';
import '../../data/firestore_catalog_repository.dart';
import '../../domain/catalog_item.dart';
import '../../domain/category.dart';
import 'catalog_filters.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return FirestoreCatalogRepository();
});

final categoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchCategories();
});

final itemsStreamProvider = StreamProvider<List<CatalogItem>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchItems();
});

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  @override
  set state(String value) => super.state = value;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class SelectedCategoryNotifier extends Notifier<String> {
  @override
  String build() => 'all';

  @override
  set state(String value) => super.state = value;
}

final selectedCategoryProvider =
    NotifierProvider<SelectedCategoryNotifier, String>(
      SelectedCategoryNotifier.new,
    );

final visibleItemsProvider = Provider<AsyncValue<List<CatalogItem>>>((ref) {
  final itemsAsync = ref.watch(itemsStreamProvider);
  final searchQuery = ref.watch(searchQueryProvider).trim().toLowerCase();
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final filters = ref.watch(catalogFiltersProvider);

  return itemsAsync.whenData((items) {
    final filtered = items.where((item) {
      // Category filter
      final matchesCategory =
          selectedCategory == 'all' ||
          item.categoryId.toLowerCase() == selectedCategory.toLowerCase();

      if (!matchesCategory) return false;

      // Search filter
      if (searchQuery.isEmpty) return true;

      final titleMatch = item.title.toLowerCase().contains(searchQuery);
      final restaurantMatch = item.restaurant.toLowerCase().contains(
        searchQuery,
      );
      final cuisineMatch = item.cuisine.toLowerCase().contains(searchQuery);

      return titleMatch || restaurantMatch || cuisineMatch;
    });
    return applyCatalogFilters(filtered, filters);
  });
});
