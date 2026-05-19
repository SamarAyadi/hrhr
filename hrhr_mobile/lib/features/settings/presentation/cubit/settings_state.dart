import 'package:flutter/material.dart';

abstract class SettingsState {}

class SettingsInitial extends SettingsState {}

class SettingsLoaded extends SettingsState {
  SettingsLoaded({
    required this.language,
    required this.themeMode,
  });

  /// ISO code: 'en' | 'fr' | 'ar'
  final String language;
  final ThemeMode themeMode;

  SettingsLoaded copyWith({String? language, ThemeMode? themeMode}) =>
      SettingsLoaded(
        language: language ?? this.language,
        themeMode: themeMode ?? this.themeMode,
      );
}
