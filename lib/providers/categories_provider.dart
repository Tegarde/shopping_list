import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shopping_list/models/category.dart';

class CategoriesProvider extends StateNotifier<List<Category>> {
  CategoriesProvider() : super([]) {
    loadCategories().catchError((_) {});
  }

  final _collection = FirebaseFirestore.instance.collection('categories');

  Future<void> loadCategories() async {
    final snapshot = await _collection.get();

    if (snapshot.docs.isEmpty) {
      await _seedDefaults();
      return loadCategories();
    }

    state =
        snapshot.docs
            .map((doc) => Category.fromFirestore(doc.id, doc.data()))
            .toList()
          ..sort(
            (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
          );
  }

  Future<void> addCategory({
    required String title,
    required IconData icon,
    required String iconName,
  }) async {
    final normalizedTitle = title.trim();
    final existing = await _collection
        .where('title_lower', isEqualTo: normalizedTitle.toLowerCase())
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      throw const CategoryAlreadyExistsException();
    }

    final document = _collection.doc();
    await document.set({
      'title': normalizedTitle,
      'title_lower': normalizedTitle.toLowerCase(),
      'icon_name': iconName,
      'icon_code_point': icon.codePoint,
    });
    await loadCategories();
  }

  Future<void> deleteCategory(String categoryName) async {
    await _collection.doc(categoryName).delete();
    await loadCategories();
  }

  Future<void> _seedDefaults() async {
    final batch = FirebaseFirestore.instance.batch();
    for (final category in Category.defaults) {
      batch.set(_collection.doc(category.name), {
        'title': category.title,
        'title_lower': category.title.toLowerCase(),
        'icon_name': category.iconName,
        'icon_code_point': category.icon.codePoint,
      });
    }
    await batch.commit();
  }
}

class CategoryAlreadyExistsException implements Exception {
  const CategoryAlreadyExistsException();
}

final categoryProvider =
    StateNotifierProvider<CategoriesProvider, List<Category>>(
      (ref) => CategoriesProvider(),
    );
