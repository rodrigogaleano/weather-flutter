import 'dart:convert';

import 'package:weather_flutter/data/api/api_failure.dart';
import 'package:weather_flutter/data/api/api_service.dart';
import 'package:weather_flutter/utils/result.dart';

/// Stands in for [ApiService] through its implicit interface, so a service test
/// exercises its real parser without any transport.
class FakeApiService implements ApiService {
  FakeApiService.respondingWith(String body)
    : _payload = jsonDecode(body),
      _failure = null;

  FakeApiService.failingWith(ApiFailure failure)
    : _payload = null,
      _failure = failure;

  final Object? _payload;
  final ApiFailure? _failure;

  String? path;
  Map<String, dynamic>? queryParameters;

  @override
  Future<Result<T, ApiFailure>> get<T>(
    String path, {
    required T Function(Object? data) parse,
    Map<String, dynamic>? queryParameters,
  }) async {
    this.path = path;
    this.queryParameters = queryParameters;

    final failure = _failure;
    if (failure != null) return Result.error(failure);

    try {
      return Result.ok(parse(_payload));
    } on FormatException {
      return const Result.error(ApiFailure.badResponse);
    }
  }
}
