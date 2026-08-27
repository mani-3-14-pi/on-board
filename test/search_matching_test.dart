import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery/features/catalog/domain/catalog_item.dart';
import 'package:food_delivery/features/catalog/presentation/providers/catalog_providers.dart';

void main() {
  group('Search matching logic tests', () {
    final testItems = [
      const CatalogItem(
        id: 'item1',
        title: 'Margherita Pizza',
        categoryId: 'pizza',
        imageUrl: '',
        price: 10.0,
        rating: 4.5,
        restaurant: 'Pizza Place',
        restaurantId: 'rest1',
        cuisine: 'Italian, Pizza',
        deliveryMin: 20,
        deliveryMax: 30,
      ),
      const CatalogItem(
        id: 'item2',
        title: 'Double Cheese Burger',
        categoryId: 'burgers',
        imageUrl: '',
        price: 8.0,
        rating: 4.2,
        restaurant: 'Burger Palace',
        restaurantId: 'rest2',
        cuisine: 'American, Burgers',
        deliveryMin: 15,
        deliveryMax: 25,
      ),
      const CatalogItem(
        id: 'item3',
        title: 'Veggie Pizza',
        categoryId: 'pizza',
        imageUrl: '',
        price: 11.0,
        rating: 4.7,
        restaurant: 'Pizza Place',
        restaurantId: 'rest1',
        cuisine: 'Italian, Vegetarian',
        deliveryMin: 20,
        deliveryMax: 30,
      ),
    ];

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          itemsStreamProvider.overrideWith((ref) => Stream.value(testItems)),
        ],
      );
    }

    test('Empty query returns all items', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?.length, 3);
    });

    test('Case-insensitive matching by title', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);

      container.read(searchQueryProvider.notifier).state = 'pIzZa';
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?.length, 2);
      expect(result?.any((item) => item.id == 'item1'), isTrue);
      expect(result?.any((item) => item.id == 'item3'), isTrue);
    });

    test('Matching by restaurant name', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);

      container.read(searchQueryProvider.notifier).state = 'burger';
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?.length, 1);
      expect(result?.first.id, 'item2');
    });

    test('Matching by cuisine', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);

      container.read(searchQueryProvider.notifier).state = 'vegetarian';
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?.length, 1);
      expect(result?.first.id, 'item3');
    });

    test('No results behavior', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final subscription = container.listen(visibleItemsProvider, (_, __) {});
      addTearDown(subscription.close);

      container.read(searchQueryProvider.notifier).state = 'Sushi';
      await pumpEventQueue();

      final result = container.read(visibleItemsProvider).value;
      expect(result?.isEmpty, isTrue);
    });
  });
}
