import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/providers/layout_provider.dart';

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
          (layout) => ListTile(
            trailing: IconButton(
              onPressed: () {
                setState(() {
                  activeLayout = (activeLayout == layout.name)
                      ? ''
                      : layout.name;
                });
              },
              icon: Icon(
                (activeLayout == layout.name)
                    ? Icons.keyboard_arrow_left_outlined
                    : Icons.keyboard_arrow_down_outlined,
              ),
            ),
            title: Text(layout.name),
            subtitle: !(activeLayout == layout.name)
                ? null
                : Column(
                    children: [
                      ...layout.aisles.map(
                        (aisle) => SizedBox(
                          width: double.infinity,
                          child: Text(aisle.name),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
