import 'models.dart';

/// The only thing Dart knows about playback. Implemented per platform through
/// Pigeon (Phase 3 for transport, Phase 4+ for DSP). The native layer owns the
/// queue, session and process lifetime; Dart is a UI/state client.
///
/// Not yet on this interface (added in the phase that implements it, so the
/// interface never promises something no engine can do):
/// crossfade, gapless, A-B loop, ReplayGain, per-song gain, sleep timer,
/// pitch, and `applyDspConfig` (Phase 4).
abstract class AudioEngine {
  /// Latest playback snapshot, re-emitted on every native state change.
  Stream<PlaybackState> get stateStream;

  /// Current snapshot (synchronous read for UI build methods).
  PlaybackState get state;

  Future<EngineCapabilities> getCapabilities();

  // Transport
  Future<void> load(List<QueueItem> queue, {int index = 0, int positionMs = 0});
  Future<void> play();
  Future<void> pause();
  Future<void> seek(int positionMs);
  Future<void> skipTo(int index);
  Future<void> skipNext();
  Future<void> skipPrevious();
  Future<void> setRepeat(RepeatMode mode);
  Future<void> setShuffle(bool enabled);
  Future<void> setSpeed(double speed);

  // Queue operations (native applies, then emits a new snapshot)
  Future<void> insert(int index, List<QueueItem> items);
  Future<void> remove(int index);
  Future<void> move(int from, int to);
  Future<void> playNext(QueueItem item);

  Future<void> dispose();
}
