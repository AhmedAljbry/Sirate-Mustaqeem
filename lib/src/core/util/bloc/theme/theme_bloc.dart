import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../theme.dart';

part 'theme_event.dart';
part 'theme_state.dart';

class ThemeBloc extends HydratedBloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(const ThemeState(ThemeMode.light)) {
    on<ThemeEvent>((event, emit) async {
      if (event is ToggleTheme) {
        emit(
          ThemeState(
            state.themeMode == ThemeMode.dark
                ? ThemeMode.light
                : ThemeMode.dark,
          ),
        );
      } else if (event is SetThemeMode) {
        emit(ThemeState(event.mode));
      }
    });
  }

  @override
  ThemeState? fromJson(Map<String, dynamic> json) {
    try {
      final savedMode = json['mode']?.toString();
      for (final mode in ThemeMode.values) {
        if (mode.name == savedMode) return ThemeState(mode);
      }
      return ThemeState(
        json['light'] == true ? ThemeMode.light : ThemeMode.dark,
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(ThemeState state) {
    try {
      return {
        'mode': state.themeMode.name,
        'light': state.themeMode != ThemeMode.dark,
      };
    } catch (e) {
      return null;
    }
  }
}
