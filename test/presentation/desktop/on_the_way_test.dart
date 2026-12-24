import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/on_the_way.dart';
import 'package:optional_features/optional_features.dart';

void main() {
  LidarrQueueItem item({
    int id = 1,
    int? album = 7,
    double size = 100,
    double left = 36,
    String status = 'downloading',
    String? stage,
    Duration? time,
  }) => LidarrQueueItem(
    id: id,
    title: 'Some.Release.Name',
    albumId: album,
    size: size,
    sizeLeft: left,
    status: status,
    downloadState: stage,
    timeLeft: time,
  );
  const known = LidarrAlbum(id: 7, foreignAlbumId: 'mbid', title: 'Dead Air');
  const wanted = LidarrAlbum(id: 9, foreignAlbumId: 'x', title: 'Low Voltage');

  test('downloads of one album become one row', () {
    final rows = onTheWayAlbums(
      [
        item(time: const Duration(minutes: 2)),
        item(id: 2, left: 0, time: const Duration(minutes: 6)),
      ],
      {7: known},
    );
    expect(rows, hasLength(1));
    expect(rows.single.title, 'Dead Air');
    expect(rows.single.progress, closeTo(0.82, 0.001));
    expect(rows.single.timeLeft, const Duration(minutes: 6));
    expect(rows.single.state, OnTheWayState.downloading);
  });

  test('an unknown album keeps the download name', () {
    expect(
      onTheWayAlbums([item(album: null)], const {}).single.title,
      'Some.Release.Name',
    );
  });

  test('albums sent from here wait at the end until they are found', () {
    final rows = onTheWayAlbums(
      [item()],
      {7: known, 9: wanted},
      pending: [7, 9],
    );
    expect(rows.map((row) => row.title), ['Dead Air', 'Low Voltage']);
    expect(rows.last.state, OnTheWayState.searching);
  });

  test('a blocked import asks for help', () {
    expect(
      onTheWayState([item(status: 'completed', stage: 'importBlocked')]),
      OnTheWayState.stuck,
    );
    expect(
      onTheWayState([item(status: 'completed', stage: 'importPending')]),
      OnTheWayState.importing,
    );
    expect(onTheWayState([item(status: 'queued')]), OnTheWayState.waiting);
  });

  test('Lidarr writes time spans with and without days', () {
    expect(
      parseLidarrTime('00:06:12'),
      const Duration(minutes: 6, seconds: 12),
    );
    expect(parseLidarrTime('1.02:00:00'), const Duration(hours: 26));
    expect(parseLidarrTime(null), isNull);
  });
}
