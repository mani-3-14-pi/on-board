import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/address_repository.dart';
import '../../domain/saved_address.dart';

final addressRepositoryProvider = Provider<AddressRepository?>((ref) {
  final user = ref.watch(authRepositoryProvider).currentUser;
  if (user == null) return null;
  return AddressRepository(userId: user.uid);
});

final savedAddressesProvider = StreamProvider<List<SavedAddress>>((ref) {
  final repository = ref.watch(addressRepositoryProvider);
  return repository?.watchAddresses() ?? Stream.value(const <SavedAddress>[]);
});

final selectedSavedAddressProvider =
    NotifierProvider<SelectedSavedAddressNotifier, SavedAddress?>(
      SelectedSavedAddressNotifier.new,
    );

class SelectedSavedAddressNotifier extends Notifier<SavedAddress?> {
  @override
  SavedAddress? build() => null;
}

final addressActionsProvider = Provider<AddressActions>((ref) {
  final repository = ref.watch(addressRepositoryProvider);
  return AddressActions(repository);
});

class AddressActions {
  const AddressActions(this._repository);

  final AddressRepository? _repository;

  Future<String?> save(SavedAddress address) async {
    final repository = _repository;
    if (repository == null) return null;
    return repository.saveAddress(address);
  }

  Future<void> setDefault(String addressId) async {
    await _repository?.setDefault(addressId);
  }

  Future<void> delete(String addressId) async {
    await _repository?.deleteAddress(addressId);
  }
}
