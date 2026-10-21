import 'package:flutter/material.dart';
import 'package:shopping_list/models/layout.dart';

class AisleCard extends StatelessWidget {
  const AisleCard({super.key, required this.aisle});
  final Aisle aisle;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.view_week_outlined,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  aisle.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: aisle.categories
                .map(
                  (category) =>
                      Text('• $category', style: theme.textTheme.bodyMedium),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
