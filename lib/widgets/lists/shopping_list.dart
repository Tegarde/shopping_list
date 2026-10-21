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
  bool _loading = true;
  bool _failed = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await ref.read(itemProvider.notifier).loadItems();
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(sortedItemsProvider);

    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_failed) {
      return Center(
        child: FilledButton.icon(
          onPressed: () {
            setState(() => _loading = true);
            _load();
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Tentar carregar a lista novamente'),
        ),
      );
    }

    return itemsAsync.when(
      data: (allItems) {
        final lowStockItems = allItems
            .where((item) => item.availableQuantity <= item.thresholdQuantity)
            .toList();

        if (lowStockItems.isEmpty) {
          return EmptyMessage(
            message: 'Tudo em dia! Nenhum produto precisa de reposição.',
            icon: Icons.check_circle,
          );
        }

        return ShoppingListCard(lowStockItems: lowStockItems);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(
        child: TextButton.icon(
          onPressed: () => ref.invalidate(sortedItemsProvider),
          icon: const Icon(Icons.refresh),
          label: const Text('Tentar ordenar a lista novamente'),
        ),
      ),
    );
  }
}
