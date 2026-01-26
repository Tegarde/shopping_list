import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/widgets/forms/create_item_form.dart';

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

  @override
  Widget build(BuildContext context) {
    final categoriesList = categories.entries.toList();

    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        title: Row(
          children: [
            Icon(
              Icons.inventory_2_rounded,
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
            onPressed: () => _navigateToCreateItem(
              categoriesList[_currentPage].key,
            ),
            tooltip: 'Novo item',
          )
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
          final categoryItems =
              ref.read(itemProvider.notifier).getItemsByCategory(category);

          if (categoryItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox,
                    size: 64,
                    color: Theme.of(context).primaryColor.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhum item para esta categoria',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: categoryItems.length,
            itemBuilder: (context, itemIndex) {
              final item = categoryItems[itemIndex];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Icon(
                    Icons.shopping_bag,
                    color: Theme.of(context).primaryColor,
                    size: 24,
                  ),
                  title: Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${item.availableQuantity.toStringAsFixed(1)} disponível',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${item.availableQuantity.toStringAsFixed(0)} un',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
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
