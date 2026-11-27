// Pigeon definition for the Dart <-> native boundary.
//
// Generate (from packages/audio_engine):
//   dart run pigeon --input pigeons/audio_api.dart
//
// Phase 1 only defines the contract. The Kotlin/Swift implementations are
// written in Phase 3 (transport/queue) and Phase 4 (DSP config). Generated
// files are written into the (not yet implemented) platform packages.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(PigeonOptions(
  dartOut: 'lib/src/generated/audio_api.g.dart',
  kotlinOut:
      '../audio_engine_android/android/src/main/kotlin/app/player/audio_engine/AudioApi.g.kt',
  kotlinOptions: KotlinOptions(package: 'app.player.audio_engine'),
  swiftOut: '../audio_engine_ios/ios/Classes/AudioApi.g.swift',
))
class QueueItemMsg {
  QueueItemMsg({
    required this.id,
    required this.uri,
    required this.title,
    required this.artist,
    required this.album,
    required this.durationMs,
    this.artworkUri,
  });

  String id;
  String uri;
  String title;
  String artist;
  String album;
  int durationMs;
  String? artworkUri;
}

class CapabilitiesMsg {
  CapabilitiesMsg({
    required this.engineName,
    required this.eqBandCounts,
    required this.formats,
    required this.effects,
    required this.supportsCrossfade,
    required this.supportsGapless,
    required this.supportsIndependentPitch,
  });

  String engineName;
  List<int> eqBandCounts;
  List<String> formats;
  List<String> effects;
  bool supportsCrossfade;
  bool supportsGapless;
  bool supportsIndependentPitch;
}

/// repeat: 0 off, 1 all, 2 one.
@HostApi()
abstract class AudioHostApi {
  CapabilitiesMsg getCapabilities();
  void load(List<QueueItemMsg> queue, int index, int positionMs);
  void play();
  void pause();
  void seek(int positionMs);
  void skipTo(int index);
  void skipNext();
  void skipPrevious();
  void setRepeat(int mode);
  void setShuffle(bool enabled);
  void setSpeed(double speed);
  void insert(int index, List<QueueItemMsg> items);
  void remove(int index);
  void move(int from, int to);
}
