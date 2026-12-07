# Rondo: Deezer catalogue, global search and Lidarr: plan of work

Status: **in progress (2026-12-06).** User: "start implementing without my approve", so phases run back to back without review stops.

## 0. Decisions

| Q | Decision (2026-12-06) |
|---|---|
| Bring the catalogue and Lidarr back? | **Yes.** Reverses redesign-plan Q4–8 for the catalogue and Lidarr only. Changelog, update notice and genre mixes stay hidden. |
| Who can add music? | **Each user enters their own Lidarr server in the app.** A user without Lidarr can browse the catalogue but **cannot request**. Requests for users without Lidarr: **later** (§9). |
| Deezer 30-second previews | **Off by default** (new setting). |
| Discover (Deezer search) default | **On**, as today. |

## 1. Goal

One search covers your server and the outside world. Your library results come first, then a
"Not in your library" section with **artists and albums** from Deezer. Outside artists and albums open
their own pages (cover, tracks, similar artists, optional previews). If you've connected a Lidarr,
an outside artist or album can be **added to Lidarr** from there. The app follows it through
"searching → downloading → imported", and the album moves to the library side once Navidrome has
scanned it.

## 2. Verified on the real setup (2026-12-06)

| Check | Result |
|---|---|
| Lidarr `lidarr.vitalvoi.beer` | **3.1.6.5079**, API `/api/v1`, form login. API key read with the owner's login and stored in `/root/.config/rondo/lidarr.env` (never in git). |
| Lidarr config | root folder `/music` (1449 GiB free); quality `Any`, `Lossless`, `Standard`; metadata `Standard`, `None`; 37 artists; queue empty. |
| **Lidarr indexers / download clients** | **0 / 0.** Adding works, but **nothing will download** until an indexer and a download client are configured in Lidarr (owner's task, §8 Q1). |
| Deezer public API (no key) | `search/album`, `search/artist`, `album/{id}` (with **UPC** and tracks with **preview** URLs), `artist/{id}/related`, `artist/{id}/albums`: all fine. |
| Barcode chain | Deezer UPC `886443927087` → MusicBrainz release group `aa997ea0…` → Lidarr `album/lookup?term=lidarr:<mbid>` → "Random Access Memories". **The whole match path works.** |

## 3. What exists in the code

| Piece | State |
|---|---|
| `CatalogSource` interface and models (`packages/optional_features/lib/src/catalog`) | Complete; `catalogSources()` is a **stub** returning `[]`. |
| `LidarrClient` (`packages/optional_features/lib/src/lidarr/client.dart`) | Interface complete; **every call throws** (stub). `available` is `false`. |
| `catalog_provider`, `catalog_preview_provider`, `lidarr_provider` (add plans, defaults, queue status, MusicBrainz barcode match) | Real code, idle. |
| UI: `catalog_artist_page`, `catalog_album_page`, `catalog_album_card`, `catalog_actions`, `similar_artists_row`, `lidarr_add_sheet`, `lidarr_connect_form` (address + API key), `lidarr_settings`, search "Not in your library" section (artists only) | Real code (~3,000 lines), hidden. Route names `catalog-artist` / `catalog-album` still in `config/routes.dart`; the pages are not wired in. |
| Settings | `catalogDiscovery` (on), `lidarrUrl`, `lidarrHideAddButton`. No previews setting. |
| `optional_features` | Pure Dart, no Flutter. The JellyBox private override comes through `pubspec_overrides.yaml`; Rondo doesn't use one. |

Because the stubs are an open package of our own, the real implementations go **into the same
files** (no override). The package description and README change to say so (AGPL, ours).

## 4. Phases

Each phase ends with: analyzer clean, all tests green, a debug APK in `/srv/downloads/rondo/`, a short
note in this file, and a **stop for your review**. One small commit per step. Design artifact version is
checked at the start of every UI phase (last read `1796527951-6b13`).

### Phase 1 · Deezer catalogue source (M)

1. `packages/optional_features/lib/src/catalog/deezer/`: `DeezerApi` (Dio, Rondo user agent,
   15 s timeouts, a client-side limiter ≈ 40 requests / 5 s, Deezer's `{"error":{"code":4}}` quota
   reply → back off and retry once).
2. `DeezerCatalogSource implements CatalogSource`, `id = 'deezer'`, `CatalogBrand` (name, colour,
   SVG logo, description):
   - `searchArtists` → `search/artist`; `artist` → `artist/{id}`; `relatedArtists` → `artist/{id}/related`;
   - `albums` → `artist/{id}/albums` (paged to the end); `album` → `album/{id}` (tracks, UPC, cover
     sizes, release date, record type → `CatalogReleaseType`);
   - `previewUrl` → `track/{id}`.preview (fresh each time, since the URLs are signed and expire);
   - `findArtist(name, albumTitles)` → search, then rank candidates by normalised name plus overlap
     with the library album titles. Return `null` under a confidence threshold so wrong matches don't
     show.
   - New `searchAlbums(query)` on `CatalogSource` (search needs albums too).
3. Cache through the existing `CatalogCacheStore` (artist/album details 7 days, search 1 day, related
   7 days, never previews).
4. `catalogSources()` returns `[DeezerCatalogSource(...)]`.
5. Tests: recorded Deezer replies in `packages/optional_features/test/fixtures/deezer/` (parsing,
   paging, quota error, `findArtist` ranking, missing fields), plus a `RONDO_SMOKE=1` live test
   (read-only).

*Result:* unit tests only; nothing visible yet.

### Phase 2 · Search, catalogue pages, previews (M)

1. **Search:** "Not in your library" gets an **Albums** row next to Artists
   (`catalogAlbumSearchProvider`). Deduplicate against library albums by normalised
   artist + title (strip "Deluxe", "Remastered", brackets). Deezer is queried only after the
   same debounce as server search, and only with Discover on and online.
2. **Routes:** wire `catalog-artist` and `catalog-album` again in `app.dart` / `screen_factory.dart`
   (home and search stacks).
3. **Library artist page:** "Not in your library" row (Deezer albums the server lacks) and similar
   artists, both through `catalogMatchProvider`.
4. **Previews:** new `AppSetting.catalogPreviews` (`catalog_previews`, **default false**, syncs). Off
   means no play buttons on catalogue tracks and **no request to the Deezer CDN**. On means the
   existing `catalog_preview_provider` (a preview pauses the main player and resumes it after).
5. Settings → Integrations → **Discover**: "Discover music on Deezer" (exists) plus "Play 30-second
   previews" (new, shown only when Discover is on), with notes on what is sent to Deezer.
6. Tests: widget tests for the search sections, dedupe rules, the setting gating previews (no
   preview call when off), routes.

*Result:* search shows outside artists and albums; their pages open; previews work only when enabled.

### Phase 3 · Real Lidarr client (M)

1. Replace the stub in `lidarr/client.dart` with Lidarr API v1 over Dio with `X-Api-Key`:
   `system/status`, `rootfolder`, `qualityprofile`, `metadataprofile`, `artist/lookup`,
   `album/lookup` (including `lidarr:<mbid>`), `artist` (list, by MBID), `album` (by artist, by
   `foreignAlbumId`), `POST artist`, `POST album` (with `addOptions.searchForNewAlbum`),
   `PUT album/monitor`, `POST command` (`AlbumSearch`, `ArtistSearch`), `queue` (paged, by artist).
   `available => true`.
2. `normalizeBaseUrl`: add a scheme if missing, strip trailing `/` and `/api/v1`, keep a URL base
   (`https://host/lidarr`).
3. Errors → `LidarrException` with a kind: unreachable, unauthorized (401), not Lidarr
   (status call fails or the app name is wrong), rejected (400 with Lidarr's validation messages
   shown), server error.
4. Tests: recorded replies from **this** Lidarr 3.1.6 (API key scrubbed) for every call. Live smoke
   (`RONDO_SMOKE=1`) does **read-only** calls against `lidarr.vitalvoi.beer`. An add/remove smoke test
   runs only with `RONDO_SMOKE_WRITE=1`, and I'll ask before the first run since it changes your
   Lidarr.

*Result:* unit and smoke tests; the existing providers can now really talk to Lidarr.

### Phase 4 · Lidarr in the app, per user (M)

1. **Connect form** (existing `lidarr_connect_form`) with two ways in:
   - **Sign in:** address + Lidarr username and password. The app logs in once (`POST /login`), reads
     the API key from `/initialize.json`, stores **only the key**, and forgets the password and
     cookie. If the server uses no auth or basic auth, the same flow handles that too.
   - **API key:** address + key pasted from Lidarr → Settings → General (the current form).
   - Both verify with `system/status`, show "Connected to Lidarr 3.1.6", and store the key in secure
     storage (exists). Per device and per Rondo user: switching Navidrome user switches the stored
     Lidarr account.
2. **Defaults** (first connect, then editable in Settings): root folder, quality profile, metadata
   profile, "monitor new albums" (none / future / all), "search on add" (on). Fetched from the server;
   the sheet preselects them.
3. **Add sheet** (`lidarr_add_sheet`), reached from catalogue artist/album pages and the search
   rows:
   - *Album:* barcode → MusicBrainz → Lidarr lookup. If the artist isn't in Lidarr, add it
     unmonitored, then add and monitor just this album and search.
   - *Artist:* add with the chosen monitor option.
   - States (from existing providers): not in Lidarr · in Lidarr, not monitored · monitored, missing
     (offer "Search now") · in queue (progress %) · imported (files present) · no match (offer
     "Search again" with a manual term).
4. **Without Lidarr:** the Add button is **not shown** on outside items (no "connect" nag on every
   page). One line under the "Not in your library" header: "Connect Lidarr in Settings to add music",
   hidden by `lidarrHideAddButton`.
5. **After import:** when Lidarr reports the album imported, invalidate catalogue/search/artist
   caches. If the Navidrome user is admin, trigger `startScan` (new Subsonic call). Otherwise wait for
   Navidrome's own scan. The item moves to the library side once it's there.
6. Settings → Integrations → **Lidarr** block: connection status, version, defaults, disconnect,
   "Hide Add to Lidarr".
7. Tests: connect flow (sign-in and key, wrong password, not Lidarr, unreachable), the album add plan
   (artist missing / present), state mapping, gating without Lidarr, cache invalidation, `startScan`
   only for admins.

*Result:* end to end on your phone. Search → outside album → Add to Lidarr → appears in Lidarr. A
download happens only after Lidarr has an indexer and a download client (§2).

### Phase 5 · Black & Ice pass and docs (S–M)

1. Restyle the 8 design screens (C-Artist, C-Album, C-Status, C-Add, C-Confirm, C-NotConnected,
   C-Looking, C-SearchAgain) plus T-Lidarr and the new Discover/Lidarr settings blocks to the design
   artifact. Follow the style rules (no blur, no `onPrimary` foreground; `style_rules_test` guards
   it). Screens the design doesn't cover (sign-in variant of the connect form, defaults editor) are
   built in the same style and listed for your check.
2. Update `docs/redesign-plan.md` §5 from "Skip" to "Done"; `docs/fork-plan.md` outbound hosts;
   README: integrations list, what goes to Deezer / MusicBrainz / your Lidarr, previews off by
   default.
3. Release APK to `/srv/downloads/rondo/`.

*Result:* release build for you to test.

## 5. Outbound hosts after this work

| Host | When | What it sees |
|---|---|---|
| `api.deezer.com` | Discover on (default) and you search or open an outside artist/album | search text, IP |
| Deezer CDN (`*.dzcdn.net`) | **only with previews on** | which preview, IP |
| `musicbrainz.org` | opening the add sheet of an outside album (Lidarr connected) | album barcode |
| the user's Lidarr | only when connected | add/lookup/queue calls |

## 6. Security notes

- The Lidarr API key is a full admin key for **that user's own** Lidarr; it stays in Android secure
  storage on their phone, never in logs, diagnostics exports or backups.
- The sign-in flow never stores the password.
- Test credentials live only in `/root/.config/rondo/lidarr.env`; recorded fixtures are scrubbed
  (a test fails if a fixture contains a 32-hex key).

## 7. Risks

- **Deezer API terms and limits:** a free, keyless API with a per-IP quota; fine for a personal client,
  with the caching and limiter above. If Deezer changes it, the catalogue simply hides (sources return
  errors → sections disappear).
- **Albums without a barcode or MusicBrainz entry:** the sheet falls back to Lidarr's own
  `album/lookup` by "artist title", and offers "Search again".
- **`/music` vs the Navidrome library:** imports appear in Navidrome only if Navidrome scans the
  folder Lidarr writes to (§8 Q2).

## 8. Open questions

1. **Lidarr has 0 indexers and 0 download clients.** Adding will work, but nothing downloads. Will you
   set those up, or should I? It needs indexer and download-client details.
2. Does Navidrome scan the same `/music` that Lidarr writes to?
3. OK to run the write smoke test (adds one album to your Lidarr, then removes it) in phase 3?

## 9. Later (not in this plan)

Requests for users **without** their own Lidarr: a small server-side "Rondo Requests" service next to
the owner's Lidarr that holds the key, signs users in with their Navidrome login, and has an approval
queue and per-user limits. Draft design kept in git history (`42a9796`).

## 10. Progress

| Phase | Commit | Notes |
|---|---|---|
| Plan | e2ff5af | |
| 1 · Deezer source | 5df1950 | Live check against api.deezer.com passes. |
| 2 · Search, pages, previews | 6660242 | Routes, the artist page's "Not in your library" row and similar artists were still wired; only the source was missing. |
| 3 · Lidarr client | f758fba | Recorded on Lidarr 3.1.6. Found and fixed: an empty address crashed Dio (the app builds such a client to check availability). |
| 4 · Per-user Lidarr | see git log | Sign-in verified live (same key as the stored one; a wrong password is refused). The write smoke test was **not** run: it would change the owner's Lidarr. |
| 5 · Design pass, docs | see git log | Design artifact moved to `1796531737-9fde`; the 11 screens this work uses are unchanged (sha256 checked). |

### Deviations from the design

- **C-NotConnected** is not built: users without their own Lidarr get no Add button, only a hint line (user decision 2026-12-06).
- **Connect Lidarr** adds "Sign in with your Lidarr login" (the default) next to the design's API-key form.
- **Settings → Lidarr** adds "New artists monitor" (all / future / nothing); **Discover** adds "Play 30-second previews".
- **C-Artist** keeps the shared artist header of the library artist page (round picture beside the name) instead of the 300 px picture; the rest (button across the page, type chips, two columns) follows the design.

### Still open

- Lidarr has **0 indexers and 0 download clients**, so nothing downloads yet (§8 Q1).
- Whether Navidrome scans the folder Lidarr writes to (§8 Q2).
- Imports are followed only while the app runs; a restart forgets pending albums (the library still updates on the server's own scan).


## 2026-12-07: MusicBrainz as the catalogue

Deezer merges different artists who share a name into one profile, so their
albums mixed on catalogue artist pages. The catalogue is now
`MusicBrainzCatalogSource` (`packages/optional_features/lib/src/catalog/musicbrainz/`),
with Deezer kept only for what MusicBrainz lacks (decided with the user):

- **MusicBrainz:** artist search (with the disambiguation shown, e.g.
  "1980s–1990s US grunge band"), matching library artists (by the server's
  MusicBrainz artist id when it has one, else by name + album overlap),
  discographies (`release-group-status=website-default`, so no bootlegs),
  track lists of the most typical release, covers from the Cover Art Archive.
- **Deezer:** album search (MusicBrainz ranks tributes above the real album),
  artist photos and fans (through the Deezer link on the MusicBrainz artist),
  related artists (ids `deezer:<id>`, resolved to MusicBrainz when opened),
  previews (through the release's barcode, then other barcodes, then search).
- **Lidarr:** MusicBrainz albums and artists are looked up by id
  (`lidarr:<mbid>`), and "already in Lidarr" compares artist ids, so a
  namesake is never shown as added. Deezer albums still go through the barcode.
- New release types `live` and `other`, so live albums and remixes aren't
  listed as missing albums.
- MusicBrainz allows 1 request/s; the client spaces requests 1.1 s apart and
  retries 503s. Everything is cached (1 day for searches, 7 for details).
