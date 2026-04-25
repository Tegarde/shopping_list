import 'package:flutter_riverpod/legacy.dart';
import 'package:shopping_list/models/layout.dart';

class SelectedLayoutNotifier extends StateNotifier<Layout?> {
  SelectedLayoutNotifier() : super(null);

  void select(Layout? layout) => state = layout;
}

final selectedLayoutProvider = StateNotifierProvider<SelectedLayoutNotifier, Layout?>(
  (ref) => SelectedLayoutNotifier(),
);