import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import 'people_state.dart';

export 'people_state.dart';

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api) : super(const PeopleLoading());

  final PeopleApi _api;

  Future<void> load({String seed = 'lab12'}) async {
    emit(const PeopleLoading());
    try {
      final page = await _api.getPeople(seed: seed);
      if (isClosed) return;
      emit(PeopleLoaded(page.people, seed: page.seed, page: page.page));
    } on ApiException catch (e) {
      if (!isClosed) emit(PeopleError(e.message, seed));
    }
  }

  Future<void> refresh() => load(seed: DateTime.now().millisecondsSinceEpoch.toString());

  Future<void> loadMore() async {
    final cur = state;
    if (cur is! PeopleLoaded || cur.loadingMore) return;

    emit(PeopleLoaded(cur.people, seed: cur.seed, page: cur.page, loadingMore: true));
    try {
      final next = await _api.getPeople(seed: cur.seed, page: cur.page + 1);
      if (isClosed) return;
      emit(PeopleLoaded([...cur.people, ...next.people], seed: cur.seed, page: next.page));
    } on ApiException {
      if (!isClosed) emit(PeopleLoaded(cur.people, seed: cur.seed, page: cur.page));
    }
  }
}
