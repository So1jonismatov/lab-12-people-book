import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kDark = 'dark_mode';
  static const _kPageSize = 'page_size';
  static const _kNats = 'nationalities';
  static const _kSeed = 'seed';

  bool get darkMode => _prefs.getBool(_kDark) ?? false;
  Future<void> setDarkMode(bool v) => _prefs.setBool(_kDark, v);

  int get pageSize => _prefs.getInt(_kPageSize) ?? 20;
  Future<void> setPageSize(int v) => _prefs.setInt(_kPageSize, v);

  // empty list means all nationalities
  List<String> get nationalities => _prefs.getStringList(_kNats) ?? const [];
  Future<void> setNationalities(List<String> v) => _prefs.setStringList(_kNats, v);

  String get seed {
    final saved = _prefs.getString(_kSeed);
    if (saved != null) return saved;
    final fresh = DateTime.now().millisecondsSinceEpoch.toString();
    _prefs.setString(_kSeed, fresh);
    return fresh;
  }

  Future<void> setSeed(String v) => _prefs.setString(_kSeed, v);

  Future<void> reset() async {
    for (final k in [_kDark, _kPageSize, _kNats, _kSeed]) {
      await _prefs.remove(k);
    }
  }
}
