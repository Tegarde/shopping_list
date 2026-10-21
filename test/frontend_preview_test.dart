import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/widgets/forms/create_category_form.dart';
import 'package:shopping_list/widgets/forms/edit_item_form.dart';
import 'package:shopping_list/widgets/forms/edit_layout_form.dart';
import 'support/demo_data.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/screens/home_page.dart';
import 'package:shopping_list/screens/first.dart';
import 'package:shopping_list/screens/auth.dart';
import 'package:shopping_list/screens/new_layout.dart';
import 'package:shopping_list/widgets/forms/create_item_form.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/widgets/empty_message.dart';
import 'widget_test.dart' show testApp;

void main() {
  final output = Platform.environment['UI_SCREENSHOT_DIR'];
  testWidgets('capture frontend areas with sample data', (tester) async {
    final fonts = Platform.environment['UI_FONT_DIR']!;
    final loader = FontLoader('Roboto')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File('$fonts/roboto-regular.ttf').readAsBytesSync(),
          ),
        ),
      );
    await loader.load();
    final fallback = FontLoader('Ahem')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File('$fonts/roboto-regular.ttf').readAsBytesSync(),
          ),
        ),
      );
    await fallback.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File('$fonts/materialicons-regular.otf').readAsBytesSync(),
          ),
        ),
      );
    await icons.load();
    final mdiPath = Platform.environment['UI_MDI_FONT'];
    if (mdiPath != null) {
      final mdi =
          FontLoader(
            'packages/flutter_material_design_icons/Material Design Icons',
          )..addFont(
            Future.value(ByteData.sublistView(File(mdiPath).readAsBytesSync())),
          );
      await mdi.load();
    }
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final boundaryKey = GlobalKey();
    Future<void> open(Widget widget, {MemoryItems? items}) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: testApp(widget, items: items),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> capture(String name) async {
      expect(tester.takeException(), isNull, reason: name);
      final boundary =
          boundaryKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory(output!).create(recursive: true);
        await File(
          '$output/$name.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    await open(const FirstScreen());
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/logo-nobg.png'),
        tester.element(find.byType(FirstScreen)),
      );
    });
    await tester.pumpAndSettle();
    await capture('01-boas-vindas');
    await open(const AuthScreen(isLogin: true));
    await capture('02-entrar');
    await open(const AuthScreen(isLogin: false));
    await capture('03-criar-conta');
    await open(const HomePageScreen());
    await capture('04-compras');
    await tester.tap(find.text('Inventário').last);
    await tester.pumpAndSettle();
    await capture('05-inventario');
    await tester.tap(find.text('Frutas'));
    await tester.pumpAndSettle();
    await capture('06-produtos');
    await open(const HomePageScreen());
    await tester.tap(find.text('Hipermercados').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continente'));
    await tester.pumpAndSettle();
    await capture('07-hipermercados');
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await capture('08-filtros');
    await open(CreateItemScreen(category: Category.defaults[1]));
    await capture('09-produto');
    await open(const NewLayoutScreen());
    await capture('10-novo-hipermercado');
    await open(
      const Scaffold(
        body: EmptyMessage(
          message: 'Nenhum produto precisa de reposição.',
          icon: Icons.check_circle_outline,
        ),
      ),
    );
    await capture('11-lista-vazia');
    tester.view.physicalSize = const Size(1280, 900);
    await open(const HomePageScreen());
    await capture('12-compras-desktop');
    tester.view.physicalSize = const Size(390, 844);
    await open(const Scaffold(body: CreateCategoryScreen()));
    await capture('13-nova-categoria');
    await open(EditItemScreen(item: demoItems.first));
    await capture('14-editar-produto');
    await open(EditLayoutScreen(layout: demoLayouts.first));
    await capture('15-editar-hipermercado');
    await open(const HomePageScreen(), items: LongShoppingItems());
    await capture('16-lista-longa-inicio');
    await tester.scrollUntilVisible(
      find.text('Detergente da roupa'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Detergente da roupa'), findsOneWidget);
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      greaterThan(0),
    );
    await capture('17-lista-longa-fim');
    await open(const HomePageScreen(), items: LongShoppingItems());
    await capture('animation-lista-00');
    await tester.tap(find.text('12 produtos para comprar'));
    await tester.pump();
    for (var frame = 1; frame <= 7; frame++) {
      await tester.pump(const Duration(milliseconds: 40));
      await capture('animation-lista-${frame.toString().padLeft(2, '0')}');
    }
    await tester.tap(find.text('12 produtos para comprar'));
    await tester.pump();
    for (var frame = 8; frame <= 14; frame++) {
      await tester.pump(const Duration(milliseconds: 40));
      await capture('animation-lista-${frame.toString().padLeft(2, '0')}');
    }
  }, skip: output == null);
}

class LongShoppingItems extends MemoryItems {
  LongShoppingItems() {
    const names = [
      'Maçãs',
      'Bananas',
      'Espinafres',
      'Cenouras',
      'Leite meio-gordo',
      'Iogurte natural',
      'Arroz',
      'Massa',
      'Azeite',
      'Ovos',
      'Papel higiénico',
      'Detergente da roupa',
    ];
    state = [
      for (var i = 0; i < names.length; i++)
        Item(
          id: 'long-$i',
          name: names[i],
          category: Category.fromId(
            i == 11
                ? 'limpeza'
                : i == 10
                ? 'higiene'
                : i < 2
                ? 'frutas'
                : i < 4
                ? 'vegetais'
                : i < 6
                ? 'laticinios'
                : 'outros',
          ),
          availableQuantity: 0,
          neededQuantity: i < 2 ? 6 : 2,
          thresholdQuantity: 1,
        ),
    ];
  }
}
