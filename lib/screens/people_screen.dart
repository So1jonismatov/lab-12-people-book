import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/people_cubit.dart';
import '../widgets/error_view.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('People')),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) {
          final cubit = context.read<PeopleCubit>();
          return switch (state) {
            PeopleLoading() => const Center(child: CircularProgressIndicator()),
            PeopleError(:final message, :final seed) =>
              ErrorView(message, onRetry: () => cubit.load(seed: seed)),
            PeopleLoaded(:final people, :final loadingMore) => RefreshIndicator(
                onRefresh: cubit.refresh,
                child: ListView.separated(
                  itemCount: people.length + 1,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    if (i == people.length) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: OutlinedButton(
                          onPressed: loadingMore ? null : cubit.loadMore,
                          child: loadingMore
                              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : Text('Load more (${people.length} shown)'),
                        ),
                      );
                    }
                    final p = people[i];
                    return PersonTile(
                      p,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => DetailsScreen(p)),
                      ),
                    );
                  },
                ),
              ),
          };
        },
      ),
    );
  }
}
