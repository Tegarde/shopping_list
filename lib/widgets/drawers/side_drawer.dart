import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/widgets/layout_dropdown.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/providers/selected_layout_provider.dart';
import 'package:shopping_list/providers/search_provider.dart';

class SideDrawer extends ConsumerStatefulWidget {
  const SideDrawer({super.key});

  @override
  ConsumerState<SideDrawer> createState() => _SideDrawerState();
}

class _SideDrawerState extends ConsumerState<SideDrawer> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider);

    if (_searchController.text != searchQuery) {
      _searchController.value = _searchController.value.copyWith(
        text: searchQuery,
        selection: TextSelection.collapsed(offset: searchQuery.length),
      );
    }

    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.primary,
      child: Column(
        children: [
          DrawerHeader(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.secondary,
                  Theme.of(
                    context,
                  ).colorScheme.onSecondaryFixedVariant.withOpacity(0.8),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.filter_alt,
                  size: 48,
                  color: Theme.of(context).colorScheme.secondaryFixed,
                ),
                const SizedBox(width: 18),
                Text(
                  'Filtros',
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: Theme.of(context).colorScheme.secondaryFixed,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => ref.read(searchQueryProvider.notifier).setQuery(value),
              decoration: InputDecoration(
                filled: true,
                fillColor: Theme.of(context).colorScheme.onPrimary.withOpacity(0.08),
                hintText: 'Pesquisar itens',
                prefixIcon: Icon(Icons.search, color: Theme.of(context).colorScheme.onPrimary),
                suffixIcon: IconButton(
                  icon: Icon(Icons.clear, color: Theme.of(context).colorScheme.onPrimary),
                  onPressed: () => ref.read(searchQueryProvider.notifier).setQuery(''),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Divider(
              color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.4),
              thickness: 1,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Align(
              alignment: Alignment.center,
              child: Text(
                'Seleciona um hipermercado',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.secondaryFixed,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: LayoutDropdown(onLayoutSelected: (layout) {
              ref.read(selectedLayoutProvider.notifier).select(layout);
            }),
          ),
          Spacer(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                iconSize: 30,
                foregroundColor: Theme.of(context).colorScheme.secondaryFixed,
              ),
              onPressed: () {
                FirebaseAuth.instance.signOut();
              },
              label: Text('Logout', style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.secondaryFixed,
                fontWeight: FontWeight.bold
              ),),
              icon: Icon(Icons.logout),
            ),
          ),
        ],
      ),
    );
  }
}
