import 'package:flutter/material.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';

class MdiIconEntry {
  const MdiIconEntry({
    required this.name,
    required this.icon,
    required this.tags,
  });

  final String name;
  final IconData icon;
  final List<String> tags;
}

class MdiIconCatalog {
  static List<MdiIconEntry>? _cachedIcons;

  static List<MdiIconEntry> get all => _cachedIcons ??= _build();

  static MdiIconEntry? find(String name) {
    final normalizedName = name.startsWith('mdi-') ? name : 'mdi-$name';
    for (final entry in all) {
      if (entry.name == normalizedName) return entry;
    }
    return null;
  }

  static List<MdiIconEntry> search(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return all;

    return all.where((entry) {
      return entry.name.toLowerCase().contains(normalizedQuery) ||
          entry.tags.any((tag) => tag.toLowerCase().contains(normalizedQuery));
    }).toList();
  }

  static List<MdiIconEntry> _build() {
    final icons = <MdiIconEntry>[];
    for (var codePoint = 983041; codePoint <= 990487; codePoint++) {
      final icon = IconData(
        codePoint,
        fontFamily: 'Material Design Icons',
        fontPackage: 'flutter_material_design_icons',
      );
      final metadata = MdiIcons.maybeMetadataOf(icon);
      if (metadata == null) continue;

      icons.add(
        MdiIconEntry(
          name: 'mdi-${metadata.name}',
          icon: icon,
          tags: metadata.tags ?? const [],
        ),
      );
    }
    return icons;
  }
}
