import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/favourites_cubit.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FavouritesCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: BlocBuilder<FavouritesCubit, FavState>(
        builder: (context, state) => switch (state) {
          FavLoading() => const Center(child: CircularProgressIndicator()),
          FavLoaded(:final people, :final count, :final query) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextFormField(
                  initialValue: query,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search by name',
                    helperText: '$count saved',
                  ),
                  onChanged: cubit.search,
                ),
              ),
              Expanded(
                child: people.isEmpty
                    ? Center(child: Text(query.isEmpty ? 'No favourites yet' : 'No matches'))
                    : ListView.builder(
                        itemCount: people.length,
                        itemBuilder: (context, i) {
                          final p = people[i];
                          return Dismissible(
                            key: ValueKey(p.uuid),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 16),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (_) => cubit.remove(p.uuid),
                            child: PersonTile(
                              p,
                              note: p.note,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => DetailsScreen(p)),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        },
      ),
    );
  }
}
