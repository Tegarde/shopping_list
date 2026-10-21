import 'package:flutter/material.dart';
import 'package:shopping_list/models/mdi_icon_catalog.dart';

class Category {
  const Category({
    required this.name,
    required this.title,
    required this.icon,
    required this.iconName,
  });

  final String name;
  final String title;
  final IconData icon;
  final String iconName;

  static const defaults = [
    Category(
      name: 'vegetais',
      title: 'Vegetais',
      icon: Icons.grass,
      iconName: 'grass',
    ),
    Category(
      name: 'frutas',
      title: 'Frutas',
      icon: Icons.apple,
      iconName: 'apple',
    ),
    Category(
      name: 'laticinios',
      title: 'Laticinios',
      icon: Icons.local_shipping,
      iconName: 'local_shipping',
    ),
    Category(
      name: 'congelados',
      title: 'Congelados',
      icon: Icons.ac_unit,
      iconName: 'ac_unit',
    ),
    Category(name: 'doces', title: 'Doces', icon: Icons.cake, iconName: 'cake'),
    Category(
      name: 'salgados',
      title: 'Salgados',
      icon: Icons.restaurant,
      iconName: 'restaurant',
    ),
    Category(
      name: 'higiene',
      title: 'Higiene',
      icon: Icons.soap,
      iconName: 'soap',
    ),
    Category(
      name: 'limpeza',
      title: 'Limpeza',
      icon: Icons.cleaning_services,
      iconName: 'cleaning_services',
    ),
    Category(
      name: 'condimentos',
      title: 'Condimentos',
      icon: Icons.local_dining,
      iconName: 'local_dining',
    ),
    Category(
      name: 'outros',
      title: 'Outros',
      icon: Icons.category,
      iconName: 'category',
    ),
  ];

  factory Category.fromFirestore(String id, Map<String, dynamic> data) {
    final defaultCategory = defaults.where((category) => category.name == id);
    if (defaultCategory.isNotEmpty) {
      final category = defaultCategory.first;
      return Category(
        name: id,
        title: data['title']?.toString() ?? category.title,
        icon: category.icon,
        iconName: category.iconName,
      );
    }

    final storedIconName = data['icon_name'] ?? data['icon'];
    final iconName = storedIconName is String
        ? _normalizeIconName(storedIconName)
        : null;
    final storedCodePoint = data['icon_code_point'] ?? data['iconCodePoint'];
    final legacyCodePoint = storedCodePoint is num
        ? storedCodePoint.toInt()
        : int.tryParse(storedCodePoint?.toString() ?? '');
    return Category(
      name: id,
      title: data['title']?.toString() ?? id,
      iconName: iconName ?? iconNameForCodePoint(legacyCodePoint),
      icon: iconName == null && legacyCodePoint != null
          ? iconForCodePoint(legacyCodePoint)
          : iconForName(iconName ?? 'category'),
    );
  }

  factory Category.fromId(String id) {
    return defaults.firstWhere(
      (category) => category.name == id,
      orElse: () => Category(
        name: id,
        title: 'Categoria indisponível',
        icon: Icons.category,
        iconName: 'category',
      ),
    );
  }

  static const iconCatalog = <String, IconData>{
    'category': Icons.category,
    'grass': Icons.grass,
    'apple': Icons.apple,
    'local_shipping': Icons.local_shipping,
    'ac_unit': Icons.ac_unit,
    'cake': Icons.cake,
    'restaurant': Icons.restaurant,
    'soap': Icons.soap,
    'cleaning_services': Icons.cleaning_services,
    'local_dining': Icons.local_dining,
    'home': Icons.home,
    'pets': Icons.pets,
    'local_cafe': Icons.local_cafe,
    'fastfood': Icons.fastfood,
    'medical_services': Icons.medical_services,
    'sports_soccer': Icons.sports_soccer,
  };

  static IconData iconForName(String name) {
    final mdiIcon = name.startsWith('mdi-') ? MdiIconCatalog.find(name) : null;
    return mdiIcon?.icon ?? iconCatalog[name] ?? Icons.category;
  }

  static String _normalizeIconName(String name) {
    final normalizedName = name.startsWith('Icons.')
        ? name.substring('Icons.'.length)
        : name;
    if (normalizedName.startsWith('mdi-') &&
        MdiIconCatalog.find(normalizedName) != null) {
      return normalizedName;
    }
    return iconCatalog.containsKey(normalizedName)
        ? normalizedName
        : 'category';
  }

  static String iconNameForCodePoint(int? codePoint) {
    if (codePoint == null) return 'category';
    return iconCatalog.entries
        .firstWhere(
          (entry) => entry.value.codePoint == codePoint,
          orElse: () => const MapEntry('category', Icons.category),
        )
        .key;
  }

  static IconData iconForCodePoint(int codePoint) =>
      iconCatalog.values.firstWhere(
        (icon) => icon.codePoint == codePoint,
        orElse: () => Icons.category,
      );

  static String iconNameFor(IconData icon) => iconCatalog.entries
      .firstWhere(
        (entry) => entry.value.codePoint == icon.codePoint,
        orElse: () => const MapEntry('category', Icons.category),
      )
      .key;

  @override
  bool operator ==(Object other) => other is Category && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
