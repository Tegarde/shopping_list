import 'package:flutter/material.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/widgets/forms/store_form.dart';

class EditLayoutScreen extends StatelessWidget {
  const EditLayoutScreen({super.key, required this.layout});
  final Layout layout;
  @override
  Widget build(BuildContext context) => StoreForm(layout: layout);
}
