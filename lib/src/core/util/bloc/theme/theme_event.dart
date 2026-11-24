part of 'theme_bloc.dart';

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object> get props => [];
}

class ToggleTheme extends ThemeEvent {}

class SetThemeMode extends ThemeEvent {
  const SetThemeMode(this.mode);

  final ThemeMode mode;

  @override
  List<Object> get props => [mode];
}
