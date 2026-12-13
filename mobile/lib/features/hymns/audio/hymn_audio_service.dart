import 'package:al7an_app/features/hymns/audio/hymn_audio_controller.dart';
import 'package:al7an_app/features/hymns/audio/hymn_audio_handler.dart';
import 'package:al7an_app/features/hymns/audio/hymn_audio_resolver.dart';
import 'package:al7an_app/features/hymns/audio/hymn_playback_engine.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';

/// Creates the platform-appropriate playback engine.
///
/// Android and iOS use `audio_service` so playback continues with lock-screen
/// controls. Web and desktop use plain `just_audio`.
class HymnAudioService {
  const HymnAudioService._();

  static Future<HymnAudioController> create({
    required HymnAudioResolver resolver,
  }) async {
    HymnPlaybackEngine engine;
    final useAudioService =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    if (useAudioService) {
      engine = await AudioService.init<HymnAudioHandler>(
        builder: HymnAudioHandler.new,
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.al7an.al7an_app.playback',
          androidNotificationChannelName: 'Al7an playback',
          androidNotificationOngoing: true,
          androidStopForegroundOnPause: true,
        ),
      );
    } else {
      engine = JustAudioEngine();
    }

    return HymnAudioController(engine: engine, resolver: resolver);
  }
}
