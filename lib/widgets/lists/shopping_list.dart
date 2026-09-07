import 'package:flutter/material.dart';
import 'package:shopping_list/widgets/cards/shopping_list_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/providers/groq_provider.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/widgets/empty_message.dart';

class ShoppingList extends ConsumerStatefulWidget {
  const ShoppingList({super.key});

  @override
  ConsumerState<ShoppingList> createState() => _ShoppingListState();
}

class _ShoppingListState extends ConsumerState<ShoppingList> {
  @override
  void initState() {
    super.initState();
    // Load items when widget initializes
    ref.read(itemProvider.notifier).loadItems();
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(sortedItemsProvider);

    return itemsAsync.when(
      data: (allItems) {
        final lowStockItems = allItems
            .where((item) => item.availableQuantity <= item.thresholdQuantity)
            .toList();

        if (lowStockItems.isEmpty) {
          return EmptyMessage(
            message: "Nenhum item precisa ser reposto",
            icon: Icons.check_circle,
          );
        }

        return ShoppingListCard(lowStockItems: lowStockItems);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}
