import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('empty store gives defaults', () async {
    final s = SettingsStore(await SharedPreferences.getInstance());

    expect(s.darkMode, false);
    expect(s.pageSize, 20);
    expect(s.nationalities, isEmpty);
  });

  test('saved values are read back by a new store', () async {
    final a = SettingsStore(await SharedPreferences.getInstance());
    await a.setPageSize(50);
    await a.setNationalities(['US', 'FR']);
    final seed = a.seed;

    final b = SettingsStore(await SharedPreferences.getInstance());
    expect(b.pageSize, 50);
    expect(b.nationalities, ['US', 'FR']);
    expect(b.seed, seed);
  });
}
