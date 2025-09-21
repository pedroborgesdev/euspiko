// bloc/home_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';

// EVENTO
abstract class HomeEvent {}
class HomeTabChanged extends HomeEvent {
  final int index;
  HomeTabChanged(this.index);
}

// ESTADO
class HomeState {
  final int currentIndex;
  HomeState({required this.currentIndex});
}

// BLOC
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeState(currentIndex: 0)) {
    on<HomeTabChanged>((event, emit) {
      emit(HomeState(currentIndex: event.index));
    });
  }
}
