import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shopping_list/models/category.dart';

class Item {
  final String? id;
  final String name;
  final Category category;
  final double availableQuantity;
  final double neededQuantity;
  final double thresholdQuantity;

  /// neededQuantity is the desired stock at home, kept for storage compatibility.
  double get quantityToBuy =>
      (neededQuantity - availableQuantity).clamp(0.0, double.infinity);
  bool get needsRestock =>
      availableQuantity <= thresholdQuantity && quantityToBuy > 0;

  Item copyWith({double? availableQuantity}) => Item(
    id: id,
    name: name,
    category: category,
    availableQuantity: availableQuantity ?? this.availableQuantity,
    neededQuantity: neededQuantity,
    thresholdQuantity: thresholdQuantity,
  );

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'name_lower': name.toLowerCase(),
    'category': category.name,
    'availableQuantity': availableQuantity,
    'neededQuantity': neededQuantity,
    'thresholdQuantity': thresholdQuantity,
  };

  Item({
    this.id,
    required this.name,
    required this.category,
    required this.availableQuantity,
    required this.neededQuantity,
    required this.thresholdQuantity,
  });

  factory Item.fromFirestore(
    DocumentSnapshot doc, {
    Map<String, Category> categories = const {},
  }) => Item.fromMap(
    doc.id,
    doc.data() as Map<String, dynamic>,
    categories: categories,
  );

  factory Item.fromMap(
    String id,
    Map<String, dynamic> data, {
    Map<String, Category> categories = const {},
  }) {
    final categoryString = data['category'] as String;
    final category =
        categories[categoryString] ?? Category.fromId(categoryString);

    return Item(
      id: id,
      name: data['name'] as String,
      availableQuantity: (data['availableQuantity'] as num).toDouble(),
      category: category,
      neededQuantity: (data['neededQuantity'] as num).toDouble(),
      thresholdQuantity: (data['thresholdQuantity'] as num).toDouble(),
    );
  }
}
