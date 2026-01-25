import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shopping_list/models/category.dart';

class Item {
  
  final String? id;
  final String name;
  final Category category;
  final double availableQuantity;
  final double neededQuantity;
  final double thresholdQuantity;

  Item({
    this.id,
    required this.name,
    required this.category,
    required this.availableQuantity,
    required this.neededQuantity,
    required this.thresholdQuantity,
  });

  factory Item.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final categoryString = data['category'] as String;
    final category = Category.values.firstWhere(
      (cat) => cat.name == categoryString,
      orElse: () => Category.outros,
    );

    return Item(
      id: doc.id,
      name: data['name'] as String,
      availableQuantity: (data['availableQuantity'] as num).toDouble(),
      category: category,
      neededQuantity: (data['neededQuantity'] as num).toDouble(),
      thresholdQuantity: (data['thresholdQuantity'] as num).toDouble(),
    );
  }
}