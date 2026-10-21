import 'package:shopping_list/widgets/forms/create_item_form.dart';
import 'package:shopping_list/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/providers/categories_provider.dart';
import 'package:shopping_list/providers/layout_provider.dart';
import 'package:shopping_list/providers/voice_assistant_provider.dart';
import 'package:shopping_list/screens/home_page.dart';
import 'package:shopping_list/theme/app_theme.dart';
import 'package:shopping_list/utils/quantity.dart';
import 'package:shopping_list/widgets/quantity_input_field.dart';
import 'package:shopping_list/widgets/cards/item_card.dart';
import 'support/demo_data.dart';

Widget testApp(Widget child, {MemoryItems? items}) => ProviderScope(
  overrides: [
    itemProvider.overrideWith((ref) => items ?? MemoryItems()),
    categoryProvider.overrideWith((ref) => MemoryCategories()),
    layoutProvider.overrideWith((ref) => MemoryLayouts()),
    voiceAssistantProvider.overrideWith((ref) async => SilentVoice()),
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: child,
  ),
);

void main() {
  test(
    'decimal quantities accept both separators and reject invalid values',
    () {
      expect(parseQuantity('1,5'), 1.5);
      expect(parseQuantity(' 1.5 '), 1.5);
      for (final value in ['-1', 'NaN', 'Infinity', 'abc']) {
        expect(parseQuantity(value), isNull);
      }
    },
  );
  testWidgets('quantity controls preserve decimal comma', (tester) async {
    final controller = TextEditingController(text: '1,5');
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: QuantityInputField(
            controller: controller,
            label: 'Quantidade',
            hint: '',
            icon: Icons.inventory,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Aumentar'));
    expect(controller.text, '2,5');
    await tester.tap(find.byTooltip('Diminuir'));
    expect(controller.text, '1,5');
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
  for (final size in [
    const Size(320, 640),
    const Size(390, 844),
    const Size(1024, 768),
  ]) {
    testWidgets('shopping and navigation fit $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(testApp(const HomePageScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Maçãs'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final list = find.byType(ListView).first;
      expect(tester.getRect(list).bottom, lessThanOrEqualTo(size.height));
      await tester.drag(list, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(find.text('Espinafres'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Inventário').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '[');
      await tester.pumpAndSettle();
      expect(find.textContaining('Nenhum produto encontrado'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('failed purchase keeps quantity and allows retry', (
    tester,
  ) async {
    final items = MemoryItems()..failUpdates = true;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: ItemCard(
            item: demoItems.first,
            isInShoppingList: true,
            onInteraction: () {},
          ),
        ),
        items: items,
      ),
    );
    await tester.enterText(find.byType(TextField), '1,5');
    await tester.pump();
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();
    expect(find.text('1,5'), findsOneWidget);
    items.failUpdates = false;
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();
    expect(items.state.first.availableQuantity, 2.5);
  });
  testWidgets('product form saves decimal comma while keyboard is visible', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final items = MemoryItems();
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) =>
                    CreateItemScreen(category: Category.defaults[1]),
              ),
              child: const Text('Novo'),
            ),
          ),
        ),
        items: items,
      ),
    );
    await tester.tap(find.text('Novo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Pera');
    await tester.enterText(find.byType(TextField).at(1), '1,5');
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Guardar produto'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Guardar produto'));
    await tester.pumpAndSettle();
    expect(items.state.last.name, 'Pera');
    expect(items.state.last.availableQuantity, 1.5);
  });
}
