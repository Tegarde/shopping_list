import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/item.dart';

class ItemProvider extends StateNotifier<List<Item>> {
  ItemProvider() : super([]);

  String get _userId => FirebaseAuth.instance.currentUser!.uid;

  Future<void> addItem(Item item) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(_userId)
        .collection('items')
        .add({
          'name': item.name,
          'name_lower': item.name.toLowerCase(),
          'availableQuantity': item.availableQuantity,
          'category': item.category.name,
          'neededQuantity': item.neededQuantity,
          'thresholdQuantity': item.thresholdQuantity,
        });
    await loadItems();
  }

  Future<void> loadItems() async {
    final items = await FirebaseFirestore.instance
        .collection('users')
        .doc(_userId)
        .collection('items')
        .orderBy('name_lower', descending: false)
        .get();

    if (items.docs.isEmpty) {
      state = [];
      return;
    }
    state = items.docs.map((doc) => Item.fromFirestore(doc)).toList();
  }

  Future<void> updateItem(Item item) async {
    if (item.id == null) return;
    
    await FirebaseFirestore.instance
        .collection('users')
        .doc(_userId)
        .collection('items')
        .doc(item.id)
        .update({
          'name': item.name,
          'name_lower': item.name.toLowerCase(),
          'availableQuantity': item.availableQuantity,
          'category': item.category.name,
          'neededQuantity': item.neededQuantity,
          'thresholdQuantity': item.thresholdQuantity,
        });
    await loadItems();
  }

  Future<void> deleteItem(String itemId) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(_userId)
        .collection('items')
        .doc(itemId)
        .delete();
    await loadItems();
  }

  List<Item> getItemsByCategory(Category category) {
    return state.where((item) => item.category == category).toList();
  }

  List<Item> getLowStockItems() {
    return state
        .where((item) => item.availableQuantity <= item.thresholdQuantity)
        .toList();
  }

  List<Item> getLowStockItemsByCategory(Category category) {
    return state
        .where((item) =>
            item.category == category &&
            item.availableQuantity < item.thresholdQuantity)
        .toList();
  }

  Future<bool> itemExists(String itemName) async {
    final result = await FirebaseFirestore.instance
        .collection('users')
        .doc(_userId)
        .collection('items')
        .where('name_lower', isEqualTo: itemName.toLowerCase())
        .limit(1)
        .get();
    return result.docs.isNotEmpty;
  }

  List<Item> getItems() {
    return state;
  }
}

final itemProvider = StateNotifierProvider<ItemProvider, List<Item>>(
  (ref) => ItemProvider(),
);
