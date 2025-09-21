// translate_event.dart

part of 'translate_bloc.dart'; // Adicionaremos isso depois

abstract class TranslateEvent extends Equatable {
  const TranslateEvent();

  @override
  List<Object> get props => [];
}

/// Evento disparado quando um item da Navbar é selecionado.
class NavbarItemSelected extends TranslateEvent {
  final int index;

  const NavbarItemSelected(this.index);

  @override
  List<Object> get props => [index];
}

/// Evento disparado para solicitar uma nova tradução.
class TranslateTextRequested extends TranslateEvent {
  final String text;

  const TranslateTextRequested({required this.text});

  @override
  List<Object> get props => [text];
}