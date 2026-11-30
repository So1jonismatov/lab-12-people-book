import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';
import 'favourites_state.dart';

export 'favourites_state.dart';

class FavouritesCubit extends Cubit<FavState> {
  FavouritesCubit(this._db) : super(const FavLoading());

  final FavouritesDb _db;
  String _query = '';

  // ids always come from the full list so stars stay right while searching
  Future<void> load() async {
    final all = await _db.all();
    final shown = _query.isEmpty ? all : await _db.search(_query);
    final count = await _db.count();
    if (isClosed) return;
    emit(FavLoaded(shown, ids: {for (final p in all) p.uuid}, count: count, query: _query));
  }

  Future<void> search(String text) {
    _query = text.trim();
    return load();
  }

  Future<void> toggle(Person p) async {
    if (await _db.isFavourite(p.uuid)) {
      await _db.remove(p.uuid);
    } else {
      await _db.add(p);
    }
    await load();
  }

  // drop it from the screen right away, swipe to delete needs that
  Future<void> remove(String uuid) async {
    if (state case FavLoaded s) {
      emit(
        FavLoaded(
          s.people.where((p) => p.uuid != uuid).toList(),
          ids: {...s.ids}..remove(uuid),
          count: s.count - 1,
          query: s.query,
        ),
      );
    }
    await _db.remove(uuid);
    await load();
  }

  Future<void> saveNote(String uuid, String note) async {
    await _db.updateNote(uuid, note);
    await load();
  }
}
