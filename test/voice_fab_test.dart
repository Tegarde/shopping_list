import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/providers/voice_assistant_provider.dart';
import 'package:shopping_list/widgets/voice_fab.dart';

void main() {
  testWidgets(
    'web disables voice without initializing voice or Groq providers',
    (tester) async {
      var voiceInitializations = 0;
      var groqInitializations = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            voiceAssistantProvider.overrideWith((ref) async {
              voiceInitializations++;
              throw StateError('Voice services must not initialize on web');
            }),
            groqServiceProvider.overrideWith((ref) {
              groqInitializations++;
              throw StateError('Groq must not initialize on web');
            }),
          ],
          child: const MaterialApp(
            home: Scaffold(floatingActionButton: VoiceFab(debugIsWeb: true)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(voiceInitializations, 0);
      expect(groqInitializations, 0);
      final fab = tester.widget<FloatingActionButton>(
        find.byType(FloatingActionButton),
      );
      expect(fab.onPressed, isNull);
      expect(fab.tooltip, 'Assistente de voz indisponível na versão web');
      expect(find.byIcon(Icons.mic_off), findsOneWidget);
      expect(find.byIcon(Icons.error), findsNothing);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(voiceInitializations, 0);
      expect(groqInitializations, 0);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'native keeps provider initialization and existing unavailable feedback',
    (tester) async {
      var voiceInitializations = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            voiceAssistantProvider.overrideWith((ref) async {
              voiceInitializations++;
              throw StateError('Voice unavailable in this test');
            }),
          ],
          child: const MaterialApp(
            home: Scaffold(floatingActionButton: VoiceFab()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(voiceInitializations, 1);
      expect(find.byIcon(Icons.error), findsOneWidget);
      final fab = tester.widget<FloatingActionButton>(
        find.byType(FloatingActionButton),
      );
      expect(fab.onPressed, isNotNull);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      expect(
        find.text('O assistente de voz está indisponível. Tenta novamente.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
    skip: kIsWeb,
  );
}
