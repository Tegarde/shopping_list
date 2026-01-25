import 'package:flutter/material.dart';
import 'package:shopping_list/screens/new_layout.dart';
import 'package:shopping_list/widgets/drawers/side_drawer.dart';
import 'package:shopping_list/widgets/lists/categories.dart';
import 'package:shopping_list/widgets/lists/layouts.dart';
import 'package:shopping_list/widgets/lists/shopping_list.dart';

class HomePageScreen extends StatefulWidget {
  const HomePageScreen({super.key});

  @override
  State<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends State<HomePageScreen> {
  int _selectedIndex = 0;

  final Map<String, Widget> _widgetOptions = {
    'Lista de Compras': ShoppingList(),
    'Inventário': CategoriesList(),
    'Hipermercados': LayoutsList(),
  };

  void _selectPage(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget activePage = _widgetOptions.values.elementAt(_selectedIndex);
    final title = _widgetOptions.keys.elementAt(_selectedIndex);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onTertiary,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.outlineVariant,
        title: Text(title),
        actions: _selectedIndex == 2
            ? [
                IconButton(
                  icon: Icon(Icons.add_home_outlined),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (ctx) => NewLayoutScreen()),
                    );
                  },
                ),
              ]
            : null,
      ),
      body: activePage,
      drawer: SideDrawer(),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Theme.of(context).colorScheme.outlineVariant,
        onTap: _selectPage,
        currentIndex: _selectedIndex,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.add_shopping_cart),
            label: 'Lista de Compras',
            activeIcon: Icon(Icons.local_grocery_store),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_rounded),
            label: 'Inventário',
            activeIcon: Icon(Icons.inventory_2_rounded),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.layers_outlined),
            label: 'Hipermercados',
            activeIcon: Icon(Icons.layers),
          ),
        ],
      ),
    );
  }
}
