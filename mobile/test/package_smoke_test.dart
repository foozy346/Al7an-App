import 'package:audio_service/audio_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

/// Guards the Phase 3 package set against accidental incompatible upgrades.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('audio, connectivity and file/download packages load', () async {
    final player = AudioPlayer();
    await player.dispose();

    final connectivity = Connectivity();
    expect(connectivity, isNotNull);

    final client = http.Client();
    client.close();

    expect(getApplicationDocumentsDirectory, isA<Function>());

    final handler = _SmokeAudioHandler();
    expect(handler, isA<BaseAudioHandler>());
  });
}

class _SmokeAudioHandler extends BaseAudioHandler {}
