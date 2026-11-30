import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/settings_store.dart';

class Settings {
  const Settings({required this.darkMode, required this.pageSize, required this.nationalities});

  final bool darkMode;
  final int pageSize;
  final List<String> nationalities;

  Settings copyWith({bool? darkMode, int? pageSize, List<String>? nationalities}) => Settings(
    darkMode: darkMode ?? this.darkMode,
    pageSize: pageSize ?? this.pageSize,
    nationalities: nationalities ?? this.nationalities,
  );
}

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store) : super(_read(_store));

  final SettingsStore _store;

  static Settings _read(SettingsStore s) =>
      Settings(darkMode: s.darkMode, pageSize: s.pageSize, nationalities: s.nationalities);

  Future<void> setDarkMode(bool v) async {
    await _store.setDarkMode(v);
    emit(state.copyWith(darkMode: v));
  }

  Future<void> setPageSize(int v) async {
    await _store.setPageSize(v);
    emit(state.copyWith(pageSize: v));
  }

  Future<void> toggleNat(String nat) async {
    final list = [...state.nationalities];
    list.contains(nat) ? list.remove(nat) : list.add(nat);
    await _store.setNationalities(list);
    emit(state.copyWith(nationalities: list));
  }

  Future<void> reset() async {
    await _store.reset();
    emit(_read(_store));
  }
}
