class Country {
  final String? country;

  const Country({this.country});

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(country: json['country'] as String?);
  }

  static List<Country> listFromJson(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map<String, dynamic>>()
        .map(Country.fromJson)
        .toList();
  }
}
