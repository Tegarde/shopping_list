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
        title: Text(categoriesList[_currentPage].value['title']!),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToCreateItem(
              categoriesList[_currentPage].key,
            ),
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
              child: Text(
                'Nenhum item para esta categoria',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          }

          return ListView.builder(
            itemCount: categoryItems.length,
            itemBuilder: (context, itemIndex) {
              final item = categoryItems[itemIndex];
              return ListTile(
                title: Text(item.name),
                subtitle: Text('${item.availableQuantity} disponível'),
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
