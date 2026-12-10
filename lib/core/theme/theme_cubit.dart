import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/storage/theme_storage.dart';

/// Global theme mode controller synchronized with local cache and Profile preferences.
class ThemeCubit extends Cubit<ThemeMode> {
  final ThemeStorage? _themeStorage;

  ThemeCubit([this._themeStorage]) : super(ThemeMode.system);

  /// Hydrates the persisted theme preference before [runApp], falling back
  /// safely to [ThemeMode.system] on missing or unreadable storage.
  Future<void> hydrate() async {
    try {
      final String? stored = await _themeStorage?.getThemePreference();
      if (stored != null && stored.isNotEmpty) {
        emit(_mapPreference(stored));
      }
    } catch (_) {
      emit(ThemeMode.system);
    }
  }

  Future<void> setThemePreference(String preference) async {
    final String normalized = preference.toLowerCase();
    emit(_mapPreference(normalized));
    try {
      await _themeStorage?.saveThemePreference(
        normalized == 'light' || normalized == 'dark' ? normalized : 'system',
      );
    } catch (_) {
      // Ignore storage write errors so UI theme update remains responsive.
    }
  }

  Future<void> resetToDefault() async {
    emit(ThemeMode.system);
    try {
      await _themeStorage?.clearThemePreference();
    } catch (_) {
      // Ignore storage delete errors during sign-out/reset.
    }
  }

  static ThemeMode _mapPreference(String preference) {
    switch (preference.toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
