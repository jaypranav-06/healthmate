import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate/features/record_form/validators.dart';

void main() {
  group('Validators.steps', () {
    test('rejects empty', () => expect(Validators.steps(''), 'Enter steps'));
    test('rejects null', () => expect(Validators.steps(null), 'Enter steps'));
    test('rejects text',
        () => expect(Validators.steps('abc'), 'Enter a valid number'));
    test('rejects negative', () {
      expect(Validators.steps('-50'), 'Steps must be between 0 and 100,000');
    });
    test('rejects above max', () {
      expect(Validators.steps('100001'),
          'Steps must be between 0 and 100,000');
    });
    test('accepts boundaries and normal values', () {
      expect(Validators.steps('0'), isNull);
      expect(Validators.steps('8000'), isNull);
      expect(Validators.steps('100000'), isNull);
    });
  });

  group('Validators.calories', () {
    test('rejects empty', () => expect(Validators.calories(' '), 'Enter calories'));
    test('rejects above max', () {
      expect(Validators.calories('10001'),
          'Calories must be between 0 and 10,000');
    });
    test('accepts valid', () => expect(Validators.calories('400'), isNull));
  });

  group('Validators.water', () {
    test('rejects empty', () => expect(Validators.water(''), 'Enter water intake'));
    test('rejects 50,000 ml', () {
      expect(Validators.water('50000'),
          'Water must be between 0 and 10,000 ml');
    });
    test('accepts valid', () => expect(Validators.water('2000'), isNull));
  });

  group('Validators.date', () {
    final today = DateTime(2026, 8, 18);
    test('rejects null',
        () => expect(Validators.date(null, today: today), 'Please select a date'));
    test('rejects tomorrow', () {
      expect(Validators.date(DateTime(2026, 8, 19), today: today),
          'Date cannot be in the future');
    });
    test('accepts today and past', () {
      expect(Validators.date(today, today: today), isNull);
      expect(Validators.date(DateTime(2026, 8, 1), today: today), isNull);
    });
  });

  group('Validators.atLeastOne', () {
    test('rejects all zero', () {
      expect(Validators.atLeastOne(0, 0, 0), 'Enter at least one activity value');
    });
    test('accepts one value', () => expect(Validators.atLeastOne(0, 0, 250), isNull));
  });
}
