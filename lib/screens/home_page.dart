import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/providers/categories_provider.dart';
import 'package:shopping_list/screens/new_layout.dart';
import 'package:shopping_list/widgets/drawers/side_drawer.dart';
import 'package:shopping_list/widgets/forms/create_category_form.dart';
import 'package:shopping_list/widgets/lists/categories.dart';
import 'package:shopping_list/widgets/lists/layouts.dart';
import 'package:shopping_list/widgets/lists/shopping_list.dart';
import 'package:shopping_list/widgets/voice_fab.dart';

class HomePageScreen extends ConsumerStatefulWidget {
  const HomePageScreen({super.key});
  @override
  ConsumerState<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends ConsumerState<HomePageScreen> {
  int _selectedIndex = 0;
  static const _titles = ['Lista de compras', 'Inventário', 'Hipermercados'];

  void _selectPage(int index) {
    setState(() => _selectedIndex = index);
    if (index == 1) {
      ref.read(categoryProvider.notifier).loadCategories().catchError((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Não foi possível atualizar as categorias. Tenta novamente.',
              ),
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final pages = [
      const ShoppingList(),
      const CategoriesList(),
      const LayoutsList(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (_selectedIndex == 1)
            IconButton(
              tooltip: 'Adicionar categoria',
              icon: const Icon(Icons.add),
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => const CreateCategoryScreen(),
              ),
            ),
          if (_selectedIndex == 2)
            IconButton(
              tooltip: 'Novo hipermercado',
              icon: const Icon(Icons.add_business_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NewLayoutScreen()),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const SideDrawer(),
      body: SafeArea(
        top: false,
        child: Row(
          children: [
            if (wide)
              NavigationRail(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _selectPage,
                labelType: NavigationRailLabelType.all,
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.shopping_basket_outlined),
                    selectedIcon: Icon(Icons.shopping_basket),
                    label: Text('Compras'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.inventory_2_outlined),
                    selectedIcon: Icon(Icons.inventory_2),
                    label: Text('Inventário'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.storefront_outlined),
                    selectedIcon: Icon(Icons.storefront),
                    label: Text('Hipermercados'),
                  ),
                ],
              ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: KeyedSubtree(
                      key: ValueKey(_selectedIndex),
                      child: pages[_selectedIndex],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: const VoiceFab(),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectPage,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.shopping_basket_outlined),
                  selectedIcon: Icon(Icons.shopping_basket),
                  label: 'Compras',
                ),
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2),
                  label: 'Inventário',
                ),
                NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront),
                  label: 'Hipermercados',
                ),
              ],
            ),
    );
  }
}
