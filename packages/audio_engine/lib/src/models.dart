import 'package:flutter/foundation.dart';

enum RepeatMode { off, all, one }

enum PlaybackStatus { idle, loading, ready, playing, paused, ended, error }

@immutable
class QueueItem {
  const QueueItem({
    required this.id,
    required this.uri,
    required this.title,
    this.artist = '',
    this.album = '',
    this.durationMs = 0,
    this.artworkUri,
  });

  /// Stable app-level id (the songs.id row), not the platform id.
  final String id;

  /// content:// URI (Android) or file/bookmark-resolved URL (iOS).
  final String uri;
  final String title;
  final String artist;
  final String album;
  final int durationMs;
  final String? artworkUri;
}

@immutable
class PlaybackState {
  const PlaybackState({
    this.status = PlaybackStatus.idle,
    this.queue = const [],
    this.index = -1,
    this.positionMs = 0,
    this.bufferedMs = 0,
    this.repeat = RepeatMode.off,
    this.shuffle = false,
    this.speed = 1.0,
    this.error,
  });

  final PlaybackStatus status;

  /// Snapshot only: the native layer owns the authoritative queue.
  final List<QueueItem> queue;
  final int index;
  final int positionMs;
  final int bufferedMs;
  final RepeatMode repeat;
  final bool shuffle;
  final double speed;
  final String? error;

  QueueItem? get current =>
      index >= 0 && index < queue.length ? queue[index] : null;

  PlaybackState copyWith({
    PlaybackStatus? status,
    List<QueueItem>? queue,
    int? index,
    int? positionMs,
    int? bufferedMs,
    RepeatMode? repeat,
    bool? shuffle,
    double? speed,
    String? error,
  }) =>
      PlaybackState(
        status: status ?? this.status,
        queue: queue ?? this.queue,
        index: index ?? this.index,
        positionMs: positionMs ?? this.positionMs,
        bufferedMs: bufferedMs ?? this.bufferedMs,
        repeat: repeat ?? this.repeat,
        shuffle: shuffle ?? this.shuffle,
        speed: speed ?? this.speed,
        error: error,
      );
}

/// What the device + platform genuinely support. The UI renders only what is
/// listed here and shows fallbacks honestly; it never assumes a feature.
@immutable
class EngineCapabilities {
  const EngineCapabilities({
    required this.engineName,
    this.eqBandCounts = const [],
    this.formats = const [],
    this.effects = const [],
    this.supportsCrossfade = false,
    this.supportsGapless = false,
    this.supportsIndependentPitch = false,
  });

  final String engineName;
  final List<int> eqBandCounts;
  final List<String> formats;
  final List<String> effects;
  final bool supportsCrossfade;
  final bool supportsGapless;
  final bool supportsIndependentPitch;

  /// Phase 1: nothing beyond basic transport is claimed.
  static const none = EngineCapabilities(engineName: 'none');
}
