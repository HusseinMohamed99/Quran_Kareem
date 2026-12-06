import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moshaf_app/shared/settings/settings_store.dart';

class SettingsState {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.quranTextSize = SettingsStore.defaultQuranTextSize,
  });

  final ThemeMode themeMode;
  final double quranTextSize;

  SettingsState copyWith({
    ThemeMode? themeMode,
    double? quranTextSize,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      quranTextSize: quranTextSize ?? this.quranTextSize,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SettingsState &&
      other.themeMode == themeMode &&
      other.quranTextSize == quranTextSize;

  @override
  int get hashCode => Object.hash(themeMode, quranTextSize);
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    ThemeMode initialThemeMode = ThemeMode.system,
    double initialQuranTextSize = SettingsStore.defaultQuranTextSize,
  }) : super(
          SettingsState(
            themeMode: initialThemeMode,
            quranTextSize: SettingsStore.clampTextSize(initialQuranTextSize),
          ),
        );

  Future<void> load() async {
    final mode = await SettingsStore.loadThemeMode();
    final size = await SettingsStore.loadQuranTextSize();
    if (isClosed) return;
    emit(SettingsState(themeMode: mode, quranTextSize: size));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.themeMode == mode) return;
    emit(state.copyWith(themeMode: mode));
    await SettingsStore.saveThemeMode(mode);
  }

  Future<void> setQuranTextSize(double size) async {
    final clamped = SettingsStore.clampTextSize(size);
    if (state.quranTextSize == clamped) return;
    emit(state.copyWith(quranTextSize: clamped));
    await SettingsStore.saveQuranTextSize(clamped);
  }
}
