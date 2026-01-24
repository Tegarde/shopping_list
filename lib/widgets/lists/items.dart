import 'package:flutter/material.dart';
import 'package:shopping_list/models/category.dart';

class ItemsList extends StatefulWidget {
  const ItemsList({super.key, required this.index});

  final int index;

  @override
  State<ItemsList> createState() => _ItemsListState();
}

class _ItemsListState extends State<ItemsList> {
  late PageController _controller;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.index;
    _controller = PageController(initialPage: 1000 + widget.index);
  }

  @override
  Widget build(BuildContext context) {
    final categoriesList = categories.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(categoriesList[_currentPage]['title']!),
        actions: [IconButton(icon: Icon(Icons.add), onPressed: () {})],
      ),
      body: PageView.builder(
        onPageChanged: (index) =>
            setState(() => _currentPage = index % categoriesList.length),
        controller: _controller,
        itemBuilder: (ctx, index) {
          final actualIndex = index % categoriesList.length;
          final category = categoriesList[actualIndex]['title'];
          return Center(child: Text(category!));
        },
      ),
    );
  }

  @override
  dispose() {
    _controller.dispose();
    super.dispose();
  }
}
