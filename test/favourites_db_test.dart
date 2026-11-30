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

  test('search finds names with a quote safely', () async {
    await db.add(person('1', "O'Brien"));
    await db.add(person('2', 'Bob'));

    final found = await db.search("O'Br");
    expect(found.single.uuid, '1');
  });
}
