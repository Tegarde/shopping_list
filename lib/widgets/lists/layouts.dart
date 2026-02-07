import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/providers/layout_provider.dart';
import 'package:shopping_list/widgets/cards/layout_card.dart';

class LayoutsList extends ConsumerStatefulWidget {
  const LayoutsList({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _LayoutsListState();
}

class _LayoutsListState extends ConsumerState<LayoutsList> {
  var _isLoading = false;

  String activeLayout = '';

  void _loadLayouts() async {
    setState(() {
      _isLoading = true;
    });
    await ref.read(layoutProvider.notifier).loadLayouts();
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadLayouts();
  }

  void _toggleLayout(String layoutName) {
    setState(() {
      activeLayout =
          (activeLayout == layoutName) ? '' : layoutName;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    final layouts = ref.watch(layoutProvider);
    if (layouts.isEmpty) {
      return Center(
        child: Text(
          'Sem layouts, começa a adicionar!',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        ...layouts.map(
          (layout) => LayoutCard(
            layout: layout,
            openLayout: _toggleLayout,
            activeLayout: (activeLayout == layout.name),
            deleteLayout: (name) => ref.read(layoutProvider.notifier).deleteLayout(name),
          ),
        ),
      ],
    );
  }
}
