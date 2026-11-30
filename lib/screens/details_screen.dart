import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../widgets/fav_star.dart';
import '../widgets/person_tile.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen(this.person, {super.key});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final p = person;
    final b = p.birthday;
    final bday =
        '${b.year}-${b.month.toString().padLeft(2, '0')}-${b.day.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(title: Text(p.fullName), actions: [FavStar(p)]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: Avatar(p.picture, size: 140)),
          const SizedBox(height: 12),
          Center(child: Text(p.fullName, style: Theme.of(context).textTheme.headlineSmall)),
          const SizedBox(height: 12),
          ListTile(leading: const Icon(Icons.email), title: Text(p.email)),
          ListTile(leading: const Icon(Icons.phone), title: Text(p.phone)),
          ListTile(
            leading: const Icon(Icons.home),
            title: Text('${p.city}, ${p.country} ${p.postcode}'),
          ),
          ListTile(leading: const Icon(Icons.cake), title: Text('$bday (${p.age} years)')),
          ListTile(leading: const Icon(Icons.place), title: Text('${p.lat}, ${p.lng}')),
          if (p.idValue != null)
            ListTile(leading: const Icon(Icons.badge), title: Text(p.idValue!)),
          BlocBuilder<FavouritesCubit, FavState>(
            builder: (context, state) {
              final saved = state is FavLoaded ? state.byId(p.uuid) : null;
              if (saved == null) return const SizedBox.shrink();
              return ListTile(
                leading: const Icon(Icons.note),
                title: Text(saved.note?.isNotEmpty == true ? saved.note! : 'Add a note'),
                trailing: const Icon(Icons.edit),
                onTap: () => _editNote(context, saved),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _editNote(BuildContext context, Person saved) async {
    final ctrl = TextEditingController(text: saved.note);
    final cubit = context.read<FavouritesCubit>();
    final text = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Note'),
        content: TextField(controller: ctrl, autofocus: true, maxLength: 120),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, ctrl.text), child: const Text('Save')),
        ],
      ),
    );
    if (text != null) await cubit.saveNote(saved.uuid, text.trim());
  }
}
