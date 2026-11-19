import '../../domain/entities/zip_code_address.dart';

/// `AddressDto` de `GET /api/addresses/{zipCode}`.
class ZipCodeAddressModel {
  const ZipCodeAddressModel({
    required this.zipCode,
    required this.street,
    required this.neighborhood,
    required this.city,
    required this.state,
  });

  factory ZipCodeAddressModel.fromJson(Map<String, dynamic> json) {
    return ZipCodeAddressModel(
      zipCode: json['zipCode'] as String? ?? '',
      street: json['street'] as String? ?? '',
      neighborhood: json['neighborhood'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
    );
  }

  final String zipCode;
  final String street;
  final String neighborhood;
  final String city;
  final String state;

  ZipCodeAddress toEntity() => ZipCodeAddress(
    zipCode: zipCode,
    street: street,
    neighborhood: neighborhood,
    city: city,
    state: state,
  );
}
