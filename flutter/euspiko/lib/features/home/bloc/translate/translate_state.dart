
part of 'translate_bloc.dart';

/// Enum para representar os diferentes status da requisição.
enum TranslateStatus { initial, loading, success, failure }

class TranslateState extends Equatable {
  final int selectedIndex;
  final TranslateStatus status;
  // 2. Armazena o objeto de resultado completo (pode ser nulo)
  final TranslationResult? translationResult;
  final String? errorMessage;

  const TranslateState({
    required this.selectedIndex,
    required this.status,
    this.translationResult,
    this.errorMessage,
  });

  /// Estado inicial do BLoC.
  factory TranslateState.initial() {
    return const TranslateState(
      selectedIndex: 0, // Assume 'US' como padrão
      status: TranslateStatus.initial,
    );
  }

  /// Cria uma cópia do estado atual com valores modificados.
  TranslateState copyWith({
    int? selectedIndex,
    TranslateStatus? status,
    TranslationResult? translationResult,
    String? errorMessage,
    bool clearResult = false, // Flag para limpar o resultado anterior
  }) {
    return TranslateState(
      selectedIndex: selectedIndex ?? this.selectedIndex,
      status: status ?? this.status,
      translationResult: clearResult ? null : translationResult ?? this.translationResult,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [selectedIndex, status, translationResult, errorMessage];
}