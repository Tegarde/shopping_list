import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/services/groq_service.dart';
import 'package:shopping_list/services/voice_assistant_service.dart';

final groqServiceProvider = Provider((ref) {
  return GroqService();
});

final voiceAssistantProvider = FutureProvider((ref) async {
  final groqService = ref.watch(groqServiceProvider);
  final itemProviderNotifier = ref.watch(itemProvider.notifier);

  final voiceAssistant = VoiceAssistantService(
    groqService: groqService,
    itemProvider: itemProviderNotifier,
  );

  await voiceAssistant.initialize();
  return voiceAssistant;
});
