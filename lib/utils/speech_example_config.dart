import 'package:speech_to_text/speech_to_text.dart';

class SpeechExampleConfig {
  final SpeechListenOptions options;
  final String localeId;
  final bool logEvents;
  final bool debugLogging;
  final int pauseFor;
  final int listenFor;

  const SpeechExampleConfig({
    required this.options,
    required this.localeId,
    required this.logEvents,
    required this.pauseFor,
    required this.listenFor,
    required this.debugLogging,
  });

  SpeechExampleConfig copyWith({
    SpeechListenOptions? options,
    String? localeId,
    bool? logEvents,
    int? pauseFor,
    int? listenFor,
    bool? debugLogging,
  }) {
    return SpeechExampleConfig(
      options : options ?? this.options,
      localeId : localeId ?? this.localeId,
      pauseFor : pauseFor ?? this.pauseFor,
      listenFor : listenFor ?? this.listenFor,
      logEvents : logEvents ?? this.logEvents,
      debugLogging : debugLogging ?? this.debugLogging,
    );
  }
}
