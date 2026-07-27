import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter/data/api/api_failure.dart';
import 'package:weather_flutter/data/api/api_service.dart';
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

ApiService _serviceWith(_FakeAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..httpClientAdapter = adapter;
  return ApiService(dio);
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
  group('ApiService.get', () {
    test('parses a 200 payload', () async {
      final service = _serviceWith(_respondingWith('{"name":"Tokyo"}'));

      final result = await service.get('/place', parse: _name);

      expect(okValue(result), 'Tokyo');
    });

    test('sends the path and query parameters', () async {
      final adapter = _respondingWith('{"name":"Tokyo"}');
      final service = _serviceWith(adapter);

      await service.get(
        '/place',
        parse: _name,
        queryParameters: {'q': 'tok', 'count': 10},
      );

      expect(adapter.captured!.path, '/place');
      expect(adapter.captured!.queryParameters, {'q': 'tok', 'count': 10});
      expect(adapter.captured!.uri.host, 'example.test');
    });

    test('reports a non-2xx as a bad response', () async {
      final service = _serviceWith(_respondingWith('{}', status: 500));

      final result = await service.get('/place', parse: _name);

      expect(errorFailure(result), ApiFailure.badResponse);
    });

    test('reports a connection error as a network failure', () async {
      final service = _serviceWith(
        _failingWith(DioExceptionType.connectionError),
      );

      final result = await service.get('/place', parse: _name);

      expect(errorFailure(result), ApiFailure.network);
    });

    test('reports every timeout flavour as a network failure', () async {
      const timeouts = [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ];

      for (final type in timeouts) {
        final service = _serviceWith(_failingWith(type));

        final result = await service.get('/place', parse: _name);

        expect(errorFailure(result), ApiFailure.network, reason: '$type');
      }
    });

    test('reports a cancellation as unknown', () async {
      final service = _serviceWith(_failingWith(DioExceptionType.cancel));

      final result = await service.get('/place', parse: _name);

      expect(errorFailure(result), ApiFailure.unknown);
    });

    test('reports a body that is not json as a bad response', () async {
      final service = _serviceWith(
        _respondingWith('not json', contentType: Headers.textPlainContentType),
      );

      final result = await service.get('/place', parse: _name);

      expect(errorFailure(result), ApiFailure.badResponse);
    });

    test('reports a payload the parser rejects as a bad response', () async {
      final service = _serviceWith(_respondingWith('{"unexpected":1}'));

      final result = await service.get('/place', parse: _name);

      expect(errorFailure(result), ApiFailure.badResponse);
    });
  });
}
