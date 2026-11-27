import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';

class AzkarSpeechService {
  AzkarSpeechService._() {
    _events.receiveBroadcastStream().listen((event) {
      if (event is Map &&
          event['state'] != 'started' &&
          event['id'] == speakingId.value) {
        speakingId.value = null;
      }
    }, onError: (_) => speakingId.value = null);
  }

  static final AzkarSpeechService instance = AzkarSpeechService._();

  static const MethodChannel _methods = MethodChannel(
    'sirat/azkar_speech_methods',
  );
  static const EventChannel _events = EventChannel('sirat/azkar_speech_events');

  final ValueNotifier<String?> speakingId = ValueNotifier(null);

  Future<void> speak({
    required String id,
    required String text,
    String languageCode = 'ar',
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError(
        'Speech reading is currently available on Android.',
      );
    }
    if (text.trim().isEmpty) return;
    speakingId.value = id;
    try {
      await _methods.invokeMethod<void>('speak', {
        'id': id,
        'text': text,
        'languageCode': languageCode,
      });
    } catch (_) {
      speakingId.value = null;
      rethrow;
    }
  }

  Future<void> stop() async {
    speakingId.value = null;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      await _methods.invokeMethod<void>('stop');
    }
  }
}

class AzkarSpeechButton extends StatelessWidget {
  const AzkarSpeechButton({
    super.key,
    required this.id,
    required this.text,
    this.label = 'Listen',
    this.languageCode = 'ar',
  });

  final String id;
  final String text;
  final String label;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: AzkarSpeechService.instance.speakingId,
      builder: (context, speakingId, _) {
        final isSpeaking = speakingId == id;
        return TextButton.icon(
          onPressed: () async {
            try {
              if (isSpeaking) {
                await AzkarSpeechService.instance.stop();
              } else {
                await AzkarSpeechService.instance.speak(
                  id: id,
                  text: text,
                  languageCode: languageCode,
                );
              }
            } catch (_) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    context.tr('Speech reading is unavailable on this device.'),
                  ),
                ),
              );
            }
          },
          icon: Icon(
            isSpeaking ? Icons.stop_circle_outlined : Icons.volume_up_rounded,
          ),
          label: LocalizedText(isSpeaking ? 'Stop reading' : label),
        );
      },
    );
  }
}
