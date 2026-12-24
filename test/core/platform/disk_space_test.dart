import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/platform/disk_space.dart';

void main() {
  test('reads the free space of df, also with spaces in names', () {
    const head = 'Filesystem 1024-blocks Used Available Capacity Mounted on\n';
    expect(
      freeBytesOfDf('${head}my disk 100 1000 400 500 45% /media/my music\n'),
      500 * 1024,
    );
    expect(freeBytesOfDf('${head}tmpfs 10 0 10 0% /run'), 10 * 1024);
    expect(freeBytesOfDf(head), isNull);
    expect(freeBytesOfDf('df: no such file'), isNull);
  });
}
