import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter/utils/result.dart';

enum _Failure { network, notFound }

void main() {
  group('Result', () {
    test('Result.ok carries the value', () {
      const result = Result<int, _Failure>.ok(42);

      switch (result) {
        case Ok(:final value):
          expect(value, 42);
        case Error():
          fail('expected the ok branch');
      }
    });

    test('Result.error carries the failure', () {
      const result = Result<int, _Failure>.error(_Failure.network);

      switch (result) {
        case Ok():
          fail('expected the error branch');
        case Error(:final failure):
          expect(failure, _Failure.network);
      }
    });

    test('switching is exhaustive over both branches', () {
      String describe(Result<int, _Failure> result) => switch (result) {
        Ok(:final value) => 'ok $value',
        Error(:final failure) => 'error ${failure.name}',
      };

      expect(describe(const Result.ok(1)), 'ok 1');
      expect(describe(const Result.error(_Failure.notFound)), 'error notFound');
    });

    test('toString names both type arguments', () {
      const ok = Result<int, _Failure>.ok(1);
      const error = Result<int, _Failure>.error(_Failure.network);

      expect(ok.toString(), 'Result<int, _Failure>.ok(1)');
      expect(error.toString(), 'Result<int, _Failure>.error(_Failure.network)');
    });
  });
}
