import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import '../data/settings_store.dart';
import 'people_state.dart';

export 'people_state.dart';

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api, this._settings) : super(const PeopleLoading());

  final PeopleApi _api;
  final SettingsStore _settings;

  Future<void> load({String? seed}) async {
    emit(const PeopleLoading());
    final s = seed ?? _settings.seed;
    try {
      final page = await _api.getPeople(
        seed: s,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed) return;
      emit(PeopleLoaded(page.people, seed: page.seed, page: page.page));
    } on ApiException catch (e) {
      if (!isClosed) emit(PeopleError(e.message, s));
    }
  }

  // a new seed means a new set of people, so remember it
  Future<void> refresh() async {
    final seed = DateTime.now().millisecondsSinceEpoch.toString();
    await _settings.setSeed(seed);
    await load(seed: seed);
  }

  Future<void> loadMore() async {
    final cur = state;
    if (cur is! PeopleLoaded || cur.loadingMore) return;

    emit(PeopleLoaded(cur.people, seed: cur.seed, page: cur.page, loadingMore: true));
    try {
      final next = await _api.getPeople(
        seed: cur.seed,
        page: cur.page + 1,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed) return;
      emit(PeopleLoaded([...cur.people, ...next.people], seed: cur.seed, page: next.page));
    } on ApiException {
      if (!isClosed) emit(PeopleLoaded(cur.people, seed: cur.seed, page: cur.page));
    }
  }
}
