import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/widgets/layout_dropdown.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/providers/selected_layout_provider.dart';

class SideDrawer extends ConsumerWidget {
  const SideDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          LayoutDropdown(onLayoutSelected: (layout) {
            ref.read(selectedLayoutProvider.notifier).select(layout);
          }),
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
