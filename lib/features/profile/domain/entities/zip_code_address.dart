import 'package:equatable/equatable.dart';

/// Endereço de um CEP, como a validação do perfil na API espera.
class ZipCodeAddress extends Equatable {
  const ZipCodeAddress({
    required this.zipCode,
    required this.street,
    required this.neighborhood,
    required this.city,
    required this.state,
  });

  final String zipCode;

  /// Vazio em CEPs gerais de cidade.
  final String street;
  final String neighborhood;
  final String city;

  /// Sigla da UF (`SP`).
  final String state;

  @override
  List<Object?> get props => [zipCode, street, neighborhood, city, state];
}
