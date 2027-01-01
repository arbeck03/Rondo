import 'dart:convert';
import 'dart:io';

/// A loopback stand-in for the Octo endpoint, with just the calls Rondo makes.
class FakeOcto {
  FakeOcto._(this._server);

  final HttpServer _server;

  /// Every request's method name, in order.
  final calls = <String>[];
  final queries = <Uri>[];

  /// The Range header of each stream request, in order.
  final streamRanges = <String?>[];

  var extensions = <Map<String, Object>>[
    {
      'name': 'octoFiesta',
      'versions': [1],
    },
  ];
  var rejectLogin = false;

  /// This many searches find nothing first, as a throttled server does.
  var emptyAnswers = 0;

  /// Statuses the next searches answer with instead, in order.
  final searchStatuses = <int>[];

  /// `search3` results by the query text; anything else finds nothing.
  final songSearches = <String, List<Map<String, Object>>>{};
  final albumSearches = <String, List<Map<String, Object>>>{};
  final albums = <String, Map<String, Object>>{};

  /// Answers to `stream`, taken in order; the last one repeats.
  final streams = <Future<void> Function(HttpResponse response)>[];

  String get base => 'http://127.0.0.1:${_server.port}';

  int count(String method) => calls.where((call) => call == method).length;

  static Future<FakeOcto> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final fake = FakeOcto._(server);
    server.listen(fake._serve);
    return fake;
  }

  Future<void> close() => _server.close(force: true);

  static Future<void> Function(HttpResponse) audio(
    List<int> bytes, {
    bool chunked = true,
  }) => (response) async {
    response.headers.contentType = ContentType('audio', 'ogg');
    if (!chunked) response.contentLength = bytes.length;
    response.add(bytes);
  };

  static Future<void> Function(HttpResponse) status(int code) =>
      (response) async => response.statusCode = code;

  static Future<void> Function(HttpResponse) error(int code) => (response) {
    _answer(response, {
      'status': 'failed',
      'error': {'code': code},
    });
    return Future.value();
  };

  static void _answer(HttpResponse response, Map<String, Object> body) {
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode({'subsonic-response': body}));
  }

  Future<void> _serve(HttpRequest request) async {
    final method = request.uri.pathSegments.last;
    final params = request.uri.queryParameters;
    calls.add(method);
    queries.add(request.uri);
    final response = request.response;
    if (rejectLogin) {
      response.statusCode = 401;
      _answer(response, {
        'status': 'failed',
        'error': {'code': 40},
      });
    } else if (method == 'stream' || method == 'download') {
      streamRanges.add(request.headers.value(HttpHeaders.rangeHeader));
      if (streams.isEmpty) {
        // Unasked-for streams (a warm nobody set up) get a plain refusal.
        response.statusCode = HttpStatus.badGateway;
      } else {
        final answer = streams.length > 1 ? streams.removeAt(0) : streams.first;
        await answer(response);
      }
    } else if (method == 'search3' && searchStatuses.isNotEmpty) {
      response.statusCode = searchStatuses.removeAt(0);
      response.headers.set('retry-after', '0');
    } else if (method == 'getAlbum' && !albums.containsKey(params['id'])) {
      await error(70)(response);
    } else {
      _answer(response, {
        'status': 'ok',
        if (method == 'getOpenSubsonicExtensions')
          'openSubsonicExtensions': extensions,
        if (method == 'search3' && emptyAnswers-- > 0)
          'searchResult3': const <String, Object>{}
        else if (method == 'search3')
          'searchResult3': {
            'song': songSearches[params['query']] ?? const <Object>[],
            'album': albumSearches[params['query']] ?? const <Object>[],
          },
        if (method == 'getAlbum') 'album': albums[params['id']]!,
      });
    }
    await response.close();
  }
}

Map<String, Object> octoSong(
  String id,
  String title, {
  String artist = 'Harbor Static',
  String album = 'Wireframe',
  int track = 0,
  int duration = 0,
}) => {
  'id': id,
  'title': title,
  'artist': artist,
  'album': album,
  'track': track,
  'duration': duration,
};
