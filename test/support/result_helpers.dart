import 'package:weather_flutter/utils/result.dart';

T okValue<T, F>(Result<T, F> result) => (result as Ok<T, F>).value;

F errorFailure<T, F>(Result<T, F> result) => (result as Error<T, F>).failure;
