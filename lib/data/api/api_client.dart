import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:weather_flutter/data/api/api_failure.dart';
import 'package:weather_flutter/utils/result.dart';

const _timeout = Duration(seconds: 10);

enum OpenMeteoHost {
  forecast('https://api.open-meteo.com/v1'),
  geocoding('https://geocoding-api.open-meteo.com/v1');

  const OpenMeteoHost(this.baseUrl);

  final String baseUrl;
}

class ApiClient {
  ApiClient()
    : _dio = Dio(
        BaseOptions(connectTimeout: _timeout, receiveTimeout: _timeout),
      ) {
    if (kDebugMode) {
      _dio.interceptors.add(
        PrettyDioLogger(requestHeader: true, requestBody: true, compact: false),
      );
    }
  }

  ApiClient.withDio(this._dio);

  final Dio _dio;

  /// [parse] runs here so a malformed payload lands in the same failure
  /// classification as a dropped connection, and callers need no try/catch.
  Future<Result<T, ApiFailure>> get<T>(
    OpenMeteoHost host,
    String path, {
    required T Function(Object? data) parse,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<Object?>(
        '${host.baseUrl}$path',
        queryParameters: queryParameters,
      );
      return Result.ok(parse(response.data));
    } on DioException catch (exception) {
      return Result.error(_failureOf(exception));
    } on FormatException {
      return const Result.error(ApiFailure.badResponse);
    } on Object {
      return const Result.error(ApiFailure.unknown);
    }
  }
}

ApiFailure _failureOf(DioException exception) => switch (exception.type) {
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout ||
  DioExceptionType.connectionError => ApiFailure.network,
  DioExceptionType.badResponse => ApiFailure.badResponse,
  // Dio wraps a body it could not decode as an unknown carrying the
  // FormatException.
  DioExceptionType.unknown when exception.error is FormatException =>
    ApiFailure.badResponse,
  _ => ApiFailure.unknown,
};
