import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery/features/catalog/domain/catalog_item.dart';
import 'package:food_delivery/features/catalog/presentation/providers/catalog_filters.dart';
import 'package:food_delivery/features/catalog/presentation/providers/catalog_providers.dart';

void main() {
  group('Catalog Filters & Sorting Tests', () {
    final testItems = [
      const CatalogItem(
        id: 'item1',
        title: 'Cheap Pizza',
        categoryId: 'pizza',
        imageUrl: '',
        price: 4.50,
        rating: 4.2,
        restaurant: 'Pizza Place',
        restaurantId: 'rest1',
        cuisine: 'Italian',
        deliveryMin: 35,
        deliveryMax: 45,
      ),
      const CatalogItem(
        id: 'item2',
        title: 'Expensive Burger',
        categoryId: 'burgers',
        imageUrl: '',
        price: 12.00,
        rating: 4.6,
        restaurant: 'Burger Palace',
        restaurantId: 'rest2',
        cuisine: 'American',
        deliveryMin: 15,
        deliveryMax: 25,
        badge: '30% OFF',
      ),
      const CatalogItem(
        id: 'item3',
        title: 'Fast Sushi',
        categoryId: 'sushi',
        imageUrl: '',
        price: 14.50,
        rating: 4.9,
        restaurant: 'Sushi House',
        restaurantId: 'rest3',
        cuisine: 'Japanese',
        deliveryMin: 10,
        deliveryMax: 20,
      ),
    ];

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          itemsStreamProvider.overrideWith((ref) => Stream.value(testItems)),
        ],
      );
    }

    test('Filter by maximum price', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);

      container.read(catalogFiltersProvider.notifier).setMaximumPrice(10.00);
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?.length, 1);
      expect(result?.first.id, 'item1');
    });

    test('Filter by minimum rating', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);

      container.read(catalogFiltersProvider.notifier).setMinimumRating(4.5);
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?.length, 2);
      expect(result?.any((item) => item.id == 'item2'), isTrue);
      expect(result?.any((item) => item.id == 'item3'), isTrue);
    });

    test('Filter by maximum delivery minutes', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);

      container.read(catalogFiltersProvider.notifier).setMaximumDeliveryMinutes(20);
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?.length, 1);
      expect(result?.first.id, 'item3');
    });

    test('Filter by offers only', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);

      container.read(catalogFiltersProvider.notifier).setOffersOnly(true);
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?.length, 1);
      expect(result?.first.id, 'item2');
    });

    test('Sort: price low to high', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);

      container.read(catalogFiltersProvider.notifier).setSort(CatalogSort.priceAsc);
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?[0].id, 'item1'); // 4.50
      expect(result?[1].id, 'item2'); // 12.00
      expect(result?[2].id, 'item3'); // 14.50
    });

    test('Sort: rating descending', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);

      container.read(catalogFiltersProvider.notifier).setSort(CatalogSort.ratingDesc);
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?[0].id, 'item3'); // 4.9
      expect(result?[1].id, 'item2'); // 4.6
      expect(result?[2].id, 'item1'); // 4.2
    });

    test('Multiple filters combined', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);

      // Price <= 13.00 AND Rating >= 4.5
      container.read(catalogFiltersProvider.notifier).setMaximumPrice(13.00);
      container.read(catalogFiltersProvider.notifier).setMinimumRating(4.5);
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?.length, 1);
      expect(result?.first.id, 'item2');
    });
  });
}
