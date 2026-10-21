import 'package:flutter/material.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/widgets/forms/product_form.dart';

class CreateItemScreen extends StatelessWidget {
  const CreateItemScreen({super.key, required this.category});
  final Category category;
  @override
  Widget build(BuildContext context) => ProductForm(category: category);
}
