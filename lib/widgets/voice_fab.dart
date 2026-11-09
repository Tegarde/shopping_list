import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/providers/voice_assistant_provider.dart';
import 'package:shopping_list/services/voice_assistant_service.dart';

class VoiceFab extends StatefulWidget {
  const VoiceFab({super.key, this.debugIsWeb = false});

  /// Exercises web routing in VM widget tests; cannot enable voice on web.
  @visibleForTesting
  final bool debugIsWeb;

  @override
  State<VoiceFab> createState() => _VoiceFabState();
}

class _VoiceFabState extends State<VoiceFab>
    with SingleTickerProviderStateMixin {
  bool _isListening = false;
  bool _isProcessing = false;
  bool _isPlaying = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _startListeningAnimation() {
    _animationController.repeat(reverse: true);
  }

  void _stopListeningAnimation() {
    _animationController.stop();
    _animationController.reset();
  }

  Future<void> _handleVoiceInput(VoiceAssistantService voiceAssistant) async {
    try {
      setState(() {
        _isListening = true;
        _isProcessing = false;
        _isPlaying = false;
      });

      _startListeningAnimation();

      final transcribedText = await voiceAssistant.startListening();

      if (mounted) {
        await _stopListeningAndProcess(voiceAssistant, transcribedText);
      }
    } catch (e) {
      _stopListeningAnimation();
      setState(() {
        _isListening = false;
        _isProcessing = false;
        _isPlaying = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _stopListeningAndProcess(
    VoiceAssistantService voiceAssistant,
    String transcribedText,
  ) async {
    _stopListeningAnimation();

    if (transcribedText.isEmpty) {
      setState(() {
        _isListening = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi detetada voz. Tenta novamente.'),
          ),
        );
      }
      return;
    }

    setState(() {
      _isListening = false;
      _isProcessing = true;
    });

    try {
      // Process the voice input
      final response = await voiceAssistant.processVoiceInput(transcribedText);

      setState(() {
        _isProcessing = false;
        _isPlaying = true;
      });

      // Play the response
      await voiceAssistant.speakResponse(response);

      setState(() {
        _isPlaying = false;
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _isPlaying = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Processing error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep browser builds independent of voice services and private API keys.
    if (kIsWeb || widget.debugIsWeb) {
      return FloatingActionButton(
        onPressed: null,
        backgroundColor: Theme.of(context).disabledColor,
        tooltip: 'Assistente de voz indisponível na versão web',
        child: const Icon(Icons.mic_off),
      );
    }

    return Consumer(
      builder: (context, ref, child) {
        final voiceAssistantAsync = ref.watch(voiceAssistantProvider);

        return voiceAssistantAsync.when(
          data: (voiceAssistant) {
            return ScaleTransition(
              scale: Tween<double>(begin: 1.0, end: 1.1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Curves.easeInOut,
                ),
              ),
              child: FloatingActionButton(
                backgroundColor: _isListening
                    ? Colors.blue
                    : _isProcessing
                    ? Colors.orange
                    : _isPlaying
                    ? Colors.green
                    : Theme.of(context).colorScheme.primary,
                onPressed: _isListening || _isProcessing || _isPlaying
                    ? null
                    : () => _handleVoiceInput(voiceAssistant),
                tooltip: _isListening
                    ? 'A ouvir…'
                    : _isProcessing
                    ? 'A processar…'
                    : _isPlaying
                    ? 'A responder…'
                    : 'Assistente de voz',
                child: Icon(
                  _isListening
                      ? Icons.mic
                      : _isProcessing
                      ? Icons.hourglass_bottom
                      : _isPlaying
                      ? Icons.volume_up
                      : Icons.mic_none,
                  color: Colors.white,
                ),
              ),
            );
          },
          loading: () {
            return FloatingActionButton(
              onPressed: null,
              child: const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            );
          },
          error: (error, stackTrace) {
            return FloatingActionButton(
              backgroundColor: Colors.red,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'O assistente de voz está indisponível. Tenta novamente.',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              child: const Icon(Icons.error),
            );
          },
        );
      },
    );
  }
}
