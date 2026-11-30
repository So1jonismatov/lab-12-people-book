import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // sqflite has no plugin on desktop, so use the ffi one there
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  final prefs = await SharedPreferences.getInstance();
  final db = await FavouritesDb.open();
  runApp(App(settings: SettingsStore(prefs), db: db));
}

class App extends StatelessWidget {
  const App({super.key, required this.settings, required this.db});

  final SettingsStore settings;
  final FavouritesDb db;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => PeopleApi()),
        RepositoryProvider.value(value: settings),
        RepositoryProvider.value(value: db),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (c) => SettingsCubit(c.read<SettingsStore>())),
          BlocProvider(
            create: (c) => PeopleCubit(c.read<PeopleApi>(), c.read<SettingsStore>())..load(),
          ),
          BlocProvider(create: (c) => FavouritesCubit(c.read<FavouritesDb>())..load()),
        ],
        child: BlocBuilder<SettingsCubit, Settings>(
          builder: (context, s) => MaterialApp(
            title: 'People Book',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(colorSchemeSeed: Colors.teal),
            darkTheme: ThemeData(colorSchemeSeed: Colors.teal, brightness: Brightness.dark),
            themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const PeopleScreen(),
          ),
        ),
      ),
    );
  }
}
