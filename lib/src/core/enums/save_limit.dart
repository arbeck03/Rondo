/// "Never use more than": the most saved and recent music may take.
enum SaveLimit {
  none(0),
  gb4(4),
  gb8(8),
  gb12(12),
  gb16(16),
  gb32(32),
  gb64(64),
  gb128(128);

  const SaveLimit(this.gigabytes);

  final int gigabytes;

  int get bytes => gigabytes * 1024 * 1024 * 1024;

  bool get isSet => this != none;
}
