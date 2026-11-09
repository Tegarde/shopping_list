import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/theme/app_theme.dart';

void main() {
  testWidgets('elevated buttons remain flat and stable when hovered', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () {},
              child: const Text('Testar'),
            ),
          ),
        ),
      ),
    );
    final button = find.byType(ElevatedButton);
    final material = find.descendant(
      of: button,
      matching: find.byType(Material),
    );
    final originalRect = tester.getRect(button);
    expect(tester.widget<Material>(material).elevation, 0);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 1));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(button));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Material>(material).elevation,
      0,
      reason: 'Hover must use an overlay, not introduce a drop shadow.',
    );
    expect(tester.getRect(button), originalRect);
    await mouse.moveTo(const Offset(1, 1));
    await tester.pumpAndSettle();
    expect(tester.widget<Material>(material).elevation, 0);
  });

  testWidgets('floating action buttons remain flat when hovered', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () {},
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
    final button = find.byType(FloatingActionButton);
    final material = find.descendant(
      of: button,
      matching: find.byType(Material),
    );
    final originalRect = tester.getRect(button);
    expect(tester.widget<Material>(material).elevation, 0);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 1));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(button));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Material>(material).elevation,
      0,
      reason: 'The floating button must not grow a shadow under the pointer.',
    );
    expect(tester.getRect(button), originalRect);
  });
}
