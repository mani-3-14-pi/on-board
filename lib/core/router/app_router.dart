import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/catalog/presentation/screens/browse_screen.dart';
import '../../features/catalog/presentation/screens/restaurant_details_screen.dart';
import '../../features/catalog/domain/catalog_item.dart';
import '../../features/location/presentation/screens/address_book_screen.dart';
import '../../features/categories/presentation/screens/categories_screen.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: GoRouterRefreshStream(authRepository.authStateChanges()),
    redirect: (context, state) {
      final user = authRepository.currentUser;
      final isAuthenticated = user != null;
      final isLoggingIn = state.matchedLocation == '/login';
      final isVerifyingOtp = state.matchedLocation == '/otp';

      // Authenticated users should not be on login or otp screens
      if (isAuthenticated) {
        if (isLoggingIn || isVerifyingOtp) {
          return '/home';
        }
        return null;
      }

      // Unauthenticated users cannot access protected routes
      if (!isLoggingIn && !isVerifyingOtp) {
        return '/login';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/otp',
        name: 'otp',
        builder: (context, state) => const OtpScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const BrowseScreen(),
      ),
      GoRoute(
        path: '/categories',
        name: 'categories',
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/addresses',
        name: 'addresses',
        builder: (context, state) => const AddressBookScreen(),
      ),
      GoRoute(
        path: '/restaurant-details',
        name: 'restaurantDetails',
        builder: (context, state) {
          final item = state.extra;
          if (item is! CatalogItem) {
            return const Scaffold(
              body: Center(child: Text('Restaurant details unavailable')),
            );
          }
          return RestaurantDetailsScreen(item: item);
        },
      ),
    ],
  );
});
