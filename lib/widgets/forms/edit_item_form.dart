import 'package:flutter/material.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/widgets/forms/product_form.dart';

class EditItemScreen extends StatelessWidget {
  const EditItemScreen({super.key, required this.item});
  final Item item;
  @override
  Widget build(BuildContext context) =>
      ProductForm(category: item.category, item: item);
}
