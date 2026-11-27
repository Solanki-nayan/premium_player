import 'package:audio_engine/audio_engine.dart';
import 'package:flutter_test/flutter_test.dart';

QueueItem item(String id, {int dur = 200000}) =>
    QueueItem(id: id, uri: 'content://$id', title: 'T$id', durationMs: dur);

void main() {
  late FakeAudioEngine e;
  setUp(() => e = FakeAudioEngine());
  tearDown(() => e.dispose());

  test('load sets index and ready status; play/pause toggle', () async {
    await e.load([item('a'), item('b')], index: 1);
    expect(e.state.current?.id, 'b');
    expect(e.state.status, PlaybackStatus.ready);
    await e.play();
    expect(e.state.status, PlaybackStatus.playing);
    await e.pause();
    expect(e.state.status, PlaybackStatus.paused);
  });

  test('play on empty queue does nothing', () async {
    await e.play();
    expect(e.state.status, PlaybackStatus.idle);
  });

  test('skipNext wraps with repeat all, ends otherwise', () async {
    await e.load([item('a'), item('b')], index: 1);
    await e.skipNext();
    expect(e.state.status, PlaybackStatus.ended);
    await e.setRepeat(RepeatMode.all);
    await e.skipNext();
    expect(e.state.index, 0);
  });

  test('skipPrevious restarts when past 3s', () async {
    await e.load([item('a'), item('b')], index: 1);
    await e.seek(5000);
    await e.skipPrevious();
    expect(e.state.index, 1);
    expect(e.state.positionMs, 0);
    await e.skipPrevious();
    expect(e.state.index, 0);
  });

  test('seek is clamped to track duration', () async {
    await e.load([item('a', dur: 1000)]);
    await e.seek(99999);
    expect(e.state.positionMs, 1000);
    await e.seek(-5);
    expect(e.state.positionMs, 0);
  });

  test('insert before current shifts index; remove before current shifts back',
      () async {
    await e.load([item('a'), item('b'), item('c')], index: 1);
    await e.insert(0, [item('x')]);
    expect(e.state.current?.id, 'b');
    await e.remove(0);
    expect(e.state.current?.id, 'b');
    expect(e.state.queue.map((i) => i.id), ['a', 'b', 'c']);
  });

  test('move keeps pointing at the same current track', () async {
    await e.load([item('a'), item('b'), item('c'), item('d')], index: 1);
    await e.move(3, 0); // d to front, current b shifts
    expect(e.state.current?.id, 'b');
    await e.move(1, 3); // a to end, current b shifts
    expect(e.state.current?.id, 'b');
    await e.move(e.state.index, 0); // move current itself
    expect(e.state.current?.id, 'b');
    expect(e.state.index, 0);
  });

  test('playNext inserts after current', () async {
    await e.load([item('a'), item('b')], index: 0);
    await e.playNext(item('n'));
    expect(e.state.queue.map((i) => i.id), ['a', 'n', 'b']);
  });

  test('capabilities claim nothing', () async {
    final c = await e.getCapabilities();
    expect(c.eqBandCounts, isEmpty);
    expect(c.supportsCrossfade, isFalse);
  });
}
