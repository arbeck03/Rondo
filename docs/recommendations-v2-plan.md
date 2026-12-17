# Rondo recommendations v2: audio embeddings + Octo: system design

Status: **design; app phases P1–P2 implemented (2026-12-16), not committed.** Written as a hand-off for the Claude that works on the
music server (Navidrome + Octo + Lidarr). Part A is that Claude's job; Part B is the app side, done in
the Rondo repo; Part C is the contract between them. Nothing here is implemented yet.

## 1. Goal in one paragraph

Infinite Play and the daily playlists should follow what the user likes **and how the music sounds**,
and, when Octo is connected, also suggest songs **outside the library** that Octo can stream. A small
service on the music server computes a **Discogs-EffNet audio embedding** (plus style and mood
predictions) for every library song and, on request, for outside songs from their 30-second Deezer
previews. Everything personal (history, taste, scoring, playlists) stays on the phone: the server
only knows tracks, never who listens to what.

```
        phone (Rondo)                                   music server
 ┌───────────────────────────┐   daily, ETag   ┌──────────────────────────────┐
 │ taste profile (per user)  │ ◄────────────── │ rondo-embed                  │
 │ candidates: library +     │  library vectors│  · library batch (from disk) │
 │   ListenBrainz / Deezer   │                 │  · /embed for outside songs  │
 │ scoring + session steering│ ──────────────► │    (Deezer 30 s previews)    │
 │ Octo lookups (search3)    │  outside tracks │  · auth = Navidrome login    │
 └─────────────┬─────────────┘                 └───────┬───────────┬──────────┘
               │ stream / search3                      │ read-only │ read-only
               ▼                                       ▼           ▼
            Octo ───────────── saves to /music ──► Navidrome DB  music files
                                                  (Lidarr rescans, unchanged)
```

## 2. What exists today (for context)

- Rondo already has an on-phone recommender (`lib/src/core/recommendations/`, plan in
  `docs/recommendations-plan.md`): taste profile from local plays + ListenBrainz listens + likes,
  skips as a per-song frequency penalty only, co-listening graph, ListenBrainz similar artists,
  diversity picker, Infinite Play, Daily Mix 1–3 / Discover / Rediscover / ListenBrainz picks.
- Its weaknesses: similarity is hand-set rules (same artist, one of 6 genre families, decade);
  favourite artists dominate; only library songs; Infinite Play stops once an Octo song is queued
  (seeds are library IDs); no in-session steering.
- Library: ~5.7k songs, ~141 artists after splitting "A, B" credits. Genre tags are messy, BPM on 3 %,
  recording MBID on ~45 %.
- Octo: a Subsonic endpoint (plugin `octoFiesta`) that streams songs not in the library. Its `search3`
  answers "ok" with **zero results** when asked in bursts (no 429), so the app asks one request at a
  time, 350 ms apart, and retries an empty answer once. Starring a song makes Octo save it to
  `/music/<Artist>/<Album>/NN - Title.ext`; Lidarr then lists it as unmapped and Navidrome scans it.
- The Subsonic `path` Navidrome returns is **not** the real file path. The real path is only in
  Navidrome's database (`media_file.path`).

---

# Part A: server side (`rondo-embed`)

## A1. Rules

- **Read-only** towards Navidrome (its DB and music files), Octo and Lidarr. Never write to their
  databases, configs or `/music`. Never star, download or delete anything.
- Open Navidrome's SQLite read-only (`file:…/navidrome.db?mode=ro`, or a copy). Check the schema of
  the installed version before relying on column names (`media_file.id`, `path`, `title`, `artist`,
  `album`, `duration`, `mbz_recording_id`, `updated_at`, `missing`).
- Secrets (Navidrome admin login, anything else) stay in an env file outside any repo, `chmod 600`.
  Never log request URLs or query strings: Subsonic tokens are in them.
- Run at low priority (`Nice=10`, `CPUQuota=` about half the cores, `IOSchedulingClass=idle` for the
  batch) so Navidrome and Octo streaming never stutter.
- Store nothing per user. Requests are not logged beyond counts and timings.

## A2. Model

- **Essentia + Discogs-EffNet** (MTG): `discogs-effnet-bs64-1.pb` for embeddings (1280-d, from the
  `PartitionedCall:1` output), then on top of those embeddings:
  - `genre_discogs400-discogs-effnet-1.pb`: 400 Discogs styles (keep the top 5 with probabilities);
  - mood/feature heads trained on the same embeddings: danceability, mood aggressive / happy /
    relaxed / sad, voice-instrumental, approachability, engagement (whichever exist for
    discogs-effnet on essentia.upf.edu/models.html).
- Verify file names, input/output node names and the matching Essentia version against
  https://essentia.upf.edu/models.html before coding. Input is 16 kHz mono
  (`MonoLoader(sampleRate=16000, resampleQuality=4)`), then
  `TensorflowPredictEffnetDiscogs(graphFilename=…, output="PartitionedCall:1")`.
- Install with `pip install essentia-tensorflow` in a venv. If the wheel does not support the system
  Python, use a supported Python (e.g. via `uv`) or a container. CPU only; no GPU needed.
- **Licence:** the Essentia models are CC BY-NC-SA 4.0 (non-commercial). Fine for this private server;
  the weights must never be bundled into the Rondo app or its repo.

## A3. What gets embedded, and how

**Same clip rule for everything**, so library songs and Deezer previews are comparable: one 30 s
excerpt. Deezer previews are a ~30 s excerpt chosen by Deezer; for library files take 30 s starting
at 35 % of the duration (songs under 60 s: the whole song).

Per clip:
1. EffNet frame embeddings → **mean-pool** → 1280-d.
2. Heads → top-5 styles, mood scalars (0–1).
3. **Projection**: subtract the library mean, PCA to **128 dims**, L2-normalise. Fit the PCA on the
   library once; save it (`pca-v1.npz`). Outside songs go through the *same* saved projection. Refit
   only on a deliberate version bump (it changes every vector).
4. Store as float16.

**Library batch** (`rondo-embed scan`, systemd timer nightly + after a big import):
- List `media_file` rows not missing; skip ones whose `(id, path, updated_at)` is already embedded.
- Decode straight from disk (ffmpeg or Essentia's loader). ~5.7k songs is a first run of roughly
  half an hour to an hour on a few CPU cores (estimate; measure and report).
- A song whose Navidrome ID changed (file moved) but whose path/MBID/artist+title+duration match an
  old row reuses the old vector instead of decoding again.
- When an outside song appears in the library (Octo saved it), it matches its earlier outside entry by
  recording MBID, or artist + title + duration ±3 s, and the library row reuses that vector.

**Outside songs** (`POST /v1/embed`):
- The phone sends what it knows: `deezerId`, `isrc`, `recordingMbid`, `artist`, `title`,
  `durationSec`, and its own `key` (see C2).
- Find the Deezer track: by `deezerId`, else Deezer search `artist:"…" track:"…"`, pick the
  closest by duration (±5 s) and normalised title. Fetch `/track/{id}` for a **fresh** `preview` URL
  (preview URLs are signed and expire; never cache the URL, only the vector).
- Respect Deezer's public API limit (~50 requests / 5 s per IP): one shared token bucket, queue the
  rest.
- No preview found → answer `status: "unavailable"` for that track, cache the miss for 7 days.
- Do **not** stream from Octo to get audio unless you have checked that streaming an outside song
  does not make Octo save it into `/music`.

## A4. Storage

SQLite `embeddings.db` in the service's data dir, e.g.:

```
tracks(key TEXT PRIMARY KEY,         -- "nd:<navidrome id>" or the phone's outside key
       source TEXT,                  -- library | deezer
       navidrome_id TEXT, path TEXT, updated_at TEXT,
       recording_mbid TEXT, isrc TEXT, deezer_id INTEGER,
       artist_norm TEXT, title_norm TEXT, duration_sec REAL,
       model TEXT,                   -- e.g. "effnet-discogs-1/pca128-v1"
       vector BLOB,                  -- 128 × float16, little-endian
       styles TEXT, moods TEXT,      -- JSON
       status TEXT, embedded_at TEXT)
```

Everything here can be recomputed, so no backup is needed.

## A5. HTTP API

Base path `/rondo-embed/` behind the server's existing HTTPS reverse proxy (same host as Navidrome is
fine). JSON, gzip.

**Auth:** every request carries the same Subsonic credentials Rondo already sends to Navidrome
(`u`, `t`, `s`; token = md5(password + salt)) as headers `X-Subsonic-User`, `X-Subsonic-Token`,
`X-Subsonic-Salt`, not in the query string. The service checks them with Navidrome `ping.view` and caches a
success for 10 minutes per (user, token, salt). So every Navidrome user can use it and no new secret
reaches phones.

| Endpoint | Purpose |
|---|---|
| `GET /v1/health` | `{ok, model, librarySongs, embedded, queue}`; no auth. |
| `GET /v1/library/manifest` | `{model, dims, count, updatedAt, etag}`. |
| `GET /v1/library/vectors` | The whole library in one response, `ETag` / `If-None-Match` → 304. Body: `{model, dims, items: [{id, mbid?, v, styles, moods}]}` where `id` = Navidrome song ID and `v` = base64 of 128 float16 LE. ~2 MB gzipped for 5.7k songs. |
| `POST /v1/embed` | Body `{tracks: [{key, deezerId?, isrc?, recordingMbid?, artist, title, durationSec?}]}` (≤ 50). Answers at once with `{model, items: [{key, status, v?, styles?, moods?}]}`; `status` = `ok` / `pending` / `unavailable`. Pending ones are queued; the phone asks again later. |
| `POST /v1/vectors` | Body `{keys: [...]}` (≤ 500): cached vectors only, never queues work. |

Optional later: `GET /v1/neighbors?id=…&k=50` (nearest library songs), only if the phone turns out
too slow, which it should not be (5.7k × 128 dot products).

## A6. Done when (server)

1. `health` shows ≥ 95 % of library songs embedded; failures listed with a reason.
2. Sanity report: for 10 well-known songs of different styles in the library, the 10 nearest
   neighbours (cosine) and their top styles, written to a text file for the owner to read.
3. `/embed` for 20 outside songs: median time to `ok` and share `unavailable`.
4. Measured: batch duration, CPU and RAM while running, and that Navidrome streaming stayed smooth.
5. systemd unit + timer, env file outside the repo, reverse-proxy route, all documented in the
   service's README (no hostnames or secrets in any git repo).

---

# Part B: app side (Rondo, in this repo)

## B1. One key per track

Plays, skips, likes and taste are keyed by a **track key**, not by a library ID:
`<first credited artist>|<title>`, both reduced with `nameKey` / `titleKey` (case, accents,
punctuation, Cyrillic look-alikes folded; "(Remastered …)", "(Live)" and the like dropped), e.g.
`rammstein|sonne`. A recording MBID is only used to *find* the library song (it is missing on half
the files and on many listens, so it cannot be the key itself). The library index maps key ↔
Navidrome IDs. So plays of Octo songs count toward taste, a song keeps its history when it is added
to the library, two copies of a song (album + compilation) share one history and are never queued
twice, and Infinite Play can start from an Octo song (the guard at `infinite_play_provider.dart:82`
is gone).

## B2. Three stages

**1. Candidates.** Each a `Candidate` (key, library item or outside metadata, source tags), merged by
key, the library copy winning.
- Library: co-listening, same artist, ListenBrainz similar artists, Navidrome similar songs, and
  **nearest neighbours by embedding** of the seeds.
- Outside (only when Octo is connected and online): top recordings of similar artists
  (`topRecordingsForArtist`), ListenBrainz similar recordings of the seeds, ListenBrainz
  recommendations for the user, the Daily Jams / Weekly Exploration songs not in the library
  (dropped today), Deezer related artists' top tracks. Refreshed once a day and cached, so a
  top-up makes no catalogue calls; their vectors are fetched with `/v1/embed` in the background.

**2. Scoring.** One formula for library and outside songs:

```
fit    = max over seeds i of  w_i × sim(seed_i, c)        w = 1, .75, .55, .4, .3 (newest first)
sim    = 0.35·audio + 0.25·colisten + 0.20·lbSimilar + 0.10·sameArtist + 0.10·styleOverlap
         audio = cosine of embeddings rescaled to 0–1; a missing vector drops the term and
         re-weights the rest
score  = fit^1.5 × taste(c) × popularity(c) × frequency(c) × session(c)
```

- `taste`: as today, plus closeness to the user's **taste centroids** (k-means, k = 3–5, over the
  embeddings of the songs they play, weighted by recency). Outside songs have no plays, so for them
  taste = artist affinity through similar artists + centroid closeness.
- `popularity`: a mild prior from ListenBrainz listen counts so obscure junk does not win (outside only).
- `frequency`: unchanged (cooldown after a play; skips only make that song rarer).
- `session`: in-session steering. Skipping a suggestion lowers that artist and, if it happens again,
  the region of sound around it, until the session ends; playing one to the end raises its neighbours.
  Nothing of this is stored, which fits "skips are not dislikes".
- The weights above are starting points, tuned with the replay test (B4).

**3. Assembly.** The existing `pickDiverse` (per-artist caps, no long runs, new-song share) plus a
**share of outside songs**, a setting: Off / Some (~15 %) / More (~35 %). Never two outside songs in
a row; an artist skipped this session gets no outside songs.

## B3. Octo and the daily playlists

- **Octo lookups:** only the outside songs actually picked (5–8 per top-up) are resolved, through the
  existing `OctoResolver` (one request at a time, 350 ms apart, one retry), **before** they are added
  to the queue. The top-up already starts with 2 songs left, so 2–4 s is not noticed. An unresolved
  song is replaced by the next candidate; the queue never holds placeholders.
- **Daily Mixes:** grouped by taste centroid (sound) instead of genre family, with the same outside
  share. **New for you:** a new daily playlist of outside songs only. **Discover** stays for never
  played library songs and now scores them by sound too. Octo IDs for the daily playlists are
  resolved in the background when they are built, capped per day.
- Outside songs keep the "not in library" badge and the existing actions (add to library, playlist,
  download, server download).

## B4. Measuring "better"

Replay test on the user's ListenBrainz history: hide the last 14 days, build Infinite Play top-ups
from the listens before each hidden session, and count how many of the songs actually played next
the old and the new recommender would have suggested (hit rate at 20, plus artist hit rate). It runs
as a smoke test like the existing `recommendations_smoke_test.dart`. Every phase must not lower it;
the audio term is kept only if it raises it.

## B5. Offline and failure

- Library vectors are cached in a file per server; Infinite Play works offline with them.
- Service down, or a song without a vector: the audio and style terms drop out and scoring falls back
  to today's signals. Octo not connected: no outside candidates, nothing else changes.

---

# Part C: contract

## C1. Versioning

`model` (e.g. `effnet-discogs-1/pca128-v1`) is in every answer. A change of `model` means every
vector changed: the phone drops its cache and fetches the library again. Vectors of different models
are never compared.

## C2. Keys

- Library songs: the Navidrome song ID (`id` in `/library/vectors`). The server stores them as
  `nd:<id>`.
- Outside songs: the phone's track key (B1), opaque to the server. The server matches outside entries
  to library rows itself only to reuse vectors (A3), approximately, which is fine.

## C3. Limits

`/embed` ≤ 50 tracks per call, the phone sends at most one call every 10 s and polls pending ones no
sooner than 30 s later; `/vectors` ≤ 500 keys. `429` with `Retry-After` when the queue is full.

---

# Phases

| # | Who | What |
|---|---|---|
| S1 | server | Model install, library batch, `embeddings.db`, sanity report (A6.1–2). |
| S2 | server | HTTP API with Navidrome auth, reverse proxy, systemd (A5, A6.5). |
| S3 | server | `/embed` for outside songs via Deezer previews (A6.3–4). |
| P1 | app | Track keys (B1) and the replay test (B4) on today's recommender: the baseline. |
| P2 | app | Scoring v2 + session steering, library only, measured against the baseline. |
| P3 | app | Library vectors: audio + style terms, taste centroids, sound-grouped Daily Mixes. |
| P4 | app | Outside candidates, `/embed`, Octo lookups in Infinite Play, outside-share setting. |
| P5 | app | New for you, daily playlist Octo lookups, changelog, release build. |

S1–S3 and P1–P2 can run at the same time; P3 needs S2, P4 needs S3.

# Open questions (defaults assumed until answered)

| # | Question | Default |
|---|---|---|
| Q1 | What bothers you most today: repetitive, songs that don't fit, or always the same favourites? | All three; the replay test decides weights. |
| Q2 | Default share of outside songs? | Some (~15 %). |
| Q3 | Where do outside songs appear? | Infinite Play, Daily Mixes and "New for you". |
| Q4 | May the replay test read your public ListenBrainz listens by username? | Yes, read-only. |
| Q5 | Which host runs `rondo-embed`, and under which path? | The Navidrome host, `/rondo-embed/`. |

# Progress

## P1 + P2 (2026-12-16, uncommitted on `fork/1-android-hygiene`)

| Piece | Where |
|---|---|
| Track keys, style words (`genreTokens`, `tokenCosine`) | `core/recommendations/song_traits.dart` |
| Key ↔ ID, outside-song stand-ins, artist/song style | `library_index.dart` (`keyOf`, `idsOfKey`, `keyForListen`, `itemForKey`, `styleOf`) |
| Taste profile per key; outside plays count for artist and family; recent-rotation per artist | `taste_profile.dart` |
| Co-listening graph per key (links library and outside songs) | `listening_graph.dart` |
| `ScoringModel.v1` (old, kept as baseline) and `v2` (default); `SimilarityWeights`; `rank()` / `pickNext()` | `recommender.dart` |
| Session steering (skip → artist ×0.5 per skip, min 0.15; 2+ skips in a family → family down; suggestions played through → artist up to ×1.3); never stored | `session_feedback.dart`, fed by `skip_recorder_provider.dart` (`SkipDetector.track` reports listened and skipped, Octo songs included; only library skips are stored) |
| Infinite Play: seeds = last 5 queued songs not skipped this session; server similar songs for 2 seeds; no second copy of a queued song; Octo songs no longer stop it | `infinite_play_provider.dart` |
| Replay test | `core/recommendations/replay.dart`; real data: `test/smoke/recommendations_replay_smoke_test.dart` (needs `RONDO_LB_USER`; `RONDO_REPLAY_TUNE=1` also tries weight presets) |

v2 in short: similarity = weighted mean of same artist 0.25, co-listening 0.25, ListenBrainz similar
artists 0.15, genre-word cosine (at least 0.6 for the same family) 0.25, decade 0.05; the server's
similar songs add up to 0.15 of the fit. Taste flattens song and artist weights (square root),
counts artists ListenBrainz calls similar to favourites, and adds closeness to the user's overall
genre words. An artist heard a lot in the last ~36 h is scaled down to at most half.

Not measured yet: the replay needs the user's ListenBrainz user name. Real-library smoke check
(7,437 songs): Infinite Play stays in style, ~200 ms per top-up on the VM.
