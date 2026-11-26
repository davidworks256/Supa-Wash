import 'package:flutter_test/flutter_test.dart';
import 'package:supawash/utils/validators.dart';

void main() {
  group('Validators.fullName', () {
    test('accepts accented names and common name punctuation', () {
      expect(Validators.fullName('Jean-Luc O’Connor'), isNull);
      expect(Validators.fullName('Jose\u0301 Perez'), isNull);
      expect(Validators.fullName('J. R. R. Tolkien'), isNull);
    });

    test('rejects digits with an accurate validation message', () {
      expect(
        Validators.fullName('Alex2 Smith'),
        'Use letters, spaces, hyphens, periods, or apostrophes only',
      );
    });
  });
}
