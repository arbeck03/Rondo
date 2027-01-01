import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';

/// Resolves an artist into either a library [LibraryItem] or a [CatalogArtist]
/// so tapping an artist name never silently fails when an ID is missing,
/// stale, external (Octo), or offline.
Future<({LibraryItem? owned, CatalogArtist? catalog})> resolveArtistTarget(
  WidgetRef ref, {
  String? artistId,
  String? artistName,
  bool external = false,
  String? catalogSourceId,
  String? catalogArtistId,
}) async {
  final client = ref.read(mediaServerClientProvider);
  final id = artistId?.trim() ?? '';
  final name = artistName?.trim() ?? '';

  if (!external && id.isNotEmpty) {
    try {
      final item = await client.getItem(id, kind: ItemKind.artist);
      return (owned: item, catalog: null);
    } on Object {
      // Fall through to name lookup or a minimal local artist item.
    }
  }

  final sources = ref.read(catalogSourcesProvider);
  final primarySource = catalogSourceId == null
      ? null
      : ref.read(catalogSourceProvider(catalogSourceId));

  if (name.isNotEmpty) {
    final found = await artistPageNamed(
      client,
      primarySource,
      name,
      catalogArtistId: catalogArtistId,
      fallbackSources: sources,
    );
    if (found.owned != null || found.catalog != null) return found;

    // If a joint credit like "Artist A, Artist B" or "Artist A feat. B"
    // didn't match as a whole, retry with the lead artist name.
    final lead = _leadArtistName(name);
    if (lead != null && lead != name) {
      final leadFound = await artistPageNamed(
        client,
        primarySource,
        lead,
        fallbackSources: sources,
      );
      if (leadFound.owned != null || leadFound.catalog != null) {
        return leadFound;
      }
    }
  }

  // Offline or transient server error with a known library artist ID: still
  // open the artist page with a stub item so cached/downloaded albums show.
  if (!external && id.isNotEmpty && name.isNotEmpty) {
    return (
      owned: LibraryItem(id: id, name: name, kind: ItemKind.artist),
      catalog: null,
    );
  }

  return (owned: null, catalog: null);
}

final _leadSplit = RegExp(
  r'\s*(?:,|;|/|&|\bfeat\.?|\bft\.?|\bfeaturing|\bwith|\bx)\s+',
  caseSensitive: false,
);

String? _leadArtistName(String name) {
  final match = _leadSplit.firstMatch(name);
  if (match == null) return null;
  final lead = name.substring(0, match.start).trim();
  return lead.isEmpty ? null : lead;
}

/// Opens the resolved artist page on the current branch (or replaces the
/// current player sheet via [popFirst] + [useGo]).
Future<void> openArtistProfile(
  BuildContext context,
  WidgetRef ref, {
  String? artistId,
  String? artistName,
  bool external = false,
  String? catalogSourceId,
  String? catalogArtistId,
  bool popFirst = false,
  bool useGo = false,
}) async {
  final resolved = await resolveArtistTarget(
    ref,
    artistId: artistId,
    artistName: artistName,
    external: external,
    catalogSourceId: catalogSourceId,
    catalogArtistId: catalogArtistId,
  );
  if (!context.mounted) return;
  final target = resolved.owned ?? resolved.catalog;
  if (target == null) {
    final label = artistName?.trim();
    if (label != null && label.isNotEmpty) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(S.of(context).noPageFor(label))));
    }
    return;
  }
  final route = resolved.owned != null ? Routes.artist : Routes.catalogArtist;
  final router = GoRouter.of(context);
  if (popFirst) Navigator.of(context).pop();
  if (useGo) {
    router.goNamed(route.name, extra: {'artist': target});
  } else {
    unawaited(
      router.pushNamed(
        branchAwareName(context, route),
        extra: {'artist': target},
      ),
    );
  }
}
