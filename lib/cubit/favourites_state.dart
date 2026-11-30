import '../models/person.dart';

sealed class FavState {
  const FavState();
}

final class FavLoading extends FavState {
  const FavLoading();
}

final class FavLoaded extends FavState {
  const FavLoaded(this.people, {required this.ids, required this.count, this.query = ''});
  final List<Person> people;
  final Set<String> ids;
  final int count;
  final String query;

  Person? byId(String uuid) => people.where((p) => p.uuid == uuid).firstOrNull;
}
