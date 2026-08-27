import '../domain/catalog_item.dart';
import '../domain/category.dart';

abstract interface class CatalogRepository {
  Stream<List<Category>> watchCategories();
  Stream<List<CatalogItem>> watchItems();
}
