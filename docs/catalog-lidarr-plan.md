# Rondo: Deezer catalogue, global search and Lidarr requests: plan

Status: **draft 2026-12-06, waiting for review.** No code yet.

## 0. Decisions so far (2026-12-06)

| Q | Decision |
|---|---|
| Bring the catalogue and Lidarr back? | **Yes.** This reverses redesign-plan Q4–8 ("stay hidden") for the catalogue and Lidarr only. Changelog, update notice and genre mixes stay hidden. |
| Who can add music? | **Every user of the Navidrome server**, not only the owner. |
| Deezer 30-second previews | **Off by default** (new setting). |

## 1. Goal

Search covers both your server and the outside world. A search for an artist or album shows your
library first, then a "Not in your library" section from Deezer. From an artist or album that
isn't on the server, any user can **request** it. The request goes to Lidarr, which downloads it, and
Navidrome picks it up on its next scan.

## 2. What exists today

| Piece | State |
|---|---|
| Search page "Not in your library" section (`search_results_sliver.dart`) | Built for **artists only**; empty because `catalogSources()` returns `[]`. |
| Catalogue pages `catalog_artist_page`, `catalog_album_page`, `catalog_album_card`, `similar_artists_row`, previews (`catalog_preview_provider`) | Built, hidden; routes removed in the fork. |
| `CatalogSource` interface and models (`packages/optional_features/lib/src/catalog`) | Complete. The **implementation is a stub** (JellyBox keeps the real one private). |
| `LidarrClient` (`packages/optional_features/lib/src/lidarr/client.dart`) | Interface complete, **every call is a stub** that throws. |
| `lidarr_provider.dart`, `LidarrAddSheet`, `lidarr_connect_form`, `lidarr_settings` | Built: add plans, profiles, root folder, monitoring, queue status. Catalogue album → MusicBrainz release group goes **through the barcode (UPC)** (`MusicBrainzClient.releasesByBarcode`, real code). |
| Multi-user requests | **Nothing.** The app talks to Lidarr directly with the admin API key. |

The `optional_features` package is pure Dart (no Flutter), so the same Lidarr client can run on a server.

## 3. Architecture

```
Rondo app ──search──▶ Deezer public API (api.deezer.com, no key)
    │       └─preview▶ Deezer CDN (only when previews are on)
    │
    ├──barcode──▶ musicbrainz.org          (album → release group MBID)
    │
    └──request──▶ Rondo Requests service ──▶ Lidarr (API key lives only here)
                     │
                     └──auth check──▶ Navidrome (Subsonic getUser)
```

**Why a service:** a Lidarr API key is a full admin key. Users other than the owner must never get it.
So the app never talks to Lidarr. It talks to a small **Rondo Requests** service that runs next to
Lidarr and holds the key. Users sign in with **their Navidrome login**, so nobody needs a new account.

The owner also goes through the service (one code path, no key on any phone). The existing
direct-Lidarr connect form is removed; its add sheet becomes the request sheet.

## 4. Rondo Requests service

- **Language:** Dart (`shelf`), in this repo under `server/rondo_requests/`, reusing
  `optional_features`' `LidarrClient`. Ships as a Docker image plus a `compose.yaml` example and a
  Caddy snippet.
- **Auth:** each call carries the user's Subsonic credentials (user + token + salt, which the app
  already has). The service calls Navidrome `getUser` to check them and caches the result for a few
  minutes. **Admin = Navidrome `adminRole`.** Nothing about the password is stored.
- **Storage:** SQLite (requests, users seen, settings).
- **Config (env/file, set by the owner):** Navidrome URL, Lidarr URL + API key, quality profile, metadata
  profile, root folder, approval mode, per-user limit.
- **Endpoints** (JSON, `/api/v1`):
  - `GET  /status?mbid=…&type=album|artist`: in library / in Lidarr / downloading (queue %) / requested
    (by whom) / not found.
  - `POST /requests`: body `{type, mbid, title, artist, coverUrl, source: {deezer id}}`.
  - `GET  /requests?mine=1`: own requests; admins can list all.
  - `POST /requests/{id}/approve`, `/deny` (with an optional note): admins only.
  - `DELETE /requests/{id}`: cancel your own pending request.
  - `GET  /info`: version, approval mode, the caller's limits and role (lets the app adapt).
- **Approval modes:** `auto` (every request goes straight to Lidarr) or `approve` (admins'
  requests go straight through, others wait in an approval queue). The default is in Q2.
- **Lifecycle:** pending → approved → searching → downloading (from Lidarr's queue) → available (Lidarr
  has the files) / failed / denied. A background job polls Lidarr every few minutes.
- **Limits:** N requests per user per week (owner-set; admins unlimited). Duplicate requests attach
  to the existing one.
- **Discovery:** the app first tries `<navidrome-url>/rondo-requests/api/v1/info` (the Caddy snippet
  mounts it there). If that fails, the user types the URL once in Settings.

## 5. App changes

1. **Deezer `CatalogSource`** (in `optional_features`, so it replaces the stub): `searchArtists`,
   `artist`, `relatedArtists`, `albums`, `album` (tracks, UPC, cover), `previewUrl`, `findArtist`
   (matches a library artist by name and album titles, as the interface intends). It uses the
   existing `CatalogCacheStore` and the Rondo user agent, and stays polite about Deezer's rate limit
   (≈50 requests / 5 s).
2. **Search:** the "Not in your library" section gets **albums too** (Deezer `search/album`), deduplicated
   against library albums by normalised artist + title. Artists keep their current logic.
3. **Catalogue pages** come back: routes `catalog-artist` and `catalog-album`, artist page
   "Not in your library" row and similar artists. Library artist pages show their missing albums.
4. **Previews:** new setting `catalogPreviews`, **default off**. With it off, preview buttons are not shown
   and no request goes to the Deezer CDN.
5. **Request sheet** (rework of `LidarrAddSheet`): shows the service status for the item and offers
   Request / Cancel. Admins also see "Approve" when it's pending. Quality, root folder and monitoring are
   no longer chosen on the phone; the service config decides them.
6. **New screens:** *My requests* (list with status chips and download %) and, for admins, an
   *Approvals* queue with a badge. Both live under Settings → Integrations → Requests, with a
   shortcut from the library's "Not in your library" rows.
7. **Settings → Integrations:** "Discover (Deezer)" toggle (existing `catalogDiscovery`), "Previews"
   toggle, "Requests" block (status of the service, URL if discovery failed).
8. **Availability:** when a request reaches *available*, the app clears the cached search and
   artist results so the item moves to the library side (after Navidrome's scan). No push
   notifications (no push service in the app); a dot on *My requests* instead.
9. **Removed:** the direct Lidarr connect form and the Lidarr API key in secure storage (migration
   deletes a stored key).

## 6. Privacy and outbound hosts

New outbound traffic, all of it listed in the README and `docs/fork-plan.md`:

| Host | When | What it sees |
|---|---|---|
| `api.deezer.com` | Discover on (default on) and you search or open an outside artist/album | search text, IP |
| Deezer CDN (`*.dzcdn.net`) | **only with previews on** | which preview, IP |
| `musicbrainz.org` | when you open a request sheet | album barcode |
| your Rondo Requests service | when Requests are set up | your Navidrome user name, your requests |

The phone never contacts Lidarr. Deezer content is shown with Deezer attribution (the existing
`CatalogBrand`).

## 7. Phases (stop for review after each)

| # | Work | Result you can test |
|---|---|---|
| 1 | Deezer source + tests on recorded replies; search albums; catalogue pages and routes back; previews setting | Search shows outside artists and albums; pages open; previews only when enabled |
| 2 | Real `LidarrClient` (Lidarr API v1) + tests with recorded replies | Unit tests only (it isn't wired to the app yet) |
| 3 | Rondo Requests service: auth via Navidrome, SQLite, endpoints, Lidarr poller, Docker image, compose + Caddy example, tests | Running it next to your Lidarr; `curl` checks |
| 4 | App side: discovery, request sheet, My requests, Approvals, settings, migration | End-to-end: request from the phone → Lidarr downloads → appears in the library |
| 5 | Black & Ice pass over the 8 C-* screens plus the 2 new ones (not in the design artifact, built in the same style), README, outbound hosts | Release APK |

## 8. Open questions

1. **Where does your Lidarr run?** Neither Navidrome nor Lidarr runs on this VM, only Caddy. The service has
   to reach Lidarr and Navidrome, so it should run on the same host/network as Lidarr. Can I get SSH or
   Docker access there, or should I hand you the compose file to deploy yourself?
2. **Approval mode default:** do other users' requests go straight to Lidarr (`auto`), or wait for
   your approval (`approve`, my recommendation)?
3. **Request types:** albums and whole artists, or **albums only** for non-admins (a whole artist can be
   hundreds of releases; my recommendation)?
4. **Per-user limit:** a number per week for non-admins (I suggest 10), or none?
5. **Discover default:** `catalogDiscovery` is on by default today (it sends search text to Deezer).
   Keep it on, or off until the user turns it on?
