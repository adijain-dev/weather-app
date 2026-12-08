import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('username rejects empty or short values', () {
      expect(Validators.username(''), isNotNull);
      expect(Validators.username('ab'), isNotNull);
      expect(Validators.username('emilys'), isNull);
    });

    test('email validates format', () {
      expect(Validators.email('invalid'), isNotNull);
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('user@example.technology'), isNull);
    });

    test('password requires at least 6 characters', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('confirm password must match', () {
      expect(Validators.confirmPassword('abc123', 'abc123'), isNull);
      expect(Validators.confirmPassword('abc124', 'abc123'), isNotNull);
      expect(Validators.confirmPassword('', 'abc123'), isNotNull);
    });

    test('city rejects blank input', () {
      expect(Validators.city('   '), isNotNull);
      expect(Validators.city('Delhi'), isNull);
    });
  });
}
