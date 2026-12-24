import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The time now; tests set it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
