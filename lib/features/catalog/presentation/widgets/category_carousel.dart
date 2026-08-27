import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/catalog_providers.dart';

class CategoryCarousel extends ConsumerWidget {
  const CategoryCarousel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return SizedBox(
      height: 98,
      child: categoriesAsync.when(
        data: (categories) => ListView.separated(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
          ),
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, index) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = selectedCategory == category.id;

            return GestureDetector(
              onTap: () {
                ref.read(selectedCategoryProvider.notifier).state = category.id;
              },
              child: Semantics(
                label: 'Category: ${category.name}',
                selected: isSelected,
                button: true,
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? AppColors.primary.withValues(alpha: 0.24)
                                : Colors.black.withValues(alpha: 0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          category.imageUrl,
                          style: const TextStyle(fontSize: 26),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      category.name,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        loading: () => ListView.separated(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
          ),
          scrollDirection: Axis.horizontal,
          itemCount: 6,
          separatorBuilder: (_, index) => const SizedBox(width: 12),
          itemBuilder: (_, index) => Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        error: (err, stack) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Failed to load categories.',
                style: TextStyle(color: AppColors.error, fontSize: 13),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => ref.invalidate(categoriesStreamProvider),
                child: const Text(
                  'Retry',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
