/// Coercions that fail as [FormatException] instead of [TypeError], so a
/// malformed payload is a caught failure rather than a crash.
library;

Map<String, dynamic> jsonObject(Object? value) => value is Map<String, dynamic>
    ? value
    : throw const FormatException('expected an object');

List<dynamic> jsonArray(Object? value) => value is List<dynamic>
    ? value
    : throw const FormatException('expected an array');

num jsonNumber(Object? value) =>
    value is num ? value : throw const FormatException('expected a number');

String jsonString(Object? value) =>
    value is String ? value : throw const FormatException('expected a string');

String? jsonStringOrNull(Object? value) =>
    value == null ? null : jsonString(value);

num jsonFirstNumber(Object? value) {
  final list = jsonArray(value);
  if (list.isEmpty) throw const FormatException('expected a non-empty array');
  return jsonNumber(list.first);
}
