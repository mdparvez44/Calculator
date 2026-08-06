import 'package:flutter_test/flutter_test.dart';
import 'package:et/utils/constants.dart';

void main() {
  group('Truncate Gross Helper Tests', () {
    test('Rule 12645 / 144 -> 87.81', () {
      double value = 12645 / 144; // 87.8125
      expect(truncateTo2(value), 87.81);
      expect(formatTruncated2(value), '87.81');
    });

    test('Rule 87.8165 -> 87.81', () {
      double value = 87.8165;
      expect(truncateTo2(value), 87.81);
      expect(formatTruncated2(value), '87.81');
    });

    test('Rule 87.8199 -> 87.81', () {
      double value = 87.8199;
      expect(truncateTo2(value), 87.81);
      expect(formatTruncated2(value), '87.81');
    });

    test('Rule 87.8100 -> 87.81', () {
      double value = 87.8100;
      expect(truncateTo2(value), 87.81);
      expect(formatTruncated2(value), '87.81');
    });

    test('Rule 87.8099 -> 87.80', () {
      double value = 87.8099;
      expect(truncateTo2(value), 87.80);
      expect(formatTruncated2(value), '87.80');
    });

    test('Rule 0.9999 -> 0.99', () {
      double value = 0.9999;
      expect(truncateTo2(value), 0.99);
      expect(formatTruncated2(value), '0.99');
    });

    test('Rule 12.3456 -> 12.34', () {
      double value = 12.3456;
      expect(truncateTo2(value), 12.34);
      expect(formatTruncated2(value), '12.34');
    });

    test('Rule 12.3499 -> 12.34', () {
      double value = 12.3499;
      expect(truncateTo2(value), 12.34);
      expect(formatTruncated2(value), '12.34');
    });
  });
}
