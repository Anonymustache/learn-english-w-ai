import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class Sound {
  static final Map<String, AudioPlayer> _players = {};

  /// Plays a bundled asset. Never throws: a sound that fails to play must not
  /// interrupt the test.
  static Future<void> playSound(String asset) async {
    try {
      final AudioPlayer player = _players.putIfAbsent(
        asset,
        // Assets are in "sounds/", not under the default "assets/" prefix.
        () => AudioPlayer()..audioCache = AudioCache(prefix: ""),
      );

      await player.stop();
      await player.play(AssetSource(asset));
    } catch (error) {
      debugPrint("Could not play $asset: $error");
    }
  }
}
