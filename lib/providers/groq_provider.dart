import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/services/groq_service.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/providers/selected_layout_provider.dart';

/// Provides a singleton instance of the Groq service
final groqServiceProvider = Provider((ref) {
  return GroqService();
});


final sortItemsProvider = FutureProvider.family((
  ref,
  ({List<Item> items, Layout layout}) params,
) async {
  final groqService = ref.read(groqServiceProvider);
  return groqService.sortItems(items: params.items, layout: params.layout);
});

final sortedItemsProvider = FutureProvider<List<Item>>((ref) async {
  final items = ref.watch(itemProvider);
  final layout = ref.watch(selectedLayoutProvider);
  if (layout != null) {
    final groqService = ref.read(groqServiceProvider);
    return await groqService.sortItems(items: items, layout: layout);
  } else {
    return items;
  }
});
