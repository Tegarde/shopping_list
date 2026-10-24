import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/models/item_change.dart';
import 'package:flutter/foundation.dart' show protected;

class ItemProvider extends StateNotifier<List<Item>> {
  ItemProvider() : super([]);

  String get _userId => FirebaseAuth.instance.currentUser!.uid;

  @protected
  Object? get mutationScope => FirebaseAuth.instance.currentUser?.uid;

  Object? get inventoryScope => mutationScope;

  /// Voice and UI mutations must read the current stock inside a transaction.
  Future<UndoableItemAction> adjustStock(String id, double delta) {
    if (!delta.isFinite || delta == 0) {
      throw ArgumentError('A alteração de quantidade deve ser finita e diferente de zero.');
    }
    return _change(id, (current) {
      if (current == null) throw StateError('Produto indisponível.');
      final next = current.availableQuantity + delta;
      if (!next.isFinite || next < 0) {
        throw StateError('Stock insuficiente ou quantidade inválida. Stock atual: ${current.availableQuantity}.');
      }
      return current.copyWith(availableQuantity: next);
    }, stockOnly: true);
  }

  Future<UndoableItemAction> setStock(String id, double quantity) {
    if (!quantity.isFinite || quantity < 0) {
      throw ArgumentError('A quantidade deve ser finita e não negativa.');
    }
    return _change(id, (current) {
      if (current == null) throw StateError('Produto indisponível.');
      return current.copyWith(availableQuantity: quantity);
    }, stockOnly: true);
  }

  /// Applies one atomic change and updates local state only after it commits.
  @protected
  Future<void> transactItem(
    String id,
    Item? Function(Item? current) transform,
  ) async {
    final userId = _userId;
    final reference = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('items')
        .doc(id);
    final categories = {
      for (final item in state) item.category.name: item.category,
    };
    final result = await FirebaseFirestore.instance.runTransaction<Item?>((
      transaction,
    ) async {
      final snapshot = await transaction.get(reference);
      final current = snapshot.exists
          ? Item.fromFirestore(snapshot, categories: categories)
          : null;
      final next = transform(current);
      if (next == null) {
        transaction.delete(reference);
      } else {
        transaction.set(reference, next.toFirestore(), SetOptions(merge: true));
      }
      return next;
    });
    if (!mounted || FirebaseAuth.instance.currentUser?.uid != userId) return;
    state = [
      for (final item in state)
        if (item.id != id) item,
      if (result != null) result,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  Future<UndoableItemAction> _change(
    String id,
    Item? Function(Item? current) transform, {
    bool stockOnly = false,
  }) async {
    final scope = mutationScope;
    late ItemChange change;
    await transactItem(id, (current) {
      final next = transform(current);
      change = ItemChange(before: current, after: next, stockOnly: stockOnly);
      return next;
    });
    return UndoableItemAction(change, () async {
      if (mutationScope != scope) throw StateError('A sessão mudou.');
      await transactItem(id, change.undoFrom);
    });
  }

  Future<UndoableItemAction> purchaseItem(String id, double quantity) {
    if (!quantity.isFinite || quantity <= 0) {
      throw ArgumentError('Quantidade inválida.');
    }
    return _change(id, (current) {
      if (current == null) throw StateError('Produto indisponível.');
      final stock = current.availableQuantity + quantity;
      if (!stock.isFinite) throw ArgumentError('Quantidade inválida.');
      return current.copyWith(availableQuantity: stock);
    }, stockOnly: true);
  }

  Future<UndoableItemAction> consumeItem(String id) => _change(id, (current) {
    if (current == null || current.availableQuantity <= 0) {
      throw StateError('Sem stock disponível.');
    }
    return current.copyWith(
      availableQuantity: (current.availableQuantity - 1).clamp(
        0.0,
        double.infinity,
      ),
    );
  }, stockOnly: true);

  Future<UndoableItemAction> deleteItemWithUndo(String id) =>
      _change(id, (current) {
        if (current == null) throw StateError('Produto indisponível.');
        return null;
      });

  Future<UndoableItemAction> updateItemWithUndo(Item item) {
    if (item.id == null) throw StateError('Produto indisponível.');
    return _change(item.id!, (current) {
      if (current == null) throw StateError('Produto indisponível.');
      return item;
    });
  }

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
    final categorySnapshot = await FirebaseFirestore.instance
        .collection('categories')
        .get();
    final categories = {
      for (final doc in categorySnapshot.docs)
        doc.id: Category.fromFirestore(doc.id, doc.data()),
    };
    state = items.docs
        .map((doc) => Item.fromFirestore(doc, categories: categories))
        .toList();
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
    return state.where((item) => item.category.name == category.name).toList();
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
