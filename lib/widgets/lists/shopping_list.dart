import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/providers/items_provider.dart';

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
    final lowStockItems =
        ref.read(itemProvider.notifier).getLowStockItems();

    if (lowStockItems.isEmpty) {
      return Center(
        child: Text(
          'Nenhum item precisa ser reposto',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      );
    }

    return ListView.builder(
      itemCount: lowStockItems.length,
      itemBuilder: (context, index) {
        final item = lowStockItems[index];
        final difference = item.neededQuantity - item.availableQuantity;

        return ListTile(
          title: Text(item.name),
          subtitle: Text('Faltam ${difference.toStringAsFixed(1)} unidades'),
        );
      },
    );
  }
}

