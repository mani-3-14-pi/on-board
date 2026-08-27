import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../../location/presentation/widgets/location_chip.dart';
import '../../domain/category.dart';
import '../providers/catalog_providers.dart';
import '../providers/catalog_filters.dart';
import '../widgets/category_carousel.dart';
import '../widgets/catalog_item_list.dart';

class BrowseScreen extends ConsumerStatefulWidget {
  const BrowseScreen({super.key});

  @override
  ConsumerState<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends ConsumerState<BrowseScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
    _searchFocusNode.addListener(() {
      setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(locationNotifierProvider.notifier).loadCurrentLocation();
    });
  }

  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _recentSearches = prefs.getStringList('recent_searches') ?? [];
    });
  }

  Future<void> _saveRecentSearch(String query) async {
    if (query.trim().isEmpty) return;
    final cleanQuery = query.trim();
    final prefs = await SharedPreferences.getInstance();

    _recentSearches.removeWhere((item) => item.toLowerCase() == cleanQuery.toLowerCase());
    _recentSearches.insert(0, cleanQuery);

    if (_recentSearches.length > 5) {
      _recentSearches = _recentSearches.sublist(0, 5);
    }

    await prefs.setStringList('recent_searches', _recentSearches);
    setState(() {});
  }

  Future<void> _clearRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('recent_searches');
    setState(() {
      _recentSearches = [];
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _showFilters(BuildContext context) {
    final current = ref.read(catalogFiltersProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusLg),
        ),
      ),
      builder: (sheetContext) {
        var filters = current;
        return StatefulBuilder(
          builder: (context, setSheetState) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filters & Sorting',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          ref.read(catalogFiltersProvider.notifier).reset();
                          setSheetState(() => filters = const CatalogFilters());
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  DropdownButtonFormField<CatalogSort>(
                    value: filters.sort,
                    decoration: const InputDecoration(labelText: 'Sort by'),
                    items: const [
                      DropdownMenuItem(
                        value: CatalogSort.relevance,
                        child: Text('Relevance'),
                      ),
                      DropdownMenuItem(
                        value: CatalogSort.rating,
                        child: Text('Rating'),
                      ),
                      DropdownMenuItem(
                        value: CatalogSort.deliveryTime,
                        child: Text('Delivery time'),
                      ),
                      DropdownMenuItem(
                        value: CatalogSort.priceLowToHigh,
                        child: Text('Price: low to high'),
                      ),
                      DropdownMenuItem(
                        value: CatalogSort.priceHighToLow,
                        child: Text('Price: high to low'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      ref.read(catalogFiltersProvider.notifier).setSort(value);
                      setSheetState(
                        () => filters = filters.copyWith(sort: value),
                      );
                    },
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Offers only'),
                    value: filters.offersOnly,
                    onChanged: (value) {
                      ref
                          .read(catalogFiltersProvider.notifier)
                          .setOffersOnly(value);
                      setSheetState(
                        () => filters = filters.copyWith(offersOnly: value),
                      );
                    },
                  ),
                  DropdownButtonFormField<double>(
                    value: filters.maximumPrice,
                    decoration: const InputDecoration(
                      labelText: 'Maximum price',
                    ),
                    items: const [
                      DropdownMenuItem(value: 5.0, child: Text('Under \$5.00')),
                      DropdownMenuItem(value: 10.0, child: Text('Under \$10.00')),
                      DropdownMenuItem(value: 15.0, child: Text('Under \$15.00')),
                    ],
                    onChanged: (value) {
                      ref
                          .read(catalogFiltersProvider.notifier)
                          .setMaximumPrice(value);
                      setSheetState(
                        () => filters = value == null
                            ? filters.copyWith(clearMaximumPrice: true)
                            : filters.copyWith(maximumPrice: value),
                      );
                    },
                  ),
                  DropdownButtonFormField<double>(
                    value: filters.minimumRating,
                    decoration: const InputDecoration(
                      labelText: 'Minimum rating',
                    ),
                    items: const [
                      DropdownMenuItem(value: 4.0, child: Text('4.0+')),
                      DropdownMenuItem(value: 4.5, child: Text('4.5+')),
                      DropdownMenuItem(value: 4.8, child: Text('4.8+')),
                    ],
                    onChanged: (value) {
                      ref
                          .read(catalogFiltersProvider.notifier)
                          .setMinimumRating(value);
                      setSheetState(
                        () => filters = value == null
                            ? filters.copyWith(clearMinimumRating: true)
                            : filters.copyWith(minimumRating: value),
                      );
                    },
                  ),
                  DropdownButtonFormField<int>(
                    value: filters.maximumDeliveryMinutes,
                    decoration: const InputDecoration(
                      labelText: 'Maximum delivery time',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 20,
                        child: Text('Up to 20 minutes'),
                      ),
                      DropdownMenuItem(
                        value: 30,
                        child: Text('Up to 30 minutes'),
                      ),
                      DropdownMenuItem(
                        value: 45,
                        child: Text('Up to 45 minutes'),
                      ),
                    ],
                    onChanged: (value) {
                      ref
                          .read(catalogFiltersProvider.notifier)
                          .setMaximumDeliveryMinutes(value);
                      setSheetState(
                        () => filters = value == null
                            ? filters.copyWith(
                                clearMaximumDeliveryMinutes: true,
                              )
                            : filters.copyWith(maximumDeliveryMinutes: value),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: const Text('Apply filters'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        title: const Text(
          'Sign out of MealMate?',
          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink),
        ),
        content: const Text(
          'You will need to sign in again with your phone number to access your account.',
          style: TextStyle(color: AppColors.mutedInk),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.mutedInk),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(authControllerProvider.notifier).signOut();
            },
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final searchQuery = ref.watch(searchQueryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(categoriesStreamProvider);
            ref.invalidate(itemsStreamProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header with LocationChip & Actions
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      const Expanded(child: LocationChip()),
                      const SizedBox(width: 12),
                      // Notification Bell Icon Placeholder
                      Semantics(
                        label: 'Notifications (Coming Soon)',
                        button: true,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.notifications_none_rounded,
                              color: AppColors.ink.withValues(alpha: 0.35),
                              size: 20,
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Notifications are coming soon!'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Sign out button
                      Semantics(
                        label: 'Sign out',
                        button: true,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.logout_rounded,
                              color: AppColors.ink,
                              size: 20,
                            ),
                            onPressed: () => _showSignOutDialog(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Greeting & Headline
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'What are you craving today?',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Order from top-rated restaurants near your location.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      onChanged: (val) {
                        _debounceTimer?.cancel();
                        _debounceTimer = Timer(const Duration(milliseconds: 300), () {
                          ref.read(searchQueryProvider.notifier).state = val;
                          if (val.trim().isNotEmpty) {
                            _saveRecentSearch(val);
                          }
                        });
                      },
                      onSubmitted: (val) {
                        if (val.trim().isNotEmpty) {
                          _saveRecentSearch(val);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Search food, groceries, dishes…',
                        hintStyle: const TextStyle(
                          color: AppColors.lightInk,
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AppColors.mutedInk,
                                  size: 18,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  _debounceTimer?.cancel();
                                  ref.read(searchQueryProvider.notifier).state =
                                      '';
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ),

                // Recent Searches UI
                if (_searchFocusNode.hasFocus && _searchController.text.isEmpty && _recentSearches.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.lg, top: 8),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Recent Searches',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: AppColors.mutedInk,
                                ),
                              ),
                              GestureDetector(
                                onTap: _clearRecentSearches,
                                child: const Text(
                                  'Clear all',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _recentSearches.map((query) => ActionChip(
                              label: Text(query),
                              backgroundColor: AppColors.primarySoft,
                              side: BorderSide.none,
                              labelStyle: const TextStyle(
                                fontSize: 12,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                              onPressed: () {
                                _searchController.text = query;
                                ref.read(searchQueryProvider.notifier).state = query;
                                _saveRecentSearch(query);
                                _searchFocusNode.unfocus();
                              },
                            )).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: AppSpacing.lg),

                // Promotional Banner
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.28),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'LIMITED OFFER',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                '30% OFF on your\nfirst 3 orders!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Use code MEAL30 (Checkout coming soon)',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('🍔', style: TextStyle(fontSize: 48)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Categories Section Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Categories',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => context.push('/categories'),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Text(
                            'See All',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                // Horizontal Categories List
                const CategoryCarousel(),

                const SizedBox(height: AppSpacing.md),

                // Section Title for Items
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        selectedCategory == 'all'
                            ? 'Recommended for you'
                            : 'Featured in ${_getCategoryName(categoriesAsync.value, selectedCategory)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Filters and sorting',
                        onPressed: () => _showFilters(context),
                        icon: Icon(
                          Icons.tune_rounded,
                          color: ref.watch(catalogFiltersProvider).isActive
                              ? AppColors.primary
                              : AppColors.mutedInk,
                        ),
                      ),
                      if (selectedCategory != 'all')
                        InkWell(
                          onTap: () {
                            ref.read(selectedCategoryProvider.notifier).state =
                                'all';
                          },
                          child: const Text(
                            'Show all',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.mutedInk,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Items List
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: CatalogItemList(searchController: _searchController),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getCategoryName(List<Category>? categories, String id) {
    if (categories == null) return id;
    final match = categories.firstWhere(
      (c) => c.id == id,
      orElse: () => Category(id: id, name: id, imageUrl: ''),
    );
    return match.name;
  }
}
