import 'package:flutter/material.dart';

class EmptyMessage extends StatelessWidget {
  const EmptyMessage({super.key, required this.message, required this.icon});
  final String message;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(child: SingleChildScrollView(padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        CircleAvatar(radius: 42, backgroundColor: colors.primaryContainer,
          child: Icon(icon, size: 40, color: colors.primary)),
        const SizedBox(height: 24),
        Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: colors.onSurfaceVariant)),
      ])));
  }
}
