import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/catalog_item.dart';

class CatalogFilters {
  const CatalogFilters({
    this.minimumRating,
    this.maximumPrice,
    this.maximumDeliveryMinutes,
    this.offersOnly = false,
    this.sort = CatalogSort.relevance,
  });

  final double? minimumRating;
  final double? maximumPrice;
  final int? maximumDeliveryMinutes;
  final bool offersOnly;
  final CatalogSort sort;

  bool get isActive =>
      minimumRating != null ||
      maximumPrice != null ||
      maximumDeliveryMinutes != null ||
      offersOnly ||
      sort != CatalogSort.relevance;

  CatalogFilters copyWith({
    double? minimumRating,
    double? maximumPrice,
    int? maximumDeliveryMinutes,
    bool? offersOnly,
    CatalogSort? sort,
    bool clearMinimumRating = false,
    bool clearMaximumPrice = false,
    bool clearMaximumDeliveryMinutes = false,
  }) {
    return CatalogFilters(
      minimumRating: clearMinimumRating
          ? null
          : (minimumRating ?? this.minimumRating),
      maximumPrice: clearMaximumPrice
          ? null
          : (maximumPrice ?? this.maximumPrice),
      maximumDeliveryMinutes: clearMaximumDeliveryMinutes
          ? null
          : (maximumDeliveryMinutes ?? this.maximumDeliveryMinutes),
      offersOnly: offersOnly ?? this.offersOnly,
      sort: sort ?? this.sort,
    );
  }
}

enum CatalogSort {
  relevance,
  rating,
  deliveryTime,
  priceLowToHigh,
  priceHighToLow,
}

final catalogFiltersProvider =
    NotifierProvider<CatalogFiltersNotifier, CatalogFilters>(
      CatalogFiltersNotifier.new,
    );

class CatalogFiltersNotifier extends Notifier<CatalogFilters> {
  @override
  CatalogFilters build() => const CatalogFilters();

  void reset() => state = const CatalogFilters();

  void setMinimumRating(double? value) {
    state = value == null
        ? state.copyWith(clearMinimumRating: true)
        : state.copyWith(minimumRating: value);
  }

  void setMaximumPrice(double? value) {
    state = value == null
        ? state.copyWith(clearMaximumPrice: true)
        : state.copyWith(maximumPrice: value);
  }

  void setMaximumDeliveryMinutes(int? value) {
    state = value == null
        ? state.copyWith(clearMaximumDeliveryMinutes: true)
        : state.copyWith(maximumDeliveryMinutes: value);
  }

  void setOffersOnly(bool value) => state = state.copyWith(offersOnly: value);

  void setSort(CatalogSort value) => state = state.copyWith(sort: value);
}

List<CatalogItem> applyCatalogFilters(
  Iterable<CatalogItem> source,
  CatalogFilters filters,
) {
  final result = source.where((item) {
    if (filters.minimumRating != null && item.rating < filters.minimumRating!) {
      return false;
    }
    if (filters.maximumPrice != null && item.price > filters.maximumPrice!) {
      return false;
    }
    if (filters.maximumDeliveryMinutes != null &&
        item.deliveryMax > filters.maximumDeliveryMinutes!) {
      return false;
    }
    if (filters.offersOnly && item.badge == null) return false;
    return true;
  }).toList();

  switch (filters.sort) {
    case CatalogSort.relevance:
      result.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    case CatalogSort.rating:
      result.sort((a, b) => b.rating.compareTo(a.rating));
    case CatalogSort.deliveryTime:
      result.sort((a, b) => a.deliveryMax.compareTo(b.deliveryMax));
    case CatalogSort.priceLowToHigh:
      result.sort((a, b) => a.price.compareTo(b.price));
    case CatalogSort.priceHighToLow:
      result.sort((a, b) => b.price.compareTo(a.price));
  }
  return result;
}
