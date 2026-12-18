import 'package:flutter_test/flutter_test.dart';
import 'package:contant_management/core/utils/validators.dart';

void main() {
  group('Validators Unit Tests', () {
    test('Name Validation', () {
      expect(Validators.validateName(''), 'Name is required');
      expect(Validators.validateName('a'), 'Name must be at least 2 characters');
      expect(Validators.validateName('John'), null);
    });

    test('Email Validation', () {
      expect(Validators.validateEmail(''), 'Email is required');
      expect(Validators.validateEmail('invalid-email'), 'Please enter a valid email address');
      expect(Validators.validateEmail('test@example.com'), null);
    });

    test('Phone Validation', () {
      expect(Validators.validatePhone(''), 'Phone number is required');
      expect(Validators.validatePhone('1234'), 'Please enter a valid phone number');
      expect(Validators.validatePhone('+1234567890'), null);
    });
  });
}
