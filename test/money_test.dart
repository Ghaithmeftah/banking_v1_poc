import 'package:fintech_wallet/core/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money.tryParse', () {
    test('parses whole and fractional amounts into minor units', () {
      expect(Money.tryParse('12', 'TND'), const Money(1200, 'TND'));
      expect(Money.tryParse('12.5', 'TND'), const Money(1250, 'TND'));
      expect(Money.tryParse('12,05', 'TND'), const Money(1205, 'TND'));
    });

    test('rejects invalid input', () {
      for (final input in ['', 'abc', '-5', '1.234', '1e3']) {
        expect(Money.tryParse(input, 'TND'), isNull, reason: input);
      }
    });
  });

  test('arithmetic is exact (no floating point drift)', () {
    const a = Money(10, 'TND');
    const b = Money(20, 'TND');
    expect(a + b, const Money(30, 'TND'));
  });

  test('mixing currencies throws', () {
    expect(() => const Money(1, 'TND') + const Money(1, 'EUR'),
        throwsArgumentError);
  });

  test('formats with two decimals', () {
    expect(const Money(250005, 'TND').toString(), '2500.05 TND');
    expect(const Money(-5, 'TND').toString(), '-0.05 TND');
  });
}
