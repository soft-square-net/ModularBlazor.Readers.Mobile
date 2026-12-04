import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A recorded request.
class Seen {
  Seen(this.path, this.query, this.headers);
  final String path;
  final Map<String, dynamic> query;
  final Map<String, dynamic> headers;
}

/// An answer the fake gives.
class Reply {
  const Reply(this.status, {this.body = '', this.headers = const {}});
  final int status;
  final String body;
  final Map<String, List<String>> headers;

  static Reply json(Object value, {String? etag}) =>
      Reply(200, body: jsonEncode(value), headers: {'content-type': ['application/json'], if (etag != null) 'etag': [etag]});
}

/// Dio without a network: [handler] answers each request, or throws to act as offline.
class FakeServer implements HttpClientAdapter {
  FakeServer(this.handler);
  Reply Function(RequestOptions request) handler;
  final seen = <Seen>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    seen.add(Seen(options.path, options.queryParameters, options.headers));
    final reply = handler(options);
    return ResponseBody.fromString(reply.body, reply.status, headers: reply.headers);
  }

  @override
  void close({bool force = false}) {}

  Dio dio() => Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = this;
}

DioException offline(RequestOptions r) => DioException.connectionError(requestOptions: r, reason: 'offline');

Map<String, dynamic> card(String id, {String title = 'عنوان', bool archived = false}) => {
      'publicId': id,
      'title': '$title $id',
      'summary': 'ملخص',
      'permalink': '/news/$id',
      'publishedAt': '2026-12-01T10:00:00Z',
      'section': {'id': 'sports', 'name': 'رياضة'},
      'kind': 'news',
      'readingMinutes': 3,
      'archived': archived,
      'leadMedia': {
        'id': 'f-1',
        'url': 'https://cdn.test/a.jpg',
        'width': 1280,
        'height': 720,
        'sizes': [
          {'width': 640, 'height': 360, 'url': 'https://cdn.test/640.webp'},
          {'width': 320, 'height': 180, 'url': 'https://cdn.test/320.webp'},
        ],
      },
    };
