# optional_features

The parts of JellyBox that are not open: per-manufacturer UPnP renderer
behaviour, the genre-mix playlist policy, cross-device continuity
(the Jellybox Cloud account, session sync and handoff), and the external music
catalogue used for similar artists, discographies and song previews.

**In Rondo this package is partly real.** The catalogue and Lidarr parts are
open implementations written for Rondo (AGPL, like the app):

- `catalogSources()` installs `DeezerCatalogSource`, a keyless client for
  Deezer's public API (search, artists, discographies, album detail with
  barcodes, previews), cached through `CatalogCacheStore`.
- `LidarrClient` talks to Lidarr's v1 API; `LidarrSignIn` reads a server's API
  key with the user's Lidarr login.

The rest is still the inert stub: no renderer quirk rules, no genre-mix
generator, continuity reporting `available == false`.

Tests run on recorded replies (`test/fixtures`). Live, read-only checks run
with `RONDO_SMOKE=1` (Lidarr details come from `~/.config/rondo/lidarr.env`).

The working implementation is a private package swapped in through
`pubspec_overrides.yaml`:

```yaml
dependency_overrides:
  optional_features:
    git:
      url: git@github.com:avdept/optional_features.git
      ref: main
```

Each feature keeps its own entrypoint, so imports say what they are:

```dart
import 'package:optional_features/upnp_quirks.dart';
import 'package:optional_features/genre_playlists.dart';
import 'package:optional_features/jellybox_cloud.dart';
import 'package:optional_features/catalog.dart';
```

The app hands each feature what it needs through a port it implements —
`GenrePlaylistSource<S>` and `CloudHost<S>` — so none of this code knows what a
Jellyfin item id means.
