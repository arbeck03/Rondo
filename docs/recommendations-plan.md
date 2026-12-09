# Rondo: recommendations for Infinite Play and daily playlists: plan of work

Status: **approved, in progress (2026-12-09).** User: "implement everything", working alone ~5 h,
so all phases run back to back without review stops.

## 0. Decisions (2026-12-09)

| Q | Decision |
|---|---|
| Q4 skips | **Not a dislike.** A skipped song must simply **come up less often** (a frequency penalty on that song that fades with time). Skips never lower artist or genre taste, and do not steer the session. |
| Q1–Q3, Q5–Q8 | Suggested defaults: 3 Daily Mixes + Discover + Rediscover, replace genre mixes, 30 % new, ListenBrainz picks yes, no time of day, names as listed, one profile per server + user. |
| Q9 | No stops; implement all phases, then build an APK. |

## 1. Goal

Infinite Play and the daily playlists should follow **what you actually like**, not only "similar to
this song" or "random songs of a genre". Everything runs **on the phone**: no new server, and nothing
leaves the phone apart from ListenBrainz/Navidrome calls Rondo already makes (plus §5.3's
ListenBrainz similarity lookups, which send artist/recording ids only).

Not a goal: suggesting music that is **not** in the library. That belongs to the catalogue/Lidarr
feature; §8 notes how the two could meet later.

## 2. Verified on the real setup (2026-12-09)

Read-only checks against the owner's Navidrome and the public ListenBrainz API.

| Check | Result |
|---|---|
| Library size | **5,699 songs, 56 artists**, 162 genres. |
| Navidrome similar songs (`getSimilarSongs`, `getSimilarSongs2`) | Work: 30 results for every test song (Last.fm agent is on). |
| Navidrome similar artists **inside the library** | Few: Rammstein → **4**. With 56 artists the "similar artist" graph is thin; mood, genre and the user's own history matter more. |
| Navidrome play counts | Only **17 of 500** sampled songs have `playCount`/`played`. Server history is too sparse to rely on; ListenBrainz listens and Rondo's own history are the main source. |
| Likes / ratings | 3 starred songs, 0 starred albums/artists, 0 ratings in the sample. **Likes cannot be the main signal.** |
| Tags | genre 89 %, year ~100 %, recording MBID **45 %**, artist MBID **0 %** in `artists[]`, BPM 3 %, ReplayGain 24 %. Genres are messy (`Hip Hop` / `Hip-Hop`, `Metal` / `Heavy Metal`). |
| ListenBrainz listens | Downloadable 1000 per request (done for Stats in 6e0ba70); ListenBrainz maps most listens to MusicBrainz artists itself, so **artist MBIDs come from ListenBrainz** even though the files lack them. |
| ListenBrainz similar artists (`labs.api.listenbrainz.org/similar-artists`) | Works, public, by artist MBID. |
| ListenBrainz LB Radio (`/1/lb-radio/artist/{mbid}`) | Works (200). |
| ListenBrainz "created for you" playlists (`/1/user/{u}/playlists/createdfor`) | Works: **Daily Jams**, **Weekly Jams**, **Weekly Exploration** per user. |
| ListenBrainz collaborative-filtering recordings (`/1/cf/recommendation/user/{u}/recording`) | Works (200). |

## 3. What exists in the code

| Piece | State |
|---|---|
| `infinite_play_provider.dart` | When ≤ 2 songs are left, takes 3 seeds from the queue tail + 2 from the queue, calls `getInstantMix` (= Navidrome `getSimilarSongs`) for each, shuffles, drops songs already queued, adds 20. No taste, no skip handling. Setting `infinite_playback` (on by default). |
| `todays_playlists_provider.dart` + `genre_playlists.dart` | Daily mixes: genres ranked by plays, each mix = random songs of that genre. Stored per day in the generated-playlist database; debug buttons "Forget" / "Rebuild". |
| `play_history_database.dart` | Local plays (`SongPlays`: song, time, source) and song snapshots (`PlayedSongs`). Filled by `PlayHistoryScrobbler`. **No skips.** |
| `listen_tracker.dart` | Decides when a play counts (ListenBrainz rule). Knows when a song ends early, but throws that away. |
| `listening_time_provider.dart` | Downloads ListenBrainz listens per app run (Stats). |
| `on_repeat_provider.dart`, smart playlists (`core/smart_playlists`) | On Repeat card; rule-based smart playlists. Untouched by this plan, but reuse their song catalogue code. |

## 4. Signals

| Signal | Source | Meaning |
|---|---|---|
| **Play** (counted listen) | local history + ListenBrainz listens | + taste for song and artist |
| **Played to the end** | listen tracker (new: keep the fraction played) | stronger + |
| **Skip** < 30 s | listen tracker (new) | strong − for the song, mild − for the artist |
| **Skip** 30 s – half | listen tracker (new) | mild − for the song |
| **Like** (star) | Navidrome | strong + (rare today, but cheap to use) |
| **Replay** (same song again within a day) | history | + |
| **Recency** | timestamps | recent behaviour counts more: half-life about **60 days** |
| **Time of day / weekday** | timestamps | optional, for "morning" vs "evening" moods (§9 Q6) |

Skips are recorded **only for songs Rondo chose** (Infinite Play, daily mixes) and for songs in a
queue the user started, not when the user taps "next" to jump to something they picked
themselves from search. That keeps "I just wanted that other song" from counting as dislike.

## 5. Design

### 5.1 Taste profile (on the phone, rebuilt on app start and after each play)

- Per **song**: score from the signals in §4 with time decay.
- Per **artist**: sum of its songs' scores, damped so one song on repeat doesn't crown an artist.
- Per **genre family**: genres folded with the existing `normalizeCatalogName` plus a small family map
  (rock / metal / hip-hop / electronic / pop / other), the same families `genre_art.dart` already uses.
- Per **era**: decade of release.
- Stored in a new `TasteProfile` table in the existing SQLite database; rebuilding takes milliseconds
  for 5.7k songs.

### 5.2 Song features (cached, refreshed weekly)

For every library song: artist, genre family, decade, length, BPM if tagged, MusicBrainz recording id
if tagged, and the **artist MBID taken from ListenBrainz's mapping** of the user's listens
(by artist name). One full library pass ≈ 6 `search3` pages.

### 5.3 Similarity between songs

1. **Navidrome similar songs** (Last.fm): what Infinite Play already uses.
2. **ListenBrainz similar artists**: by artist MBID, filtered to the 56 library artists, cached 30 days.
3. **Same genre family and decade.**
4. **Co-listening in your own history**: songs you played in the same session (gap < 30 min)
   are similar *for you*. Free and personal; probably the best signal with a small library.

Combined into one score `sim(a, b)` in 0–1 with fixed weights, tuned by hand on the owner's data.

### 5.4 Scoring a candidate

```
score = sim(seed, song)            how well it fits what is playing / the mix's theme
      × taste(song)                how much you like it or its artist (unknown songs get a neutral prior)
      × freshness(song)            0 if played in the last N hours, rising back over ~3 days
      × (1 − skipPenalty(song))
```
Then pick with weighted randomness (not always the top), so two runs differ.

**Diversity rules** when building a list: at most 2 songs in a row by one artist, at most 25 % of a
list by one artist, a target share of **new** songs (never played, or not in 6 months), §9 Q3.

### 5.5 Infinite Play

- Seeds: the **last 3–5 played songs**, newest weighted most, instead of fixed tail/queue picks.
- Candidates: union of §5.3 sources for the seeds, minus everything queued or played in this session.
- Score with §5.4, add 20 (as today), keep the "Infinite Play" divider in the queue.
- **Session steering**: a skip of a suggested song lowers that artist (and, if it repeats, that genre
  family) for the rest of the session; playing a suggestion to the end raises its neighbours.
- Works **offline** using downloaded songs and the cached profile and similarity (no Navidrome or
  ListenBrainz calls).

### 5.6 Daily playlists (replace the genre mixes)

Built once a day on first open (same storage and "Forget/Rebuild" debug buttons as today):

| Playlist | What | Size |
|---|---|---|
| **Daily Mix 1…N** | Your listening clustered into N taste groups (by genre family, era and co-listening). Each mix: ~60 % favourites of that group, ~40 % close songs you play less. | 25–30 songs |
| **Discover** | Songs **in your library you've never played** that score highest on taste. Changes daily. | 20 |
| **Rediscover** | Songs you played a lot **more than 3 months ago** and not since. | 20 |
| **ListenBrainz picks** (optional) | ListenBrainz's Daily Jams / Weekly Exploration, **matched to the library**; songs not in the library dropped (or listed as "not in library" for Lidarr, later). | what matches |

Cover art: the existing abstract genre covers for Daily Mixes; new motifs for Discover / Rediscover.

### 5.7 Cold start

With little history (new user, or ListenBrainz not connected): fall back to today's behaviour
(Navidrome similar songs, genre mixes) and mix in the user's starred songs. The profile takes over
gradually after ~50 plays.

## 6. Phases (stop for review after each)

1. **Signals**: record skips and fraction played in the listen tracker; new `SongSkips` table;
   unit tests. Invisible to the user.
2. **Taste profile + song features**: tables, rebuild logic, a **debug page** listing top artists,
   genres and most-skipped songs, so the owner can sanity-check it against their own feel.
3. **Infinite Play v2**: §5.5 with session steering and offline; setting to switch back to the old
   behaviour while testing.
4. **Daily playlists v2**: §5.6 without ListenBrainz picks.
5. **ListenBrainz sources**: similar artists (§5.3.2) and "created for you" playlists matched to the library.

Each phase: tests (scoring is pure Dart and easy to unit-test with invented histories), APK build, short changelog entry.

## 7. Risks

| Risk | Mitigation |
|---|---|
| 56 artists: recommendations may feel repetitive | Diversity caps, freshness, Rediscover; songs not in the library → later Lidarr link (§8). |
| Messy genres split taste | Genre families (§5.1) instead of raw genres. |
| ListenBrainz not connected | Local history only; cold-start fallback (§5.7). |
| Skips misread (user skipping to a known song) | Count skips only for songs Rondo chose or in a queue the user started (§4). |
| Battery / data | Everything cached; one library pass per week; ListenBrainz similarity cached 30 days. |

## 8. Later, not in this plan

- "Not in your library" suggestions from ListenBrainz → one tap to add via Lidarr.
- Audio analysis (tempo, energy) on the server for mood-based mixes: needs a server-side tool and is heavy.
- Thumbs up/down buttons in the player.

## 9. Questions for the user

| # | Question | Suggested default |
|---|---|---|
| Q1 | How many **Daily Mixes**? | **3** (plus Discover and Rediscover) |
| Q2 | Should old **genre mixes** go, or stay next to the new mixes? | **Replace** them |
| Q3 | How adventurous: share of new / rarely played songs in Infinite Play and Daily Mixes? | **30 %** (Discover is 100 % new anyway) |
| Q4 | Count **skips** as dislikes at all? | **Yes**, under the rules in §4 |
| Q5 | Include **ListenBrainz's own playlists** (Daily Jams, Weekly Exploration) matched to your library? | **Yes**, phase 5 |
| Q6 | Use **time of day** (e.g. calmer songs in the evening if that's your habit)? | **No** for now |
| Q7 | Names: "Daily Mix 1–3", "Discover", "Rediscover", or your own? | as listed |
| Q8 | Rondo has other Navidrome users. Should each user get their **own** profile? | **Yes** (profile keyed by server + user, like play history) |
| Q9 | Review stop after each phase, or run phases back to back like the catalogue plan? | **Stop after phases 2 and 3**, then run 4–5 straight |

## 10. Done (2026-12-09)

All phases implemented in one go (commits 9f011dd, 4e258eb and the 1.1.0 release commit).

| Piece | Where |
|---|---|
| Skip detection (left before it counted as a listen, same queue, not near the end) | `core/recommendations/skip_detector.dart`, `SongSkips` table created on first use (`data/storages/song_skips_database.dart`), recorded by `skip_recorder_provider.dart` |
| Library index: split "A, B" credits when A exists alone, fold Latin look-alikes in Cyrillic names, match ListenBrainz listens by recording MBID or artist + title | `core/recommendations/library_index.dart`, `song_traits.dart` |
| Taste profile (60-day half-life, likes +2, skips only as a per-song frequency penalty with a 30-day half-life) | `taste_profile.dart` |
| Co-listening graph, ListenBrainz similar artists (labs API, cached 30 days) | `listening_graph.dart`, `recommendations_provider.dart` |
| Scoring, Infinite Play, daily mixes, diversity picker | `recommender.dart` |
| Library song list cached in a file per server + library, refreshed daily (works offline) | `librarySongsProvider` |
| Infinite Play v2 with offline support and fallback to server mixes | `infinite_play_provider.dart` |
| Daily playlists (`rondo:daily:<slug>:<ms>` ids, songs stored with the playlist) and ListenBrainz picks | `todays_playlists_provider.dart`, `listenbrainz_picks.dart` |
| Setting "Learn from my listening" + Your taste page | Settings › Player |

Checked on the owner's library (5,701 songs; 141 artists after splitting credits) with invented
plays, because the owner's ListenBrainz history is only on the phone: Infinite Play stays in the
seed's style, caps hold, one top-up takes ~60 ms and all daily mixes ~40 ms on the VM.
`RONDO_SMOKE=1 RONDO_TEST_SERVER_ENV=… flutter test test/smoke/recommendations_smoke_test.dart`
repeats the check.

Not done / later: thumbs up/down, time of day, suggestions outside the library.
