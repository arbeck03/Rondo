import 'dart:convert';
import 'dart:typed_data';

const soundMoods = [
  'happy', 'sad', 'relaxed', 'aggressive', 'party', 'danceable', //
];

/// A `vectors.bin` as the server writes it. [songs] are vectors of −127…127
/// by song id; [energy] 0–1 makes a song calm or loud.
Uint8List soundFile(
  Map<String, List<int>> songs, {
  Map<String, double> energy = const {},
  String projection = 'a1b2c3d4',
  int? count,
  int format = 1,
}) {
  final header = utf8.encode(
    jsonEncode({
      'format': format,
      'model': 'discogs-effnet-1',
      'analysisVersion': 2,
      'projection': projection,
      'dims': songs.values.first.length,
      'count': count ?? songs.length,
      'moods': soundMoods,
    }),
  );
  final bytes = BytesBuilder()
    ..add(ascii.encode('RSV1'))
    ..add(
      Uint8List(4)
        ..buffer.asByteData().setUint32(0, header.length, Endian.little),
    )
    ..add(header);
  for (final id in songs.keys) {
    final name = utf8.encode(id);
    bytes
      ..addByte(name.length)
      ..add(name);
  }
  for (final vector in songs.values) {
    bytes.add([for (final value in vector) value & 0xff]);
  }
  for (final id in songs.keys) {
    final loud = ((energy[id] ?? 0.5) * 255).round();
    bytes.add([0, 0, 255 - loud, loud, loud, loud]);
  }
  return bytes.toBytes();
}
