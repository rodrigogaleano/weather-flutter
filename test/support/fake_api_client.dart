import 'dart:convert';

import 'package:weather_flutter/data/api/api_client.dart';
import 'package:weather_flutter/data/api/api_failure.dart';
import 'package:weather_flutter/utils/result.dart';

/// Stands in for [ApiClient] through its implicit interface, so a data source
/// test exercises its real parser without any transport.
class FakeApiClient implements ApiClient {
  FakeApiClient.respondingWith(String body)
    : _payload = jsonDecode(body),
      _failure = null;

  FakeApiClient.failingWith(ApiFailure failure)
    : _payload = null,
      _failure = failure;

  final Object? _payload;
  final ApiFailure? _failure;

  OpenMeteoHost? host;
  String? path;
  Map<String, dynamic>? queryParameters;

  @override
  Future<Result<T, ApiFailure>> get<T>(
    OpenMeteoHost host,
    String path, {
    required T Function(Object? data) parse,
    Map<String, dynamic>? queryParameters,
  }) async {
    this.host = host;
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
