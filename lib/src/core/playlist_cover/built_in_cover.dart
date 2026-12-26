import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/recommendations/mix_maker.dart';
import 'package:jplayer/src/domain/models/ephemeral_playlist/ephemeral_playlist_id.dart';

/// The covers of the playlists Rondo makes itself: an open ring with a dot in
/// its gap, and a sign in the middle. Board `CoversFinal`; [evening], [steady]
/// and [neverPlayed] from `PhoneHold` and `CoverMenu`, [daytime] after them.
///
/// The app shows them as the pictures at [asset], so that notifications and
/// casting can too; those are this painting at 1024 px, rendered by
/// `test/core/playlist_cover/built_in_cover_test.dart`.
enum BuiltInCover {
  likedSongs(
    asset: Images.builtInLiked,
    ground: Color(0xFF3D0F2C),
    ring: Color(0xFFFF8258),
    sign: Color(0xFFFFE6D8),
    path:
        'M100 81.2L98.4 78.3L95.8 75L93.4 72.9L90.8 71.3L87.7 70L84.3 69.4'
        'L79 69.6L75.6 70.5L72.3 72.1L69.3 74.2L66.9 76.7L64.1 81.5L63 84.9'
        'L62.7 88.3L63 92L64 95.6L65.7 99.1L68 102.5L73.6 108.8L87.9 121.3'
        'L92.9 126.2L96.3 130.5L98.1 133.7L98.9 136.4L99.9 137L101 136.5'
        'L101.9 133.7L103.1 131.4L107.1 126.2L112.1 121.3L126.4 108.8'
        'L132 102.5L134.3 99.1L136 95.6L137 92L137.3 88.5L136.5 83L135.1 79.7'
        'L133.1 76.7L130.7 74.2L127.7 72.1L124.4 70.5L121 69.6L115.7 69.4'
        'L112.3 70L109.2 71.3L106.6 72.9L104.2 75L101.6 78.3Z',
  ),
  onRepeat(
    asset: Images.builtInOnRepeat,
    ground: Color(0xFFEE6535),
    ring: Color(0xFF123C46),
    sign: Color(0xFFFFF1DE),
    path:
        'M131.6 109.9L132.4 109.1L141.9 87.7L142 86.7L141.7 86L140.1 85.3'
        'L131 87.3L128.1 81.7L125.1 77.7L121.5 74.3L117.5 71.4L113 69.1'
        'L108.3 67.5L103.4 66.6L98.5 66.5L91.9 67.5L85.7 69.7L80 73.1'
        'L74.9 77.7L71.9 81.7L69.6 85.8L68.6 88.3L68.6 90L67.6 90.9L58 113.1'
        'L58.5 114.2L59.7 114.7L69 112.7L71.9 118.3L74.9 122.3L78.5 125.7'
        'L82.5 128.6L87 130.9L91.7 132.5L96.6 133.4L101.5 133.5L106.5 132.9'
        'L111.3 131.6L115.8 129.6L120.2 126.8L124.9 122.5L128 118.5L131 112.7'
        'ZM77.6 92.7L82 85.4L85.2 82.1L88 80.1L92.1 78.2L96.6 77L100 76.8'
        'L103.4 77L107.9 78.2L112 80.1L114.8 82.1L117.3 84.5L119.4 87.2'
        'L120.7 89.5L112.7 91.2L111.9 92L111.8 93.3L125.1 105.6L123.5 106.3'
        'L122.4 107.3L119.4 112.8L116.5 116.3L113.9 118.6L110 121L105.7 122.5'
        'L101.1 123.2L96.6 123L92.1 121.8L88 119.9L84.3 117.1L81.3 113.7'
        'L79.3 110.5L87.1 108.9L88 108.3L88.3 107.4L87.7 106L74.9 94.4'
        'L76.5 93.7Z',
  ),
  dailyMix1(
    asset: Images.builtInDaily1,
    ground: Color(0xFF0F504B),
    ring: Color(0xFFF6A85C),
    sign: Color(0xFFFFF3E0),
    path:
        'M99.8 133.5L99.8 84.2L86.8 84.2L86.8 74.1L92.7 73.5L97.1 72.2'
        'L100.8 69.8L103.5 66.5L113.2 66.5L113.2 133.5Z',
  ),
  dailyMix2(
    asset: Images.builtInDaily2,
    ground: Color(0xFFF7C72E),
    ring: Color(0xFFD6351D),
    sign: Color(0xFF1B1713),
    path:
        'M76.7 133.5L76.7 122.5L103.7 99.8L106.4 96.8L108.3 94L109.6 91.1'
        'L110 88.5L109.6 85L107.9 81.9L105.1 79.9L101.8 79.1L97.5 79.2'
        'L94.1 80.4L91.4 82.9L90 86.1L77 86.1L77.6 82L79.3 77.4L82.1 73.7'
        'L85.6 70.8L89.6 68.6L94.1 67.2L99.8 66.5L104.8 66.7L109.5 67.8'
        'L113.8 69.6L116.8 71.7L119.3 74.2L121.2 77.1L122.3 79.7L123 82.5'
        'L123.3 86.6L123.1 90.2L122.1 94.4L119.6 99.7L115.5 105.2L110.2 110.2'
        'L96.7 121.2L123.2 121.2L123.2 133.5Z',
  ),
  dailyMix3(
    asset: Images.builtInDaily3,
    ground: Color(0xFF5B2B70),
    ring: Color(0xFFFF9CC4),
    sign: Color(0xFFFFFFFF),
    path:
        'M100.7 133.5L95.3 133.2L90.2 132L86.1 130.4L82.5 128.1L79.3 125.1'
        'L76.8 121.4L75.4 117.8L74.6 113.7L87.8 113.7L89 116.4L91.4 118.8'
        'L94.5 120.3L98.8 121.1L102.8 121.1L106.4 120.4L109.2 119L111 117'
        'L111.9 114.2L111.7 111L110.6 108.6L108.9 106.9L106.8 105.9'
        'L103.9 105.4L93.9 105.2L93.9 93.9L102.7 93.6L105.5 92.7L107.5 91.2'
        'L109 89L109.5 86.2L109 83L107.4 80.8L105.6 79.7L103.5 79L100.5 78.7'
        'L97.5 78.9L94.4 79.8L92.2 81.1L90.4 83.1L89.5 85.4L76.6 85.4'
        'L77.3 81.5L78.9 77.4L80.8 74.6L83.7 71.7L87.1 69.5L90.9 67.9'
        'L95.7 66.8L100.8 66.5L107.6 67.1L113.2 68.9L117.9 71.9L120.9 75.9'
        'L122 78.4L122.7 81.9L122.8 85.2L122.2 88.4L121.3 91L119.6 93.7'
        'L117.4 95.9L114.8 97.6L119 99.6L122.5 103.1L124.6 107.5L125.4 113.2'
        'L125 117.8L123.9 121.7L122 125L119.1 128.1L115.5 130.4L111.6 132'
        'L106.5 133.1Z',
  ),
  discover(
    asset: Images.builtInDiscover,
    ground: Color(0xFF2F4FD6),
    ring: Color(0xFFFFB1CB),
    sign: Color(0xFFFFFFFF),
    path:
        'M87.6 89.5L86.8 90.5L74.5 130L74.7 131.4L75.8 132.2L77.1 132'
        'L112.9 110L125.5 70L125.4 68.7L124.2 67.8L122.9 68ZM106 100.6'
        'L105.3 102.8L103.8 104.7L101.7 105.8L99.4 106L97.2 105.3L95.3 103.8'
        'L94.2 101.7L94 99.4L94.7 97.2L96.2 95.3L98.3 94.2L100.6 94'
        'L102.8 94.7L104.7 96.2L105.8 98.3Z',
  ),
  rediscover(
    asset: Images.builtInRediscover,
    ground: Color(0xFFEADDC4),
    ring: Color(0xFFC5452C),
    sign: Color(0xFF2A2A34),
    path:
        'M95.7 86L95.7 102.6L96.2 104.7L97.7 106.2L108.9 113.1L110.9 113.8'
        'L113 113.4L114.6 112.1L115.4 110.1L115.4 108.5L113.8 106L104.3 100.2'
        'L104.3 86.2L103.8 84.2L102.4 82.7L100.8 82L99.2 82L97.5 82.8'
        'L92.7 76.6L95.5 75.9L101 75.5L106.4 76.4L109 77.2L113.9 79.8'
        'L116.1 81.5L118.1 83.4L121.3 87.9L122.5 90.4L124.1 95.7L124.5 101.2'
        'L124.2 103.9L122.7 109.2L121.5 111.7L118.4 116.2L116.4 118.2'
        'L111.9 121.4L109.5 122.6L104.2 124.1L101.4 124.5L98.7 124.5'
        'L93.2 123.5L88.1 121.4L85.8 120L81.7 116.3L78.5 111.8L77.3 109.3'
        'L76.4 106.7L75.5 101.2L75.8 93.6L74.3 91.3L72.2 90.3L70.4 90.3'
        'L68.7 90.9L67.3 92.2L66.6 93.9L66.1 102L67.4 109.5L70.1 116.1'
        'L74.5 122.4L80.1 127.5L83.8 129.8L90.9 132.7L97.9 133.9L102.2 133.9'
        'L109.8 132.5L116.3 129.8L122.6 125.4L125.6 122.3L130 116L132.8 108.9'
        'L133.9 101.9L133.5 94.2L132.5 90L129.7 83.5L127.3 79.8L122.5 74.6'
        'L116.2 70.2L109.2 67.3L101.6 66.1L94 66.6L86.5 68.8L79.7 60'
        'L78.6 59.5L77.5 59.8L76.8 60.7L69.5 84.9L69.7 86.4L71.2 87.1Z',
  ),
  listenBrainz(
    asset: Images.builtInListenbrainz,
    ground: Color(0xFF14234F),
    ring: Color(0xFFF2C462),
    sign: Color(0xFFFBEFD0),
    path:
        'M138 97.4L129.9 96.5L122.9 94.5L117 91.6L112.2 87.8L108.4 83'
        'L106.3 79.2L104.7 74.9L103.5 70.1L102.4 61.2L101.3 59.9L99.9 59.6'
        'L98.3 60.2L97.5 61.5L96.5 70.1L95.3 74.9L93.7 79.2L91.6 83L87.8 87.8'
        'L83 91.6L79.2 93.7L74.9 95.3L70.1 96.5L61.2 97.6L59.9 98.7'
        'L59.6 100.1L60.2 101.7L61.5 102.5L70.1 103.5L74.9 104.7L79.2 106.3'
        'L83 108.4L87.8 112.2L91.6 117L93.7 120.8L95.3 125.1L96.5 129.9'
        'L97.6 138.8L98.7 140.1L100.1 140.4L101.7 139.8L102.5 138.5'
        'L103.5 129.9L105.5 122.9L107.3 118.9L110.8 113.7L113.7 110.8'
        'L117 108.4L122.9 105.5L129.9 103.5L139.2 102.2L140.2 101.1'
        'L140.3 99.4L139.4 97.9Z',
  ),

  /// A mix for this time of day, before the evening.
  daytime(
    asset: Images.builtInDaytime,
    ground: Color(0xFFEE6535),
    ring: Color(0xFF123C46),
    sign: Color(0xFFFFF1DE),
    path:
        'M118.5 100.0L118.3 102.4L117.9 104.8L117.1 107.1L116.0 109.2'
        'L114.7 111.3L113.1 113.1L111.3 114.7L109.2 116.0L107.1 117.1'
        'L104.8 117.9L102.4 118.3L100.0 118.5L97.6 118.3L95.2 117.9'
        'L92.9 117.1L90.8 116.0L88.7 114.7L86.9 113.1L85.3 111.3L84.0 109.2'
        'L82.9 107.1L82.1 104.8L81.7 102.4L81.5 100.0L81.7 97.6L82.1 95.2'
        'L82.9 92.9L84.0 90.8L85.3 88.7L86.9 86.9L88.7 85.3L90.7 84.0'
        'L92.9 82.9L95.2 82.1L97.6 81.7L100.0 81.5L102.4 81.7L104.8 82.1'
        'L107.1 82.9L109.2 84.0L111.3 85.3L113.1 86.9L114.7 88.7L116.0 90.7'
        'L117.1 92.9L117.9 95.2L118.3 97.6ZM137.0 95.8L138.6 96.1'
        'L140.0 97.0L140.9 98.4L141.2 100.0L140.9 101.6L140.0 103.0'
        'L138.6 103.9L137.0 104.2L129.0 104.2L127.4 103.9L126.0 103.0'
        'L125.1 101.6L124.8 100.0L125.1 98.4L126.0 97.0L127.4 96.1'
        'L129.0 95.8ZM129.1 123.2L130.0 124.6L130.4 126.2L130.0 127.8'
        'L129.1 129.1L127.8 130.0L126.2 130.4L124.6 130.0L123.2 129.1'
        'L117.5 123.5L116.6 122.1L116.3 120.5L116.6 118.9L117.5 117.5'
        'L118.9 116.6L120.5 116.3L122.1 116.6L123.5 117.5ZM104.2 137.0'
        'L103.9 138.6L103.0 140.0L101.6 140.9L100.0 141.2L98.4 140.9'
        'L97.0 140.0L96.1 138.6L95.8 137.0L95.8 129.0L96.1 127.4L97.0 126.0'
        'L98.4 125.1L100.0 124.8L101.6 125.1L103.0 126.0L103.9 127.4'
        'L104.2 129.0ZM76.8 129.1L75.4 130.0L73.8 130.4L72.2 130.0'
        'L70.9 129.1L70.0 127.8L69.6 126.2L70.0 124.6L70.9 123.2L76.5 117.5'
        'L77.9 116.6L79.5 116.3L81.1 116.6L82.5 117.5L83.4 118.9L83.7 120.5'
        'L83.4 122.1L82.5 123.5ZM63.0 104.2L61.4 103.9L60.0 103.0'
        'L59.1 101.6L58.8 100.0L59.1 98.4L60.0 97.0L61.4 96.1L63.0 95.8'
        'L71.0 95.8L72.6 96.1L74.0 97.0L74.9 98.4L75.2 100.0L74.9 101.6'
        'L74.0 103.0L72.6 103.9L71.0 104.2ZM70.9 76.8L70.0 75.4L69.6 73.8'
        'L70.0 72.2L70.9 70.9L72.2 70.0L73.8 69.6L75.4 70.0L76.8 70.9'
        'L82.5 76.5L83.4 77.9L83.7 79.5L83.4 81.1L82.5 82.5L81.1 83.4'
        'L79.5 83.7L77.9 83.4L76.5 82.5ZM95.8 63.0L96.1 61.4L97.0 60.0'
        'L98.4 59.1L100.0 58.8L101.6 59.1L103.0 60.0L103.9 61.4L104.2 63.0'
        'L104.2 71.0L103.9 72.6L103.0 74.0L101.6 74.9L100.0 75.2L98.4 74.9'
        'L97.0 74.0L96.1 72.6L95.8 71.0ZM123.2 70.9L124.6 70.0L126.2 69.6'
        'L127.8 70.0L129.1 70.9L130.0 72.2L130.4 73.8L130.0 75.4L129.1 76.8'
        'L123.5 82.5L122.1 83.4L120.5 83.7L118.9 83.4L117.5 82.5L116.6 81.1'
        'L116.3 79.5L116.6 77.9L117.5 76.5Z',
  ),
  evening(
    asset: Images.builtInEvening,
    ground: Color(0xFF14234F),
    ring: Color(0xFFF2C462),
    sign: Color(0xFFFBEFD0),
    path:
        'M90.9 70.3L94.8 65.8L94.5 65.2L93.1 65L88 66L83.1 67.8L76.4 71.7'
        'L70.7 77L66.7 82.6L63.9 88.9L62.4 95.7L62.3 103.4L63.7 110.2'
        'L66.3 116.6L70.2 122.4L75 127.2L80.8 131.1L87.2 133.7L94 135.1'
        'L100.9 135.1L105.1 134.4L109.3 133.2L113.3 131.5L117 129.3'
        'L120.4 126.7L123.6 123.7L126.3 120.3L128.1 117L127.8 116.4'
        'L127.2 116.2L121.2 118.2L115.4 118.9L110.9 118.7L105.9 117.6'
        'L101.1 115.7L96.7 113L92.8 109.6L89.6 105.5L86.8 100.3L85.3 95.4'
        'L84.6 90.3L84.7 85.1L86 79.4L88.1 74.6Z',
  ),

  /// The genre skipped least.
  steady(
    asset: Images.builtInSteady,
    ground: Color(0xFFF7C72E),
    ring: Color(0xFFD6351D),
    sign: Color(0xFF1B1713),
    path:
        'M62.7 108.8L63.5 110.8L64.6 112.1L67.6 113.3L69.8 113.1L71.3 112.4'
        'L72.5 111.3L73.5 109.4L73.7 91.2L72.1 88.3L69.8 86.9L67.6 86.7'
        'L65.5 87.3L63.9 88.7L62.8 90.6ZM78.6 121.7L79.4 123.7L80.5 125'
        'L82 125.8L84.1 126.2L86.2 125.8L88 124.6L89 123.3L89.7 121.2'
        'L89.7 78.8L89 76.7L88 75.4L86.2 74.2L84.6 73.8L82.5 74L80.5 75'
        'L79.2 76.7L78.5 78.8ZM94.5 132.9L95.4 134.9L96.9 136.5L98.4 137.2'
        'L100.5 137.4L102.6 136.7L104 135.8L105.2 134L105.6 132.4'
        'L105.6 67.6L105.2 66L104 64.2L102.6 63.3L100.5 62.6L98.4 62.8'
        'L96.5 63.9L95.1 65.5L94.4 67.6ZM110.6 117.1L111.3 118.6'
        'L112.8 120.1L114.3 120.8L116.5 121L118 120.6L119.9 119.4'
        'L121.4 116.6L121.5 84L120.2 81L118.5 79.6L117 79L114.8 79'
        'L112.8 79.9L111.3 81.4L110.4 83.4ZM126.5 126.6L127.2 128'
        'L128.7 129.6L130.2 130.3L132.4 130.5L134 130.1L135.8 128.9'
        'L137 127.1L137.4 125.5L137.4 74.5L137 72.9L135.8 71.1L134 69.9'
        'L132.4 69.5L130.2 69.7L128.3 70.7L126.9 72.4L126.3 74.5Z',
  ),
  neverPlayed(
    asset: Images.builtInNeverPlayed,
    ground: Color(0xFF5B2B70),
    ring: Color(0xFFFF9CC4),
    sign: Color(0xFFFFFFFF),
    path:
        'M138 97.4L129.9 96.5L122.9 94.5L117 91.6L112.2 87.8L108.4 83'
        'L106.3 79.2L104.7 74.9L103.5 70.1L102.4 61.2L101.3 59.9L99.9 59.6'
        'L98.3 60.2L97.5 61.5L96.5 70.1L95.3 74.9L93.7 79.2L91.6 83L87.8 87.8'
        'L83 91.6L79.2 93.7L74.9 95.3L70.1 96.5L61.2 97.6L59.9 98.7'
        'L59.6 100.1L60.2 101.7L61.5 102.5L70.1 103.5L74.9 104.7L79.2 106.3'
        'L83 108.4L87.8 112.2L91.6 117L93.7 120.8L95.3 125.1L96.5 129.9'
        'L97.6 138.8L98.7 140.1L100.1 140.4L101.7 139.8L102.5 138.5'
        'L103.5 129.9L105.5 122.9L107.3 118.9L110.8 113.7L113.7 110.8'
        'L117 108.4L122.9 105.5L129.9 103.5L139.2 102.2L140.2 101.1'
        'L140.3 99.4L139.4 97.9Z',
  );

  const BuiltInCover({
    required this.asset,
    required this.ground,
    required this.ring,
    required this.sign,
    required this.path,
  });

  final String asset;
  final Color ground;
  final Color ring;

  /// The colour of the sign and of the dot.
  final Color sign;

  /// The outline of the sign on a 200 × 200 grid: only `M`, `L` and `Z`. The
  /// digits are outlines too, so that they depend on no font.
  final String path;

  /// The cover of [playlistId]; null for a playlist that has another one, or
  /// that was not made by Rondo.
  static BuiltInCover? of(String playlistId) {
    final id = EphemeralPlaylistId.parse(playlistId);
    return switch (id?.kind) {
      EphemeralPlaylistKind.likedSongs => likedSongs,
      EphemeralPlaylistKind.onRepeat => onRepeat,
      EphemeralPlaylistKind.dailyMix => switch (id!.key) {
        'daily-1' => dailyMix1,
        'daily-2' => dailyMix2,
        'daily-3' => dailyMix3,
        'rediscover' => rediscover,
        'listenbrainz' => listenBrainz,
        MixMaker.waiting => neverPlayed,
        final slug when slug.startsWith(MixMaker.steadyPrefix) => steady,
        final slug when slug.startsWith(MixMaker.partPrefix) =>
          switch (MixMaker.partOf(slug)) {
            DayPart.evening || DayPart.night => evening,
            _ => daytime,
          },
        // Also for a mix this version does not know.
        _ => discover,
      },
      _ => null,
    };
  }
}

class BuiltInCoverPainter extends CustomPainter {
  const BuiltInCoverPainter(this.cover);

  final BuiltInCover cover;

  static const _grid = 200.0;
  static const _centre = Offset(100, 100);
  static const _radius = 68.0;

  /// Clockwise from the top, where the ring is open.
  static const _gapStart = 20 * pi / 180;
  static const _gapEnd = 72 * pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    const middle = (_gapStart + _gapEnd) / 2;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = cover.ground)
      ..scale(size.width / _grid, size.height / _grid)
      ..drawArc(
        Rect.fromCircle(center: _centre, radius: _radius),
        _gapEnd - pi / 2,
        2 * pi - (_gapEnd - _gapStart),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 15
          ..strokeCap = StrokeCap.round
          ..color = cover.ring,
      )
      ..drawCircle(
        _centre + Offset(sin(middle), -cos(middle)) * _radius,
        12,
        Paint()..color = cover.sign,
      )
      ..drawPath(outlineOf(cover.path), Paint()..color = cover.sign)
      ..restore();
  }

  @override
  bool shouldRepaint(BuiltInCoverPainter oldDelegate) =>
      oldDelegate.cover != cover;

  /// The path that [data] writes with `M`, `L` and `Z`.
  static ui.Path outlineOf(String data) {
    final path = ui.Path()..fillType = PathFillType.evenOdd;
    for (final step in RegExp('([MLZ])([^MLZ]*)').allMatches(data)) {
      if (step[1] == 'Z') {
        path.close();
        continue;
      }
      final [x, y] = step[2]!.trim().split(' ').map(double.parse).toList();
      step[1] == 'M' ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    return path;
  }
}
