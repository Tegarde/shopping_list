import 'package:flutter_riverpod/legacy.dart';

class ItemsProvider extends StateNotifier<List> {

  ItemsProvider() : super([]);
}

final itemsProvider = StateNotifierProvider<ItemsProvider, List>((ref) => ItemsProvider());