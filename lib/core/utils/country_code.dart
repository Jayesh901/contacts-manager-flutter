class CountryCode {
  final String name;
  final String code;
  final String dialCode;
  final String flag;
  final int minDigits;
  final int maxDigits;

  const CountryCode({
    required this.name,
    required this.code,
    required this.dialCode,
    required this.flag,
    this.minDigits = 10,
    this.maxDigits = 10,
  });

  static const List<CountryCode> countries = [
    CountryCode(name: 'India', code: 'IN', dialCode: '+91', flag: '🇮🇳', minDigits: 10, maxDigits: 10),
    CountryCode(name: 'United States', code: 'US', dialCode: '+1', flag: '🇺🇸', minDigits: 10, maxDigits: 10),
    CountryCode(name: 'United Kingdom', code: 'GB', dialCode: '+44', flag: '🇬🇧', minDigits: 10, maxDigits: 10),
    CountryCode(name: 'Australia', code: 'AU', dialCode: '+61', flag: '🇦🇺', minDigits: 9, maxDigits: 9),
    CountryCode(name: 'United Arab Emirates', code: 'AE', dialCode: '+971', flag: '🇦🇪', minDigits: 9, maxDigits: 9),
    CountryCode(name: 'Canada', code: 'CA', dialCode: '+1', flag: '🇨🇦', minDigits: 10, maxDigits: 10),
    CountryCode(name: 'Germany', code: 'DE', dialCode: '+49', flag: '🇩🇪', minDigits: 10, maxDigits: 11),
    CountryCode(name: 'Singapore', code: 'SG', dialCode: '+65', flag: '🇸🇬', minDigits: 8, maxDigits: 8),
    CountryCode(name: 'Pakistan', code: 'PK', dialCode: '+92', flag: '🇵🇰', minDigits: 10, maxDigits: 10),
    CountryCode(name: 'Bangladesh', code: 'BD', dialCode: '+880', flag: '🇧🇩', minDigits: 10, maxDigits: 10),
    CountryCode(name: 'Nepal', code: 'NP', dialCode: '+977', flag: '🇳🇵', minDigits: 10, maxDigits: 10),
    CountryCode(name: 'Saudi Arabia', code: 'SA', dialCode: '+966', flag: '🇸🇦', minDigits: 9, maxDigits: 9),
    CountryCode(name: 'Japan', code: 'JP', dialCode: '+81', flag: '🇯🇵', minDigits: 10, maxDigits: 10),
    CountryCode(name: 'China', code: 'CN', dialCode: '+86', flag: '🇨🇳', minDigits: 11, maxDigits: 11),
    CountryCode(name: 'France', code: 'FR', dialCode: '+33', flag: '🇫🇷', minDigits: 9, maxDigits: 9),
    CountryCode(name: 'Italy', code: 'IT', dialCode: '+39', flag: '🇮🇹', minDigits: 10, maxDigits: 10),
    CountryCode(name: 'Russia', code: 'RU', dialCode: '+7', flag: '🇷🇺', minDigits: 10, maxDigits: 10),
    CountryCode(name: 'Brazil', code: 'BR', dialCode: '+55', flag: '🇧🇷', minDigits: 10, maxDigits: 11),
    CountryCode(name: 'South Africa', code: 'ZA', dialCode: '+27', flag: '🇿🇦', minDigits: 9, maxDigits: 9),
    CountryCode(name: 'Sri Lanka', code: 'LK', dialCode: '+94', flag: '🇱🇰', minDigits: 9, maxDigits: 9),
  ];

  static CountryCode defaultCountry = countries.first; // India (+91)

  static CountryCode parsePhoneNumber(String phone) {
    if (phone.trim().isEmpty) return defaultCountry;
    final cleanPhone = phone.trim().replaceAll(' ', '');
    for (final c in countries) {
      if (cleanPhone.startsWith(c.dialCode)) {
        return c;
      }
    }
    return defaultCountry;
  }

  static String extractRawNumber(String phone, CountryCode country) {
    final cleanPhone = phone.trim().replaceAll(' ', '');
    if (cleanPhone.startsWith(country.dialCode)) {
      return cleanPhone.substring(country.dialCode.length).replaceAll(RegExp(r'[^0-9]'), '');
    }
    return cleanPhone.replaceAll(RegExp(r'[^0-9]'), '');
  }
}
