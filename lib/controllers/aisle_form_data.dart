import 'package:flutter/material.dart';
import 'package:shopping_list/models/layout.dart';

class AisleFormData {
  AisleFormData(int index) : name = 'Corredor ${index + 1}';

  final String name;
  final List<TextEditingController> categoryControllers = [TextEditingController()];

  void addCategory() {
    categoryControllers.add(TextEditingController());
  }

  void removeCategory(int index) {
    categoryControllers.removeAt(index);
  }

  Aisle toAisle() {
    return Aisle(
      name: name,
      categories: categoryControllers.map((c) => c.text).toList(),
    );
  }
}