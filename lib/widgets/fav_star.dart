import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class FavStar extends StatelessWidget {
  const FavStar(this.person, {super.key});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final on = context.select<FavouritesCubit, bool>(
      (c) => switch (c.state) {
        FavLoaded(:final ids) => ids.contains(person.uuid),
        FavLoading() => false,
      },
    );
    return IconButton(
      icon: Icon(on ? Icons.star : Icons.star_border, color: on ? Colors.amber : null),
      onPressed: () => context.read<FavouritesCubit>().toggle(person),
    );
  }
}
