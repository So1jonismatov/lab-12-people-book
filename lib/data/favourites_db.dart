import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/person.dart';

class FavouritesDb {
  FavouritesDb(this._db);

  final Database _db;
  static const _table = 'favourites';

  static Future<FavouritesDb> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(
      path ?? join(await f.getDatabasesPath(), 'people_book.db'),
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE $_table (
            uuid       TEXT PRIMARY KEY,
            first_name TEXT NOT NULL,
            last_name  TEXT NOT NULL,
            email      TEXT NOT NULL,
            phone      TEXT NOT NULL,
            city       TEXT NOT NULL,
            country    TEXT NOT NULL,
            postcode   TEXT NOT NULL,
            nat        TEXT NOT NULL,
            age        INTEGER NOT NULL,
            thumbnail  TEXT NOT NULL,
            picture    TEXT NOT NULL,
            birthday   TEXT NOT NULL,
            lat        REAL NOT NULL,
            lng        REAL NOT NULL,
            id_value   TEXT,
            saved_at   INTEGER NOT NULL,
            note       TEXT
          )'''),
        // phones that already have version 1 just get the new column
        onUpgrade: (db, from, _) async {
          if (from < 2) await db.execute('ALTER TABLE $_table ADD COLUMN note TEXT');
        },
      ),
    );
    return FavouritesDb(db);
  }

  Future<void> add(Person p, {DateTime? savedAt}) => _db.insert(_table, {
    ...p.toMap(),
    'saved_at': (savedAt ?? DateTime.now()).millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<List<Person>> all() async {
    final rows = await _db.query(_table, orderBy: 'saved_at DESC');
    return rows.map(Person.fromMap).toList();
  }

  Future<List<Person>> search(String text) async {
    final q = '%$text%';
    final rows = await _db.query(
      _table,
      where: 'first_name LIKE ? OR last_name LIKE ?',
      whereArgs: [q, q],
      orderBy: 'saved_at DESC',
    );
    return rows.map(Person.fromMap).toList();
  }

  Future<bool> isFavourite(String uuid) async {
    final rows = await _db.query(_table, columns: ['uuid'], where: 'uuid = ?', whereArgs: [uuid]);
    return rows.isNotEmpty;
  }

  Future<int> count() async =>
      Sqflite.firstIntValue(await _db.rawQuery('SELECT COUNT(*) FROM $_table')) ?? 0;

  Future<void> updateNote(String uuid, String note) =>
      _db.update(_table, {'note': note}, where: 'uuid = ?', whereArgs: [uuid]);

  Future<void> remove(String uuid) => _db.delete(_table, where: 'uuid = ?', whereArgs: [uuid]);

  Future<void> close() => _db.close();
}
