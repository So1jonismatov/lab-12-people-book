import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person person(String uuid, String first) => Person(
  uuid: uuid,
  firstName: first,
  lastName: 'Test',
  email: '$first@example.com',
  phone: '123',
  city: 'Leeds',
  country: 'United Kingdom',
  postcode: 'LS1',
  nat: 'GB',
  age: 30,
  thumbnail: 't',
  picture: 'p',
  birthday: DateTime(1995, 5, 1),
  lat: 1.5,
  lng: -2.5,
);

void main() {
  sqfliteFfiInit();
  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
  });
  tearDown(() => db.close());

  test('newest first and no duplicates', () async {
    final amy = person('1', 'Amy');
    await db.add(amy, savedAt: DateTime(2026, 1, 1));
    await db.add(person('2', 'Bob'), savedAt: DateTime(2026, 1, 2));

    final all = await db.all();
    expect(all.map((p) => p.firstName), ['Bob', 'Amy']);

    await db.add(amy);
    expect(await db.count(), 2);
  });

  test('removed person is not a favourite', () async {
    await db.add(person('1', 'Amy'));
    await db.remove('1');

    expect(await db.isFavourite('1'), false);
  });

  test('upgrade from version 1 keeps rows and adds note', () async {
    final path = '${Directory.systemTemp.createTempSync().path}/v1.db';
    final old = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE favourites (
            uuid TEXT PRIMARY KEY, first_name TEXT NOT NULL, last_name TEXT NOT NULL,
            email TEXT NOT NULL, phone TEXT NOT NULL, city TEXT NOT NULL,
            country TEXT NOT NULL, postcode TEXT NOT NULL, nat TEXT NOT NULL,
            age INTEGER NOT NULL, thumbnail TEXT NOT NULL, picture TEXT NOT NULL,
            birthday TEXT NOT NULL, lat REAL NOT NULL, lng REAL NOT NULL,
            id_value TEXT, saved_at INTEGER NOT NULL
          )'''),
      ),
    );
    final row = person('1', 'Amy').toMap()..remove('note');
    await old.insert('favourites', {...row, 'saved_at': 1});
    await old.close();

    final v2 = await FavouritesDb.open(factory: databaseFactoryFfi, path: path);
    await v2.updateNote('1', 'hello');
    final all = await v2.all();
    await v2.close();

    expect(all.single.note, 'hello');
  });

  test('search finds names with a quote safely', () async {
    await db.add(person('1', "O'Brien"));
    await db.add(person('2', 'Bob'));

    final found = await db.search("O'Br");
    expect(found.single.uuid, '1');
  });
}
