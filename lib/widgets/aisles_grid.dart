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
        final width = constraints.maxWidth;
        final crossAxisCount =
            (width > 900) ? 4 : (width > 600) ? 3 : 2;

        return GridView.builder(
          padding: const EdgeInsets.only(top: 4),
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 140 / 110,
          ),
          itemCount: aisles.length,
          itemBuilder: (context, index) {
            return AisleCard(aisle: aisles[index]);
          },
        );
      },
    );
  }
}
