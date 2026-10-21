import 'package:flutter/material.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/widgets/cards/aisle_card.dart';

class AislesGrid extends StatelessWidget {
  const AislesGrid({super.key, required this.aisles});
  final List<Aisle> aisles;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720 ? 2 : 1;
        final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: aisles
              .map(
                (aisle) => SizedBox(
                  width: width,
                  child: AisleCard(aisle: aisle),
                ),
              )
              .toList(),
        );
      },
    );
  }
}
