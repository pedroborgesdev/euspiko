import 'package:flutter_bloc/flutter_bloc.dart';

// Pode servir para controlar fluxos maiores, como mostrar onboarding, modais, etc.
abstract class HomeFlowEvent {}
class ShowOnboarding extends HomeFlowEvent {}
class HideOnboarding extends HomeFlowEvent {}

class HomeFlowState {
  final bool showOnboarding;
  HomeFlowState({this.showOnboarding = false});
}

class HomeFlowBloc extends Bloc<HomeFlowEvent, HomeFlowState> {
  HomeFlowBloc() : super(HomeFlowState()) {
    on<ShowOnboarding>((event, emit) => emit(HomeFlowState(showOnboarding: true)));
    on<HideOnboarding>((event, emit) => emit(HomeFlowState(showOnboarding: false)));
  }
}
