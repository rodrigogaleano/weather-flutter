import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter/data/api/api_client.dart';
import 'package:weather_flutter/data/api/api_failure.dart';
import 'package:weather_flutter/utils/json.dart';

import '../../support/result_helpers.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._respond);

  final Future<ResponseBody> Function(RequestOptions options) _respond;

  RequestOptions? captured;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    captured = options;
    return _respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ApiClient _clientWith(_FakeAdapter adapter) {
  return ApiClient.withDio(Dio()..httpClientAdapter = adapter);
}

_FakeAdapter _respondingWith(
  String body, {
  int status = 200,
  String contentType = Headers.jsonContentType,
}) {
  return _FakeAdapter(
    (_) async => ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [contentType],
      },
    ),
  );
}

_FakeAdapter _failingWith(DioExceptionType type) {
  return _FakeAdapter(
    (options) async => throw DioException(requestOptions: options, type: type),
  );
}

String _name(Object? data) => jsonString(jsonObject(data)['name']);

void main() {
  group('ApiClient.get', () {
    test('parses a 200 payload', () async {
      final client = _clientWith(_respondingWith('{"name":"Tokyo"}'));

      final result = await client.get(
        OpenMeteoHost.forecast,
        '/place',
        parse: _name,
      );

      expect(okValue(result), 'Tokyo');
    });

    test('sends the path and query parameters', () async {
      final adapter = _respondingWith('{"name":"Tokyo"}');
      final client = _clientWith(adapter);

      await client.get(
        OpenMeteoHost.forecast,
        '/place',
        parse: _name,
        queryParameters: {'q': 'tok', 'count': 10},
      );

      expect(adapter.captured!.uri.path, '/v1/place');
      expect(adapter.captured!.queryParameters, {'q': 'tok', 'count': 10});
    });

    test('routes each host to its own origin', () async {
      const origins = {
        OpenMeteoHost.forecast: 'api.open-meteo.com',
        OpenMeteoHost.geocoding: 'geocoding-api.open-meteo.com',
      };

      for (final entry in origins.entries) {
        final adapter = _respondingWith('{"name":"Tokyo"}');
        final client = _clientWith(adapter);

        await client.get(entry.key, '/place', parse: _name);

        expect(adapter.captured!.uri.host, entry.value, reason: '${entry.key}');
        expect(adapter.captured!.uri.scheme, 'https');
      }
    });

    test('reports a non-2xx as a bad response', () async {
      final client = _clientWith(_respondingWith('{}', status: 500));

      final result = await client.get(
        OpenMeteoHost.forecast,
        '/place',
        parse: _name,
      );

      expect(errorFailure(result), ApiFailure.badResponse);
    });

    test('reports a connection error as a network failure', () async {
      final client = _clientWith(
        _failingWith(DioExceptionType.connectionError),
      );

      final result = await client.get(
        OpenMeteoHost.forecast,
        '/place',
        parse: _name,
      );

      expect(errorFailure(result), ApiFailure.network);
    });

    test('reports every timeout flavour as a network failure', () async {
      const timeouts = [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ];

      for (final type in timeouts) {
        final client = _clientWith(_failingWith(type));

        final result = await client.get(
          OpenMeteoHost.forecast,
          '/place',
          parse: _name,
        );

        expect(errorFailure(result), ApiFailure.network, reason: '$type');
      }
    });

    test('reports a cancellation as unknown', () async {
      final client = _clientWith(_failingWith(DioExceptionType.cancel));

      final result = await client.get(
        OpenMeteoHost.forecast,
        '/place',
        parse: _name,
      );

      expect(errorFailure(result), ApiFailure.unknown);
    });

    test('reports a body that is not json as a bad response', () async {
      final client = _clientWith(
        _respondingWith('not json', contentType: Headers.textPlainContentType),
      );

      final result = await client.get(
        OpenMeteoHost.forecast,
        '/place',
        parse: _name,
      );

      expect(errorFailure(result), ApiFailure.badResponse);
    });

    test('reports a payload the parser rejects as a bad response', () async {
      final client = _clientWith(_respondingWith('{"unexpected":1}'));

      final result = await client.get(
        OpenMeteoHost.forecast,
        '/place',
        parse: _name,
      );

      expect(errorFailure(result), ApiFailure.badResponse);
    });
  });
}
