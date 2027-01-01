<div align="center">

<img src="./design/brand/rondo-icon-512.png" width="120" alt="Rondo logo">

# Rondo

**A music player for Android phones, for Navidrome and other Subsonic / OpenSubsonic servers.**

[![License: AGPL v3](https://img.shields.io/badge/license-AGPL--3.0-blue)](./LICENSE)

</div>

---

> [!NOTE]
> **Rondo is a modified fork of [JellyBox Player](https://github.com/avdept/JellyBoxPlayer)**
> (upstream commit `b03877e`), released under the same
> [GNU Affero General Public License v3.0](./LICENSE). It has been modified
> since December 2026: it is Android-phone only, talks to Subsonic-family
> servers, sends nothing to the upstream author's services, and has its own
> name, icon and application id (`org.arbeck03.rondo`). It is not affiliated
> with or endorsed by the JellyBox project. The full list of changes is in
> the git history; the plan is in [docs/fork-plan.md](./docs/fork-plan.md).

Rondo is a client, not a server. You need a running
[Navidrome](https://www.navidrome.org) (or another OpenSubsonic-compatible)
server with a music library on it.

## Status

Work in progress. Phase 1 (Android only, upstream services removed, Rondo
identity) is done, and so are the "Black & Ice" palettes, fonts and shared
components; the screens are rebuilt on them next. Jellyfin and Emby support is
still in the code and goes in Phase 2. There are no releases yet.

Fonts: [Manrope](https://github.com/sharanda/manrope), Inter and Onest, each
under the SIL Open Font License (`assets/fonts/*/OFL.txt`).

## Features

- Browse albums, artists, songs, genres, playlists and music folders
- Offline downloads and progressive caching
- Lyrics from the server (OpenSubsonic `songLyrics`), with LRCLIB as a fallback
- Notification and lock-screen controls, home-screen widget
- Casting to Chromecast and DLNA / UPnP renderers
- Scrobbling to Last.fm and ListenBrainz (optional, your own accounts)
- Search beyond your library: artists and albums you don't have come from
  Deezer, with 30-second previews if you turn them on
- Add what you're missing to your own Lidarr (sign in with your Lidarr login
  or paste its API key); Rondo follows the download and refreshes your
  library once Lidarr has imported it

## Privacy: where Rondo connects

Rondo has no analytics, crash reporting or in-app review prompts. Apart from your own server it only connects to the services below,
and only for the feature named:

| Host | When |
|---|---|
| Your music server | Always |
| The Rondo downloads host | Looking for a new version, only in builds made with `UPDATE_URL` (see below). The background check can be turned off in Settings › About |
| `lrclib.net` | Lyrics, when the server has none |
| `ws.audioscrobbler.com` | Only once you connect a Last.fm account |
| `api.listenbrainz.org` | Only once you connect a ListenBrainz account |
| `webservice.fanart.tv` | Artist backgrounds, only with your own fanart.tv API key |
| `artwork.m8tec.top` | Animated covers; off by default |
| `api.deezer.com` | Search and pages for music not on your server (Settings → Connections → Look beyond my library, on by default); your search text is sent |
| Deezer's CDN (`*.dzcdn.net`) | Covers of music not on your server, and 30-second previews (previews are **off by default**) |
| `coverartarchive.org` (and `archive.org`, where it keeps its pictures) | Covers of music not on your server, in the ListenBrainz stats, and to pick from in the library check-up |
| `musicbrainz.org` | Matching an album to Lidarr by its barcode, only once you connect Lidarr; and finding covers when you open "Albums without a cover" in the library check-up (artist and album name are sent) |
| `demo.navidrome.org` | Only when you tap "Try the demo" while setting up |
| `www.navidrome.org` | Only when you tap "Open navidrome.org"; opens in your browser |
| Your Lidarr server | Only once you connect it; each user of your music server connects their own |
| Your `rondo-share` service | Only once you add its address (Settings → Connections → Share links), and only when you share an album or song as a link; your login goes to it once, to make the link ([share service](https://github.com/arbeck03/rondo-share)) |
| Devices on your network | Chromecast and DLNA discovery and casting (the Google Cast library runs as part of Android) |

**Settings → Privacy** shows the same list inside the app, with the time each
address last heard from Rondo (kept on the phone, only the time), and one
button that cuts off everything but your own server.

## Development

Requires Flutter 3.47.9.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # freezed, json_serializable, retrofit
flutter run                                                # an Android phone or emulator
```

Run the tests with `flutter test` and the analyzer with `flutter analyze`.

### Updates inside the app

Built with `--dart-define=UPDATE_URL=https://<host>/update.json`, the app looks
for a new version when it opens and every 15 minutes in the background, shows
a notification, and downloads and installs the APK itself. Without it there is
no update check. The file sits next to the APK:

```json
{
  "id": "2320-1766000000", "version": "1.3.0", "versionCode": 2320,
  "file": "rondo-1.3.0-arm64.apk", "size": 31356477, "sha256": "…",
  "notes": ["What's new"]
}
```

A new `id` notifies again about the same version. Android only installs an
APK signed with the same key as the installed app.

The app's identity (application id, label, deep-link scheme) is set at the
top of `android/app/build.gradle` and in `lib/src/config/app_identity.dart`;
`test/config/app_identity_test.dart` checks that the two agree.

Upstream's CI workflows and fastlane lanes are kept for reference in
`.github/workflows-disabled/` and `android/fastlane-disabled/` and do not run.

Never commit server addresses or credentials. Keep test-server details in a
file outside the repository.

## License

[GNU Affero General Public License v3.0](./LICENSE). Rondo is based on
JellyBox Player; the upstream copyright notices are kept in the source.
