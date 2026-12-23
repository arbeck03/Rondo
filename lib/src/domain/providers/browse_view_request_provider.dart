import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';

final browseViewRequestProvider = StateProvider<ItemList?>((ref) => null);

/// Counts taps on the Search tab while it is open: they focus the field.
final searchTabReselectedProvider = StateProvider<int>((ref) => 0);
