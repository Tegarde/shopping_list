import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/widgets/cards/shopping_list_card.dart';
import 'package:shopping_list/widgets/cards/layout_card.dart';
import 'support/demo_data.dart';
import 'widget_test.dart' show testApp;

void main() {
  testWidgets(
    'shopping list animates both ways and preserves entered quantity',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        testApp(Scaffold(body: ShoppingListCard(lowStockItems: demoItems))),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '1,5');
      final reveal = find.byKey(const ValueKey('shopping-list-reveal'));
      final fullHeight = tester.getSize(reveal).height;
      final header = find.text('4 produtos para comprar');
      await tester.tap(header);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      expect(tester.getSize(reveal).height, greaterThan(0));
      expect(tester.getSize(reveal).height, lessThan(fullHeight));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.getSize(reveal).height, 0);
      await tester.tap(header);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      expect(tester.getSize(reveal).height, greaterThan(0));
      expect(tester.getSize(reveal).height, lessThan(fullHeight));
      await tester.pumpAndSettle();
      expect(tester.getSize(reveal).height, fullHeight);
      expect(find.text('1,5'), findsOneWidget);
      // Rapid reversal should finish expanded without overflow.
      await tester.tap(header);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(header);
      await tester.pumpAndSettle();
      expect(tester.getSize(reveal).height, fullHeight);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reduced motion closes and opens immediately', (tester) async {
    await tester.pumpWidget(
      testApp(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(body: ShoppingListCard(lowStockItems: demoItems)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final reveal = find.byKey(const ValueKey('shopping-list-reveal'));
    await tester.tap(find.text('4 produtos para comprar'));
    await tester.pump();
    expect(tester.getSize(reveal).height, 0);
    await tester.tap(find.text('4 produtos para comprar'));
    await tester.pump();
    expect(tester.getSize(reveal).height, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('store corridors animate within the scrollable store list', (
    tester,
  ) async {
    bool expanded = false;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ListView(
              children: [
                LayoutCard(
                  layout: demoLayouts.first,
                  activeLayout: expanded,
                  openLayout: (_) => setState(() => expanded = !expanded),
                  deleteLayout: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final initialHeight = tester.getSize(find.byType(LayoutCard)).height;
    await tester.tap(find.byTooltip('Ver corredores'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    final intermediateHeight = tester.getSize(find.byType(LayoutCard)).height;
    expect(intermediateHeight, greaterThan(initialHeight));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(LayoutCard)).height,
      greaterThan(intermediateHeight),
    );
    await tester.tap(find.byTooltip('Fechar corredores'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(LayoutCard)).height, initialHeight);
    expect(tester.takeException(), isNull);
  });
}
