part of 'theme_bloc.dart';

class ThemeState extends Equatable {
  final ThemeMode themeMode;

  const ThemeState(this.themeMode);

  ThemeData get currentTheme =>
      kAppThemeData[themeMode == ThemeMode.dark
          ? AppTheme.dark
          : AppTheme.light]!;

  @override
  List<Object> get props => [themeMode];
}
