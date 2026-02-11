import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/providers/items_provider.dart';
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
  late PageController _controller;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.index;
    _controller = PageController(initialPage: 1000 + widget.index);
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

  @override
  Widget build(BuildContext context) {
    final categoriesList = categories.entries.toList();

    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        title: Row(
          children: [
            Icon(
              categoriesList[_currentPage].value['icon'] as IconData,
              size: 28,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            const SizedBox(width: 12),
            Text(
              categoriesList[_currentPage].value['title']! as String,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle),
            iconSize: 26,
            color: Theme.of(context).colorScheme.onPrimary,
            onPressed: () =>
                _navigateToCreateItem(categoriesList[_currentPage].key),
            tooltip: 'Novo item',
          ),
        ],
      ),
      body: PageView.builder(
        onPageChanged: (index) =>
            setState(() => _currentPage = index % categoriesList.length),
        controller: _controller,
        itemBuilder: (ctx, index) {
          final actualIndex = index % categoriesList.length;
          final category = categoriesList[actualIndex].key;

          // Get items for the current category
          final categoryItems = ref
              .watch(itemProvider)
              .where((item) => item.category == category)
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
    _controller.dispose();
    super.dispose();
  }
}
