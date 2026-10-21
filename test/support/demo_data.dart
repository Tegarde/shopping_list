import 'package:flutter_riverpod/legacy.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/providers/categories_provider.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/providers/layout_provider.dart';
import 'package:shopping_list/services/voice_assistant_service.dart';

final demoItems = [
  Item(
    id: 'apples',
    name: 'Maçãs',
    category: Category.defaults[1],
    availableQuantity: 1,
    neededQuantity: 6,
    thresholdQuantity: 2,
  ),
  Item(
    id: 'milk',
    name: 'Leite meio-gordo',
    category: Category.defaults[2],
    availableQuantity: 0,
    neededQuantity: 4,
    thresholdQuantity: 1,
  ),
  Item(
    id: 'spinach',
    name: 'Espinafres',
    category: Category.defaults[0],
    availableQuantity: 0,
    neededQuantity: 1,
    thresholdQuantity: 1,
  ),
  Item(
    id: 'yogurt',
    name: 'Iogurte natural',
    category: Category.defaults[2],
    availableQuantity: 8,
    neededQuantity: 6,
    thresholdQuantity: 2,
  ),
];
const demoLayouts = [
  Layout(
    id: 'store1',
    name: 'Continente',
    aisles: [
      Aisle(name: 'Corredor 1', categories: ['Frutas', 'Vegetais']),
      Aisle(name: 'Corredor 2', categories: ['Laticínios', 'Congelados']),
      Aisle(name: 'Corredor 3', categories: ['Higiene', 'Limpeza', 'Outros']),
    ],
  ),
  Layout(
    id: 'store2',
    name: 'Pingo Doce',
    aisles: [
      Aisle(name: 'Corredor 1', categories: ['Frutas', 'Vegetais']),
    ],
  ),
];

class MemoryItems extends ItemProvider {
  MemoryItems() {
    state = [...demoItems];
  }
  bool failUpdates = false;
  @override
  Object? get mutationScope => 'test-user';
  @override
  Future<void> transactItem(String id, Item? Function(Item?) transform) async {
    if (failUpdates) throw Exception('offline');
    final matches = state.where((item) => item.id == id);
    final result = transform(matches.isEmpty ? null : matches.first);
    state = [
      for (final item in state)
        if (item.id != id) item else if (result != null) result,
      if (matches.isEmpty && result != null) result,
    ];
  }

  @override
  Future<void> loadItems() async {}
  @override
  Future<void> updateItem(Item item) async {
    if (failUpdates) throw Exception('offline');
    state = [
      for (final current in state)
        if (current.id == item.id) item else current,
    ];
  }

  @override
  Future<bool> itemExists(String name) async =>
      state.any((item) => item.name == name);
  @override
  Future<void> addItem(Item item) async {
    state = [...state, item];
  }
}

class MemoryCategories extends StateNotifier<List<Category>>
    implements CategoriesProvider {
  MemoryCategories() : super(Category.defaults);
  @override
  Future<void> loadCategories() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MemoryLayouts extends StateNotifier<List<Layout>>
    implements LayoutProvider {
  MemoryLayouts() : super(demoLayouts);
  @override
  Future<void> loadLayouts() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class SilentVoice implements VoiceAssistantService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
