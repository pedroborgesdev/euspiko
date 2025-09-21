import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Importe os modelos e serviços necessários
import '../../models/translate_model.dart';
import '../../services/home_service.dart';

part 'translate_event.dart';
part 'translate_state.dart';

class TranslateBloc extends Bloc<TranslateEvent, TranslateState> {
  final HomeService _homeService;

  TranslateBloc({required HomeService homeService})
      : _homeService = homeService,
        super(TranslateState.initial()) {
    on<NavbarItemSelected>(_onNavbarItemSelected);
    on<TranslateTextRequested>(_onTranslateTextRequested);
  }

  void _onNavbarItemSelected(
      NavbarItemSelected event, Emitter<TranslateState> emit) {
    emit(state.copyWith(selectedIndex: event.index));
  }

  Future<void> _onTranslateTextRequested(
    TranslateTextRequested event,
    Emitter<TranslateState> emit,
  ) async {
    // Emite o estado de 'carregando' e limpa resultados antigos
    emit(state.copyWith(status: TranslateStatus.loading, clearResult: true));

    const languageCodes = ['en', 'es', 'pt-BR', 'ru'];
    final language = languageCodes[state.selectedIndex];

    try {
      // O 'result' agora é do tipo TranslationResult
      final result = await _homeService.translateText(
        text: event.text,
        language: language,
      );

      // Emite o estado de 'sucesso' com o objeto de resultado
      emit(state.copyWith(
        status: TranslateStatus.success,
        translationResult: result,
      ));
    } catch (e) {
      // Em caso de erro, emite o estado de 'falha' com uma mensagem
      emit(state.copyWith(
        status: TranslateStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}