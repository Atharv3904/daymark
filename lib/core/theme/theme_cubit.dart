import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Global theme mode controller synchronized with persisted Profile preferences.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  void setThemePreference(String preference) {
    switch (preference.toLowerCase()) {
      case 'light':
        emit(ThemeMode.light);
      case 'dark':
        emit(ThemeMode.dark);
      default:
        emit(ThemeMode.system);
    }
  }

  void resetToDefault() => emit(ThemeMode.system);
}
