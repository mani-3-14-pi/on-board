import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/saved_address.dart';
import '../providers/address_providers.dart';
import '../providers/location_providers.dart';

class AddressBookScreen extends ConsumerWidget {
  const AddressBookScreen({super.key});

  Future<void> _editAddress(
    BuildContext context,
    WidgetRef ref, {
    SavedAddress? address,
  }) async {
    final labelController = TextEditingController(
      text: address?.label ?? 'Home',
    );
    final fullAddressController = TextEditingController(
      text: address?.fullAddress ?? '',
    );
    final landmarkController = TextEditingController(
      text: address?.landmark ?? '',
    );
    final contactController = TextEditingController(
      text: address?.contactName ?? '',
    );
    final phoneController = TextEditingController(text: address?.phone ?? '');
    var isDefault = address?.isDefault ?? false;

    String? labelError;
    String? fullAddressError;
    String? phoneError;

    final result = await showDialog<SavedAddress>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(address == null ? 'Add address' : 'Edit address'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: labelController,
                  decoration: InputDecoration(
                    labelText: 'Label (Home, Work, Other)',
                    errorText: labelError,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: fullAddressController,
                  decoration: InputDecoration(
                    labelText: 'Full address',
                    errorText: fullAddressError,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: landmarkController,
                  decoration: const InputDecoration(
                    labelText: 'Landmark (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contactController,
                  decoration: const InputDecoration(
                    labelText: 'Contact name (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  decoration: InputDecoration(
                    labelText: 'Contact phone (optional)',
                    errorText: phoneError,
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use as default'),
                  value: isDefault,
                  onChanged: (value) => setDialogState(() => isDefault = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final label = labelController.text.trim();
                final fullAddress = fullAddressController.text.trim();
                final phone = phoneController.text.trim();

                var hasError = false;
                setDialogState(() {
                  labelError = null;
                  fullAddressError = null;
                  phoneError = null;

                  final cleanLabel = label.toLowerCase();
                  if (cleanLabel.isNotEmpty &&
                      cleanLabel != 'home' &&
                      cleanLabel != 'work' &&
                      cleanLabel != 'other') {
                    labelError = 'Label must be Home, Work, or Other';
                    hasError = true;
                  }

                  if (fullAddress.isEmpty) {
                    fullAddressError = 'Full address is required';
                    hasError = true;
                  }

                  if (phone.isNotEmpty) {
                    final digits = phone.replaceAll(RegExp(r'\D'), '');
                    if (digits.length < 8) {
                      phoneError = 'Phone must be at least 8 digits';
                      hasError = true;
                    }
                  }
                });

                if (hasError) return;

                Navigator.pop(
                  dialogContext,
                  SavedAddress(
                    id: address?.id ?? '',
                    label: label.isEmpty ? 'Other' : label,
                    fullAddress: fullAddress,
                    landmark: landmarkController.text.trim().isEmpty
                        ? null
                        : landmarkController.text.trim(),
                    contactName: contactController.text.trim().isEmpty
                        ? null
                        : contactController.text.trim(),
                    phone: phone.isEmpty ? null : phone,
                    latitude: address?.latitude,
                    longitude: address?.longitude,
                    isDefault: isDefault,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    labelController.dispose();
    fullAddressController.dispose();
    landmarkController.dispose();
    contactController.dispose();
    phoneController.dispose();

    if (result == null) return;
    final successId = await ref.read(addressActionsProvider).save(result);
    if (successId != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(address == null
              ? 'Address saved successfully'
              : 'Address updated successfully'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressesAsync = ref.watch(savedAddressesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Saved addresses'),
        actions: [
          IconButton(
            tooltip: 'Add address',
            onPressed: () => _editAddress(context, ref),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: addressesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('Unable to load addresses: $error')),
        data: (addresses) {
          if (addresses.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 52,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'No saved addresses yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Add an address to make delivery selection faster.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.mutedInk),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      onPressed: () => _editAddress(context, ref),
                      child: const Text('Add address'),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: addresses.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final address = addresses[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primarySoft,
                    child: Icon(
                      address.label.toLowerCase() == 'work'
                          ? Icons.work_outline
                          : Icons.home_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Row(
                    children: [
                      Text(
                        address.label,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      if (address.isDefault) ...[
                        const SizedBox(width: 8),
                        const Chip(label: Text('Default')),
                      ],
                    ],
                  ),
                  subtitle: Text(address.fullAddress),
                  isThreeLine: true,
                  onTap: () async {
                    ref
                        .read(locationNotifierProvider.notifier)
                        .selectSavedAddress(address);
                    await ref
                        .read(addressActionsProvider)
                        .setDefault(address.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Delivery address selected')),
                      );
                      Navigator.pop(context, address);
                    }
                  },
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'edit') {
                        await _editAddress(context, ref, address: address);
                      } else if (value == 'default') {
                        await ref
                            .read(addressActionsProvider)
                            .setDefault(address.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Set as default address')),
                          );
                        }
                      } else if (value == 'delete') {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete address?'),
                            content: const Text('Are you sure you want to delete this address? This action cannot be undone.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await ref
                              .read(addressActionsProvider)
                              .delete(address.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Address deleted')),
                            );
                          }
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'default',
                        child: Text('Set as default'),
                      ),
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
