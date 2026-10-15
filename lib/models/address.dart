class Address {
  final int id;
  final String streetAddress;
  final String? apartmentAddress;
  final String country;
  final String phone;
  final bool isDefault;

  Address({
    required this.id,
    required this.streetAddress,
    this.apartmentAddress,
    required this.country,
    required this.phone,
    required this.isDefault,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id'],
        streetAddress: json['street_address'] ?? '',
        apartmentAddress: json['apartment_address'],
        country: json['country'] ?? '',
        phone: json['phone'] ?? '',
        isDefault: json['default'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'street_address': streetAddress,
        'apartment_address': apartmentAddress,
        'country': country,
        'phone': phone,
        'default': isDefault,
      };
}
