import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/providers/categories_provider.dart';
import 'package:shopping_list/widgets/empty_message.dart';
import 'package:shopping_list/widgets/forms/create_item_form.dart';
import 'package:shopping_list/widgets/cards/item_card.dart';
import 'package:shopping_list/widgets/forms/edit_item_form.dart';

class ItemsList extends ConsumerStatefulWidget {
  const ItemsList({super.key, required this.index});

  final int index;

  @override
  ConsumerState<ItemsList> createState() => _ItemsListState();
}

class _ItemsListState extends ConsumerState<ItemsList> {
  PageController? _controller;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.index;
    // Load items when widget initializes
    ref.read(itemProvider.notifier).loadItems();
  }

  void _navigateToCreateItem(Category category) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CreateItemScreen(category: category),
    );
  }

  void _navigateToEditItem(Item item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => EditItemScreen(item: item),
    );
  }

  void _deleteItem(String itemId) {
    ref.read(itemProvider.notifier).deleteItem(itemId);
  }

  Future<void> _deleteCurrentCategory(Category category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apagar categoria?'),
        content: Text('A categoria "${category.title}" será apagada.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final categoryItems = ref
        .read(itemProvider.notifier)
        .getItemsByCategory(category);
    if (categoryItems.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não é possível apagar uma categoria com itens associados.',
          ),
        ),
      );
      return;
    }

    try {
      await ref.read(categoryProvider.notifier).deleteCategory(category.name);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Categoria apagada com sucesso.')),
      );
    } on FirebaseException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível apagar a categoria.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesList = ref.watch(categoryProvider);

    if (categoriesList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    _controller ??= PageController(
      initialPage: 1000 - (1000 % categoriesList.length) + widget.index,
    );

    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        title: Row(
          children: [
            Icon(
              categoriesList[_currentPage].icon,
              size: 28,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                categoriesList[_currentPage].title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle),
            iconSize: 26,
            color: Theme.of(context).colorScheme.onSurface,
            onPressed: () =>
                _navigateToCreateItem(categoriesList[_currentPage]),
            tooltip: 'Novo item',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            iconSize: 26,
            color: Theme.of(context).colorScheme.onSurface,
            onPressed: () =>
                _deleteCurrentCategory(categoriesList[_currentPage]),
            tooltip: 'Apagar categoria',
          ),
        ],
      ),
      body: PageView.builder(
        onPageChanged: (index) =>
            setState(() => _currentPage = index % categoriesList.length),
        controller: _controller,
        itemBuilder: (ctx, index) {
          final actualIndex = index % categoriesList.length;
          final category = categoriesList[actualIndex];

          // Get items for the current category
          final categoryItems = ref
              .watch(itemProvider)
              .where((item) => item.category.name == category.name)
              .toList();

          if (categoryItems.isEmpty) {
            return EmptyMessage(
              message: "Nenhum item para esta categoria",
              icon: Icons.inbox,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: categoryItems.length,
            itemBuilder: (context, itemIndex) {
              final item = categoryItems[itemIndex];
              return InkWell(
                onTap: () => _navigateToEditItem(item),
                child: ItemCard(
                  key: ValueKey(item.id ?? item.name),
                  item: item,
                  isInShoppingList: false,
                  onInteraction: () {
                    _deleteItem(item.id!);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
