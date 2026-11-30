import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  final body = File('test/fixtures/people.json').readAsBytesSync();
  PeopleApi api() => PeopleApi(client: MockClient((_) async => http.Response.bytes(body, 200)));

  blocTest<PeopleCubit, PeopleState>(
    'load gives loading then loaded',
    build: () => PeopleCubit(api()),
    act: (c) => c.load(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleLoaded>()],
  );
}
