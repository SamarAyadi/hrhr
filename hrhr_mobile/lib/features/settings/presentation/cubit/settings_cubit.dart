import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/storage_service.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(SettingsInitial());

  void load() {
    final lang = StorageService().language ?? 'en';
    final modeStr = StorageService().themeModeString ?? 'system';
    emit(SettingsLoaded(language: lang, themeMode: _modeFromStr(modeStr)));
  }

  Future<void> setLanguage(String lang) async {
    await StorageService().setLanguage(lang);
    if (!isClosed && state is SettingsLoaded) {
      emit((state as SettingsLoaded).copyWith(language: lang));
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await StorageService().setThemeModeString(_modeToStr(mode));
    if (!isClosed && state is SettingsLoaded) {
      emit((state as SettingsLoaded).copyWith(themeMode: mode));
    }
  }

  Future<void> logout() => StorageService().clearSession();

  static ThemeMode _modeFromStr(String s) => switch (s) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  static String _modeToStr(ThemeMode m) => switch (m) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        _ => 'system',
      };
}
