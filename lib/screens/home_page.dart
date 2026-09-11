import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/screens/new_layout.dart';
import 'package:shopping_list/providers/categories_provider.dart';
import 'package:shopping_list/widgets/drawers/side_drawer.dart';
import 'package:shopping_list/widgets/lists/categories.dart';
import 'package:shopping_list/widgets/lists/layouts.dart';
import 'package:shopping_list/widgets/lists/shopping_list.dart';
import 'package:shopping_list/widgets/voice_fab.dart';
import 'package:shopping_list/widgets/forms/create_category_form.dart';

class HomePageScreen extends ConsumerStatefulWidget {
  const HomePageScreen({super.key});

  @override
  ConsumerState<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends ConsumerState<HomePageScreen> {
  int _selectedIndex = 0;

  final Map<String, Widget> _widgetOptions = {
    'Lista de Compras': ShoppingList(),
    'Inventário': CategoriesList(),
    'Hipermercados': LayoutsList(),
  };

  Future<void> _selectPage(int index) async {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 1) {
      await ref.read(categoryProvider.notifier).loadCategories();
    }
  }

  void _navigateToCreateCategory() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const CreateCategoryScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget activePage = _widgetOptions.values.elementAt(_selectedIndex);
    final title = _widgetOptions.keys.elementAt(_selectedIndex);

    // Icon map for each page
    final Map<int, IconData> pageIcons = {
      0: Icons.local_grocery_store,
      1: Icons.inventory_2_rounded,
      2: Icons.layers,
    };

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onTertiary,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 2,
        title: Row(
          children: [
            Icon(
              pageIcons[_selectedIndex],
              size: 28,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: _selectedIndex == 1
            ? [
                IconButton(
                  icon: const Icon(Icons.add),
                  color: Theme.of(context).colorScheme.onPrimary,
                  iconSize: 26,
                  onPressed: _navigateToCreateCategory,
                  tooltip: 'Adicionar categoria',
                ),
              ]
            : _selectedIndex == 2
            ? [
                IconButton(
                  icon: const Icon(Icons.add_home_outlined),
                  color: Theme.of(context).colorScheme.onPrimary,
                  iconSize: 24,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (ctx) => NewLayoutScreen()),
                    );
                  },
                  tooltip: 'Novo Hipermercado',
                ),
              ]
            : null,
      ),
      body: activePage,
      drawer: SideDrawer(),
      floatingActionButton: const VoiceFab(),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Theme.of(context).primaryColor,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        onTap: _selectPage,
        currentIndex: _selectedIndex,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.add_shopping_cart),
            label: 'Lista de Compras',
            activeIcon: const Icon(Icons.local_grocery_store),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.inventory_rounded),
            label: 'Inventário',
            activeIcon: const Icon(Icons.inventory_2_rounded),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.layers_outlined),
            label: 'Hipermercados',
            activeIcon: const Icon(Icons.layers),
          ),
        ],
      ),
    );
  }
}
