import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'cubit/people_cubit.dart';
import 'data/people_api.dart';
import 'screens/people_screen.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => PeopleApi(),
      child: MaterialApp(
        title: 'People Book',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.teal),
        home: BlocProvider(
          create: (c) => PeopleCubit(c.read<PeopleApi>())..load(),
          child: const PeopleScreen(),
        ),
      ),
    );
  }
}
