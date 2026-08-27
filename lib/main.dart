import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> seedFirestoreData() async {
  final firestore = FirebaseFirestore.instance;

  debugPrint('--- Force Seeding Firestore categories... ---');
  final categories = {
    'pizza': {
      'name': 'Pizza',
      'imageUrl': '🍕',
      'itemCount': 3,
      'sortOrder': 1,
      'isActive': true,
    },
    'burgers': {
      'name': 'Burgers',
      'imageUrl': '🍔',
      'itemCount': 3,
      'sortOrder': 2,
      'isActive': true,
    },
    'desserts': {
      'name': 'Desserts',
      'imageUrl': '🍰',
      'itemCount': 2,
      'sortOrder': 3,
      'isActive': true,
    },
    'healthy': {
      'name': 'Healthy',
      'imageUrl': '🥗',
      'itemCount': 2,
      'sortOrder': 4,
      'isActive': true,
    },
  };

  for (final entry in categories.entries) {
    await firestore.collection('categories').doc(entry.key).set(entry.value);
  }

  debugPrint('--- Seeding Firestore items... ---');
  final items = {
    'item_001': {
      'title': 'Margherita Pizza',
      'categoryId': 'pizza',
      'imageUrl':
          'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=500',
      'price': 12.99,
      'rating': 4.8,
      'restaurant': 'Pizza Paradiso',
      'cuisine': 'Italian, Pizza',
      'deliveryMin': 20,
      'deliveryMax': 30,
      'isActive': true,
      'sortOrder': 1,
      'badge': 'Popular',
    },
    'item_002': {
      'title': 'Pepperoni Feast',
      'categoryId': 'pizza',
      'imageUrl':
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500',
      'price': 14.99,
      'rating': 4.6,
      'restaurant': 'Roma Kitchen',
      'cuisine': 'Italian, Pizza',
      'deliveryMin': 25,
      'deliveryMax': 35,
      'isActive': true,
      'sortOrder': 2,
    },
    'item_003': {
      'title': 'Veggie Supreme',
      'categoryId': 'pizza',
      'imageUrl':
          'https://images.unsplash.com/photo-1571066811602-71683a3f680d?w=500',
      'price': 13.49,
      'rating': 4.7,
      'restaurant': 'Roma Kitchen',
      'cuisine': 'Italian, Vegetarian',
      'deliveryMin': 20,
      'deliveryMax': 30,
      'isActive': true,
      'sortOrder': 3,
    },
    'item_004': {
      'title': 'Classic Cheese Burger',
      'categoryId': 'burgers',
      'imageUrl':
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500',
      'price': 8.99,
      'rating': 4.5,
      'restaurant': 'Burger Joint',
      'cuisine': 'American, Burgers',
      'deliveryMin': 15,
      'deliveryMax': 25,
      'isActive': true,
      'sortOrder': 1,
      'badge': 'Best Seller',
    },
    'item_005': {
      'title': 'Double Bacon Burger',
      'categoryId': 'burgers',
      'imageUrl':
          'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=500',
      'price': 11.99,
      'rating': 4.7,
      'restaurant': 'Burger Joint',
      'cuisine': 'American, Burgers',
      'deliveryMin': 15,
      'deliveryMax': 25,
      'isActive': true,
      'sortOrder': 2,
    },
    'item_006': {
      'title': 'Spicy Crispy Chicken',
      'categoryId': 'burgers',
      'imageUrl':
          'https://images.unsplash.com/photo-1625813506062-0aeb1d7a094b?w=500',
      'price': 9.49,
      'rating': 4.4,
      'restaurant': 'Wild Wings',
      'cuisine': 'American, Chicken',
      'deliveryMin': 20,
      'deliveryMax': 30,
      'isActive': true,
      'sortOrder': 3,
    },
    'item_007': {
      'title': 'Chocolate Fudge Cake',
      'categoryId': 'desserts',
      'imageUrl':
          'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=500',
      'price': 5.99,
      'rating': 4.9,
      'restaurant': 'Sweet Treats',
      'cuisine': 'Desserts, Bakery',
      'deliveryMin': 10,
      'deliveryMax': 20,
      'isActive': true,
      'sortOrder': 1,
      'badge': 'Indulgent',
    },
    'item_008': {
      'title': 'Red Velvet Cupcake',
      'categoryId': 'desserts',
      'imageUrl':
          'https://images.unsplash.com/photo-1614707267537-b85acf00c4b8?w=500',
      'price': 3.49,
      'rating': 4.8,
      'restaurant': 'Sweet Treats',
      'cuisine': 'Desserts, Bakery',
      'deliveryMin': 10,
      'deliveryMax': 15,
      'isActive': true,
      'sortOrder': 2,
    },
    'item_009': {
      'title': 'Greek Quinoa Salad',
      'categoryId': 'healthy',
      'imageUrl':
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=500',
      'price': 9.99,
      'rating': 4.5,
      'restaurant': 'Green & Lean',
      'cuisine': 'Healthy, Vegetarian',
      'deliveryMin': 15,
      'deliveryMax': 25,
      'isActive': true,
      'sortOrder': 1,
    },
    'item_010': {
      'title': 'Avocado Toast Combo',
      'categoryId': 'healthy',
      'imageUrl':
          'https://images.unsplash.com/photo-1541532713592-79a0317b6b77?w=500',
      'price': 10.49,
      'rating': 4.6,
      'restaurant': 'Green & Lean',
      'cuisine': 'Healthy, Breakfast',
      'deliveryMin': 15,
      'deliveryMax': 25,
      'isActive': true,
      'sortOrder': 2,
    },
  };

  for (final entry in items.entries) {
    await firestore.collection('items').doc(entry.key).set(entry.value);
  }
  debugPrint('--- Firestore seeding completed successfully! ---');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Run the database seeder
  try {
    await seedFirestoreData();
  } catch (e) {
    debugPrint('Error seeding Firestore: $e');
  }

  runApp(const ProviderScope(child: MealMateApp()));
}
