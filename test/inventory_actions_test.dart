import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/screens/home_page.dart';
import 'package:shopping_list/widgets/lists/items.dart';
import 'support/demo_data.dart';
import 'widget_test.dart' show testApp;

Item product({
  double stock = 2,
  double target = 6,
  double minimum = 2,
  String name = 'Maçãs',
}) => Item(
  id: 'test-item',
  name: name,
  category: Category.defaults[1],
  availableQuantity: stock,
  neededQuantity: target,
  thresholdQuantity: minimum,
);

class SingleProductItems extends MemoryItems {
  SingleProductItems(Item item) {
    state = [item];
  }
  String session = 'test-user';
  @override
  Object? get mutationScope => session;
}

void main() {
  test('suggestion is target minus stock and respects the restock minimum', () {
    expect(product().quantityToBuy, 4);
    expect(product().needsRestock, isTrue);
    expect(product(stock: 3).needsRestock, isFalse);
    expect(product(stock: 8).quantityToBuy, 0);
    expect(product(stock: 0, target: 0, minimum: 0).needsRestock, isFalse);
    expect(product(stock: 1.5, target: 2).quantityToBuy, .5);
  });
  test(
    'purchase and consume can be undone once without losing later movements',
    () async {
      final items = SingleProductItems(product());
      final purchase = await items.purchaseItem('test-item', 4);
      expect(items.state.single.availableQuantity, 6);
      await items.consumeItem('test-item');
      await purchase.undo();
      expect(items.state.single.availableQuantity, 1);
      await purchase.undo();
      expect(items.state.single.availableQuantity, 1);
      final consume = await items.consumeItem('test-item');
      expect(items.state.single.availableQuantity, 0);
      await consume.undo();
      expect(items.state.single.availableQuantity, 1);
    },
  );
  test(
    'fractional consumption stops at zero and empty stock cannot be consumed',
    () async {
      final items = SingleProductItems(product(stock: .5));
      final consume = await items.consumeItem('test-item');
      expect(items.state.single.availableQuantity, 0);
      await expectLater(items.consumeItem('test-item'), throwsStateError);
      await consume.undo();
      expect(items.state.single.availableQuantity, .5);
    },
  );
  test(
    'undoing a purchase cannot make stock negative and a failed undo can be retried',
    () async {
      final items = SingleProductItems(product(stock: 0));
      final purchase = await items.purchaseItem('test-item', 1);
      final consume = await items.consumeItem('test-item');
      await expectLater(purchase.undo(), throwsStateError);
      expect(items.state.single.availableQuantity, 0);
      await consume.undo();
      await purchase.undo();
      expect(items.state.single.availableQuantity, 0);
    },
  );
  test(
    'delete undo restores the same id and fields but never replaces a recreated item',
    () async {
      final original = product();
      final items = SingleProductItems(original);
      final removal = await items.deleteItemWithUndo('test-item');
      expect(items.state, isEmpty);
      await removal.undo();
      expect(items.state.single.id, original.id);
      expect(items.state.single.category.name, original.category.name);
      expect(items.state.single.availableQuantity, 2);
      final secondRemoval = await items.deleteItemWithUndo('test-item');
      await items.addItem(product(name: 'Outra maçã'));
      await expectLater(secondRemoval.undo(), throwsStateError);
      expect(items.state.single.name, 'Outra maçã');
    },
  );
  test(
    'edit undo restores metadata and stock but rejects later changes',
    () async {
      final items = SingleProductItems(product());
      final edit = await items.updateItemWithUndo(
        product(name: 'Maçãs verdes', stock: 3),
      );
      await edit.undo();
      expect(items.state.single.name, 'Maçãs');
      expect(items.state.single.availableQuantity, 2);
      final nextEdit = await items.updateItemWithUndo(
        product(name: 'Maçãs verdes'),
      );
      await items.consumeItem('test-item');
      await expectLater(nextEdit.undo(), throwsStateError);
      expect(items.state.single.availableQuantity, 1);
      expect(items.state.single.name, 'Maçãs verdes');
    },
  );
  test(
    'failed writes do not change stock, and undo is scoped to the original session',
    () async {
      final items = SingleProductItems(product())..failUpdates = true;
      await expectLater(items.consumeItem('test-item'), throwsException);
      expect(items.state.single.availableQuantity, 2);
      items.failUpdates = false;
      final purchase = await items.purchaseItem('test-item', 1);
      items.failUpdates = true;
      await expectLater(purchase.undo(), throwsException);
      expect(items.state.single.availableQuantity, 3);
      items.failUpdates = false;
      items.session = 'another-user';
      await expectLater(purchase.undo(), throwsStateError);
      expect(items.state.single.availableQuantity, 3);
      items.session = 'test-user';
      await purchase.undo();
      expect(items.state.single.availableQuantity, 2);
    },
  );
  testWidgets(
    'buying suggested amount removes the card and undo brings it back',
    (tester) async {
      final items = SingleProductItems(product());
      await tester.pumpWidget(testApp(const HomePageScreen(), items: items));
      await tester.pumpAndSettle();
      expect(find.text('Comprar: 4'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '4',
      );
      await tester.tap(find.text('Adicionar'));
      await tester.pumpAndSettle();
      expect(items.state.single.availableQuantity, 6);
      expect(find.textContaining('Nenhum produto precisa'), findsOneWidget);
      expect(find.text('Desfazer'), findsOneWidget);
      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();
      expect(items.state.single.availableQuantity, 2);
      expect(find.text('Maçãs'), findsOneWidget);
      expect(find.text('Comprar: 4'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'consume and delete are separate inventory actions and both support undo',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final items = SingleProductItems(product(stock: 1));
      await tester.pumpWidget(testApp(const ItemsList(index: 1), items: items));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Consumir 1'));
      await tester.pumpAndSettle();
      expect(items.state.single.availableQuantity, 0);
      expect(items.state.single.id, 'test-item');
      expect(
        tester
            .widget<OutlinedButton>(
              find
                  .byWidgetPredicate((widget) => widget is OutlinedButton)
                  .first,
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();
      expect(items.state.single.availableQuantity, 1);
      await tester.tap(find.byTooltip('Mais opções para Maçãs'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apagar produto'));
      await tester.pumpAndSettle();
      expect(items.state, isEmpty);
      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();
      expect(items.state.single.id, 'test-item');
      expect(find.text('Maçãs'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('editing stock and name can be undone after the editor closes', (
    tester,
  ) async {
    final items = SingleProductItems(product());
    await tester.pumpWidget(testApp(const ItemsList(index: 1), items: items));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maçãs'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Maçãs verdes');
    await tester.enterText(find.byType(TextField).at(1), '1,5');
    await tester.ensureVisible(find.text('Guardar produto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar produto'));
    await tester.pumpAndSettle();
    expect(items.state.single.name, 'Maçãs verdes');
    expect(items.state.single.availableQuantity, 1.5);
    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(items.state.single.name, 'Maçãs');
    expect(items.state.single.availableQuantity, 2);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'undo failure keeps a retry action without losing the committed purchase',
    (tester) async {
      final items = SingleProductItems(product());
      await tester.pumpWidget(testApp(const HomePageScreen(), items: items));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adicionar'));
      await tester.pumpAndSettle();
      items.failUpdates = true;
      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();
      expect(items.state.single.availableQuantity, 6);
      expect(find.text('Tentar novamente'), findsOneWidget);
      items.failUpdates = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(items.state.single.availableQuantity, 2);
      expect(find.text('Maçãs'), findsOneWidget);
    },
  );
}
