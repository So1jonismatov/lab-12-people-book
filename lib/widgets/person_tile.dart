import 'package:material_ui/material_ui.dart';

import '../models/person.dart';

class Avatar extends StatelessWidget {
  const Avatar(this.url, {super.key, this.size = 40});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Icon(Icons.person, size: size),
      ),
    );
  }
}

class PersonTile extends StatelessWidget {
  const PersonTile(this.person, {super.key, this.onTap, this.trailing});

  final Person person;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Avatar(person.thumbnail),
      title: Text(person.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
