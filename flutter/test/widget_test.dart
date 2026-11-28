import 'package:flutter_test/flutter_test.dart';

import 'package:musicorbit/core/i18n/app_strings.dart';

void main() {
  test('string tables expose matching keys (id/en parity)', () {
    expect(stringsFor('id').tagline, 'Musikmu, orbitmu');
    expect(stringsFor('en').tagline, 'Your music, your orbit');
  });
}
