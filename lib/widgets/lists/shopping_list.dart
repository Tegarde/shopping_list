import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/widgets/empty_message.dart';
import 'package:shopping_list/widgets/cards/item_card.dart';

class ShoppingList extends ConsumerStatefulWidget {
  const ShoppingList({super.key});

  @override
  ConsumerState<ShoppingList> createState() => _ShoppingListState();
}

class _ShoppingListState extends ConsumerState<ShoppingList> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Load items when widget initializes
    ref.read(itemProvider.notifier).loadItems().then((_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final allItems = ref.watch(itemProvider);
    final lowStockItems = allItems
        .where((item) => item.availableQuantity < item.thresholdQuantity)
        .toList();

    if (lowStockItems.isEmpty) {
      return EmptyMessage(
        message: "Nenhum item precisa ser reposto",
        icon: Icons.check_circle,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: lowStockItems.length,
      itemBuilder: (context, index) {
        final item = lowStockItems[index];

        return ItemCard(
          item: item,
          isInShoppingList: true,
          onInteraction: () {},
        );
      },
    );
  }
}
