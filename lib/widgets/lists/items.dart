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

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.index);
  }

  @override
  Widget build(BuildContext context) {
    print(widget.index);
    return Scaffold(
      appBar: AppBar(
        title: Text(categories.values.toList()[widget.index]['title']!),
      ),
      body: PageView.builder(
        itemCount: categories.values.toList().length,
        itemBuilder: (ctx, index) {
          final category = categories.values.toList()[index]['title'];
          return Center(child: Text(category!));
        },
      ),
    );
  }
}
