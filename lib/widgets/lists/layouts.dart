import 'package:shopping_list/widgets/empty_message.dart';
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
  bool _failed = false;

  String activeLayout = '';

  void _loadLayouts() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await ref.read(layoutProvider.notifier).loadLayouts();
      _failed = false;
    } catch (_) {
      _failed = true;
    }
    if (!mounted) return;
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
      activeLayout = (activeLayout == layoutName) ? '' : layoutName;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_failed) {
      return Center(
        child: FilledButton.icon(
          onPressed: _loadLayouts,
          icon: const Icon(Icons.refresh),
          label: const Text('Tentar carregar os hipermercados novamente'),
        ),
      );
    }
    final layouts = ref.watch(layoutProvider);
    if (layouts.isEmpty) {
      return const EmptyMessage(
        message: 'Adiciona um hipermercado no botão +.',
        icon: Icons.storefront_outlined,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        ...layouts.map(
          (layout) => LayoutCard(
            layout: layout,
            openLayout: _toggleLayout,
            activeLayout: (activeLayout == layout.name),
            deleteLayout: (id) =>
                ref.read(layoutProvider.notifier).deleteLayout(id),
          ),
        ),
      ],
    );
  }
}
