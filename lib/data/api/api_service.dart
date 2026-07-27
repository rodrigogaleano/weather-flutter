import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:weather_flutter/data/api/api_failure.dart';
import 'package:weather_flutter/utils/result.dart';

const _timeout = Duration(seconds: 10);

class ApiService {
  ApiService(this._dio);

  ApiService.baseUrl(String baseUrl)
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: _timeout,
          receiveTimeout: _timeout,
        ),
      ) {
    if (kDebugMode) {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          compact: false,
        ),
      );
    }
  }

  final Dio _dio;

  /// [parse] runs here so a malformed payload lands in the same failure
  /// classification as a dropped connection, and callers need no try/catch.
  Future<Result<T, ApiFailure>> get<T>(
    String path, {
    required T Function(Object? data) parse,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<Object?>(
        path,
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
