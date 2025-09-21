import 'package:equatable/equatable.dart';

/// Representa o conjunto de traduções retornadas pela API.
class TranslationResult extends Equatable {
  final String formal;
  final String informal;
  final String internet;
  final String street;

  const TranslationResult({
    required this.formal,
    required this.informal,
    required this.internet,
    required this.street,
  });

  /// Cria uma instância de [TranslationResult] a partir de um mapa JSON.
  /// Lida com valores nulos ou ausentes de forma segura.
  factory TranslationResult.fromJson(Map<String, dynamic> json) {
    return TranslationResult(
      formal: json['formal'] as String? ?? 'Tradução não disponível',
      informal: json['informal'] as String? ?? 'Tradução não disponível',
      internet: json['internet'] as String? ?? 'Tradução não disponível',
      street: json['street'] as String? ?? 'Tradução não disponível',
    );
  }

  @override
  List<Object?> get props => [formal, informal, internet, street];
}