import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/providers/voice_assistant_provider.dart';
import 'package:shopping_list/services/voice_assistant_service.dart';

class VoiceFab extends StatefulWidget {
  const VoiceFab({super.key});

  @override
  State<VoiceFab> createState() => _VoiceFabState();
}

class _VoiceFabState extends State<VoiceFab> with SingleTickerProviderStateMixin {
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

      String? transcribedText;
      bool manuallyStopped = false;

      // Start listening with callback for final result
      await voiceAssistant.startListening((result) {
        if (!manuallyStopped) {
          transcribedText = result;
          // Stop listening when we get a final result
          if (mounted) {
            _stopListeningAndProcess(voiceAssistant, result);
          }
        }
      });

      // Also allow manual stop after maximum time (30 seconds) or user interaction
      await Future.delayed(const Duration(seconds: 30));
      if (_isListening && mounted && !manuallyStopped) {
        final finalText = await voiceAssistant.stopListening();
        if (finalText.isNotEmpty) {
          transcribedText = finalText;
        }
        _stopListeningAndProcess(voiceAssistant, transcribedText ?? '');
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
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _stopListeningManually(VoiceAssistantService voiceAssistant) async {
    if (!_isListening) return;

    final finalText = await voiceAssistant.stopListening();
    _stopListeningAndProcess(voiceAssistant, finalText);
  }

  Future<void> _stopListeningAndProcess(VoiceAssistantService voiceAssistant, String transcribedText) async {
    _stopListeningAnimation();

    if (transcribedText.isEmpty) {
      setState(() {
        _isListening = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No speech detected')),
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
    return Consumer(
      builder: (context, ref, child) {
        final voiceAssistantAsync = ref.watch(voiceAssistantProvider);

        return voiceAssistantAsync.when(
          data: (voiceAssistant) {
            return ScaleTransition(
              scale: Tween<double>(begin: 1.0, end: 1.1).animate(
                CurvedAnimation(
                    parent: _animationController, curve: Curves.easeInOut),
              ),
              child: GestureDetector(
                onLongPress: _isListening
                    ? () => _stopListeningManually(voiceAssistant)
                    : null,
                child: FloatingActionButton(
                  backgroundColor: _isListening
                      ? Colors.blue
                      : _isProcessing
                          ? Colors.orange
                          : _isPlaying
                              ? Colors.green
                              : Theme.of(context).primaryColor,
                  onPressed: _isListening || _isProcessing || _isPlaying
                      ? null
                      : () => _handleVoiceInput(voiceAssistant),
                  tooltip: _isListening
                      ? 'Long press to stop listening'
                      : _isProcessing
                          ? 'Processing...'
                          : _isPlaying
                              ? 'Playing response...'
                              : 'Voice Assistant (hold to speak)',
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
                    content: Text('Error: $error'),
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
