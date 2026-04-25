import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shopping_list/models/layout.dart';

class LayoutProvider extends StateNotifier<List<Layout>> {
  LayoutProvider() : super([]) {
    // Load layouts as soon as the provider is created so the drawer can show them
    loadLayouts().catchError((_) {});
  }

  Future<void> addLayout(Layout layout) async {
    await FirebaseFirestore.instance.collection('layouts').add({
      'name': layout.name,
      'name_lower': layout.name.toLowerCase(),
      'aisles': [
        ...layout.aisles.map((aisle) {
          return {'name': aisle.name, 'categories': aisle.categories};
        }),
      ],
    });
    await loadLayouts();
  }

  Future<void> loadLayouts() async {
    final layouts = await FirebaseFirestore.instance
        .collection('layouts')
        .orderBy('name_lower', descending: false)
        .get();

    if (layouts.docs.isEmpty) {
      state = [];
      return;
    }
    state = layouts.docs.map((doc) {
      final data = doc.data();
      return Layout(
        id: doc.id,
        name: data['name'] as String,
        aisles: (data['aisles'] as List).map((aisle) {
          return Aisle(
            name: aisle['name'] as String,
            categories: (aisle['categories'] as List)
                .map((cat) => cat as String)
                .toList(),
          );
        }).toList(),
      );
    }).toList();
  }

  Future<void> updateLayout(Layout layout) async {
    if (layout.id == null) return;
    
    await FirebaseFirestore.instance
        .collection('layouts')
        .doc(layout.id)
        .update({
          'name': layout.name,
          'name_lower': layout.name.toLowerCase(),
          'aisles': [
            ...layout.aisles.map((aisle) {
              return {'name': aisle.name, 'categories': aisle.categories};
            }),
          ],
        });
    await loadLayouts();
  }

  Future<void> deleteLayout(String layoutId) async {
    await FirebaseFirestore.instance
        .collection('layouts')
        .doc(layoutId)
        .delete();
    await loadLayouts();
  }
}
final layoutProvider = StateNotifierProvider<LayoutProvider, List<Layout>>(
  (ref) => LayoutProvider(),
);
