import 'dart:async';

import 'audio_engine.dart';
import 'models.dart';

/// In-memory engine for UI development and tests. Produces no sound.
/// Reports [EngineCapabilities.none] so UI gating can be exercised.
class FakeAudioEngine implements AudioEngine {
  FakeAudioEngine();

  final _controller = StreamController<PlaybackState>.broadcast();
  PlaybackState _state = const PlaybackState();

  @override
  PlaybackState get state => _state;

  @override
  Stream<PlaybackState> get stateStream => _controller.stream;

  void _emit(PlaybackState s) {
    _state = s;
    if (!_controller.isClosed) _controller.add(s);
  }

  @override
  Future<EngineCapabilities> getCapabilities() async =>
      EngineCapabilities.none;

  @override
  Future<void> load(
    List<QueueItem> queue, {
    int index = 0,
    int positionMs = 0,
  }) async {
    final valid = queue.isNotEmpty && index >= 0 && index < queue.length;
    _emit(_state.copyWith(
      queue: List.unmodifiable(queue),
      index: valid ? index : -1,
      positionMs: valid ? positionMs : 0,
      status: valid ? PlaybackStatus.ready : PlaybackStatus.idle,
    ));
  }

  @override
  Future<void> play() async {
    if (_state.current == null) return;
    _emit(_state.copyWith(status: PlaybackStatus.playing));
  }

  @override
  Future<void> pause() async {
    if (_state.status != PlaybackStatus.playing) return;
    _emit(_state.copyWith(status: PlaybackStatus.paused));
  }

  @override
  Future<void> seek(int positionMs) async {
    final cur = _state.current;
    if (cur == null) return;
    final max = cur.durationMs > 0 ? cur.durationMs : positionMs;
    _emit(_state.copyWith(positionMs: positionMs.clamp(0, max)));
  }

  @override
  Future<void> skipTo(int index) async {
    if (index < 0 || index >= _state.queue.length) return;
    _emit(_state.copyWith(index: index, positionMs: 0));
  }

  @override
  Future<void> skipNext() async {
    final next = _state.index + 1;
    if (next < _state.queue.length) {
      await skipTo(next);
    } else if (_state.repeat == RepeatMode.all && _state.queue.isNotEmpty) {
      await skipTo(0);
    } else {
      _emit(_state.copyWith(status: PlaybackStatus.ended));
    }
  }

  @override
  Future<void> skipPrevious() async {
    // Conventional behaviour: restart the track if more than 3 s in.
    if (_state.positionMs > 3000 || _state.index <= 0) {
      await seek(0);
    } else {
      await skipTo(_state.index - 1);
    }
  }

  @override
  Future<void> setRepeat(RepeatMode mode) async =>
      _emit(_state.copyWith(repeat: mode));

  @override
  Future<void> setShuffle(bool enabled) async =>
      _emit(_state.copyWith(shuffle: enabled));

  @override
  Future<void> setSpeed(double speed) async =>
      _emit(_state.copyWith(speed: speed.clamp(0.25, 4.0)));

  @override
  Future<void> insert(int index, List<QueueItem> items) async {
    final q = [..._state.queue];
    final at = index.clamp(0, q.length);
    q.insertAll(at, items);
    final cur = _state.index;
    _emit(_state.copyWith(
      queue: List.unmodifiable(q),
      index: (cur >= 0 && at <= cur) ? cur + items.length : cur,
    ));
  }

  @override
  Future<void> remove(int index) async {
    if (index < 0 || index >= _state.queue.length) return;
    final q = [..._state.queue]..removeAt(index);
    var cur = _state.index;
    if (index < cur) cur -= 1;
    if (index == cur) cur = q.isEmpty ? -1 : cur.clamp(0, q.length - 1);
    _emit(_state.copyWith(
      queue: List.unmodifiable(q),
      index: cur,
      status: q.isEmpty ? PlaybackStatus.idle : null,
    ));
  }

  @override
  Future<void> move(int from, int to) async {
    final n = _state.queue.length;
    if (from < 0 || from >= n || to < 0 || to >= n || from == to) return;
    final q = [..._state.queue];
    final item = q.removeAt(from);
    q.insert(to, item);
    var cur = _state.index;
    if (cur == from) {
      cur = to;
    } else if (from < cur && to >= cur) {
      cur -= 1;
    } else if (from > cur && to <= cur) {
      cur += 1;
    }
    _emit(_state.copyWith(queue: List.unmodifiable(q), index: cur));
  }

  @override
  Future<void> playNext(QueueItem item) async =>
      insert(_state.index + 1, [item]);

  @override
  Future<void> dispose() async => _controller.close();
}
