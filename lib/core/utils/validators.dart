import 'country_code.dart';

class Validators {
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final phoneRegex = RegExp(r'^\+?[0-9\s-()]{7,20}$');
    if (!phoneRegex.hasMatch(value.trim())) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  static String? validateCountryPhone(String? value, CountryCode country) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final cleanDigits = value.trim().replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanDigits.length < country.minDigits) {
      return '${country.name} (${country.dialCode}) phone number must be ${country.minDigits} digits';
    }
    if (cleanDigits.length > country.maxDigits) {
      return '${country.name} (${country.dialCode}) phone number cannot exceed ${country.maxDigits} digits';
    }
    return null;
  }
}

