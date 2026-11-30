# Lab 12 notes

## Part 1

- With `seed=lab12` both runs gave the same three people (Douglas, Ibralina, ایلیا). Without a seed every run was different and `info.seed` was a new random string. A seed makes paging possible (page 2 belongs to page 1) and makes tests repeatable.
- Nested two levels: `location.street`, `location.coordinates`. Number sent as text: `coordinates.latitude` (`"87.3217"`). Unique id: `login.uuid`.
- `results=20&nat=us,gb,nl`: US postcodes came as `int`, GB and NL as `String`. So one field has two types.
- `gender=female` with a seed was ignored: we still got men. The seed wins.
- `info` has no `total`, so we never know when the list ends. Load more can always be shown, it just asks for the next page.

## Part 2

- `"-69.8246" as double` throws a type error because it is a String. Use `double.parse(value.toString())`.
- Ignoring keys we do not need keeps the model small and safe. Passwords and hashes should never end up in our app or database.

## Part 3

- Retry keeps the seed because the user wants the same list that failed. Pull to refresh changes it because the user asks for new people.
- DummyJSON list gave a short product and the full one needed `/products/{id}`. randomuser.me sends the full person in the list and has no "get by id" call, so we just pass the `Person`.

## Part 4

- Theme: belongs, small flag. Login token: no, prefs are not encrypted, use secure storage. 500 favourites: no, prefs has no queries and loads everything into memory, use SQLite. Last seed: belongs, one small string.
- A misspelled key compiles fine. The getter reads a key nobody wrote, so the user just sees the default and thinks the setting was lost.
- On Android the file is `shared_prefs/FlutterSharedPreferences.xml`. It is XML, keys look like `flutter.page_size`.
- After uninstall and install all settings are gone, the app data is deleted with the app.

## Part 5

- Birthday is stored as `TEXT` in ISO 8601 (`toIso8601String`). It is readable and sorts correctly. lat/lng are `REAL`, id value is nullable `TEXT`.
- Search with the text inside the SQL string: `O'Brien` breaks the quote and SQLite throws a syntax error (and it is open to SQL injection). With `whereArgs` the value is sent apart from the SQL, so any character is just data. There is a test for this.
- After T16 the old phone still has the old table, because `onCreate` runs only when the file does not exist. Fix 1: uninstall the app (users lose all favourites). Fix 2: raise the version and use `onUpgrade` with `ALTER TABLE`. Only fix 2 is ok for real users.
- The API cannot give one person by id and every seed gives different people, so with only the uuid we could never show the favourite again, and never offline.
- `SELECT nat, COUNT(*) FROM favourites GROUP BY nat` on the database after the demo recording (two GB people starred):

  ```
  GB | 2
  ```

  Also checked: `PRAGMA user_version` = 2, `SELECT COUNT(*), AVG(age)` = `2 | 81.5`, and the note "Met at the conference" is on Dilshod Sobirov's row.
- Search with `'%$text%'` pasted into the SQL and `O'Brien`: `OperationalError near "Brien": syntax error`. With `?` it just returns 0 rows.
- Migration checked on the real app: made a version 1 file (no `note` column, one row), opened the app, and after it the file was version 2, had `note`, and the old row was still there. There is also a test for it.

## Running it

This laptop is Windows on ARM (Snapdragon). Google has no Android emulator for that, so the demo runs as the Windows build of the same app (sqflite uses its ffi version on desktop, see `main.dart`). The Android APK builds fine with `flutter build apk`. On Windows prefs are a JSON file in `%APPDATA%\com.example\people_book\shared_preferences.json` with keys like `flutter.page_size`. "Airplane mode" in the video is a firewall rule that blocks only this app.

Funny API detail: some Finnish people come with `id.value` = `"NaNNA418undefined"`, so the API itself has bugs.

`demo/people_book_demo_uz.mp4` is the screen recording (46 s).

randomuser.me has no Uzbek people, so the app gives everyone an Uzbek name picked from their uuid (`uz_names.dart`). The rest (city, photo, phone) is real API data.

## Checkpoint questions

1. **One person's trip.** `people_api.dart`: HTTP bytes -> `String` -> `Map<String, dynamic>` with `jsonDecode`. `people_page.dart` / `person.dart`: `Map` -> `Person` with `fromJson`. `people_cubit.dart`: `Person` inside `PeopleLoaded` state, drawn by `people_screen.dart`. Star tap -> `favourites_cubit.dart` `toggle` -> `favourites_db.dart` `add`: `Person.toMap()` -> row in `favourites`. After restart with no network: `main.dart` opens the db, `FavouritesCubit.load` -> `all()` -> rows (`Map<String, Object?>`) -> `Person.fromMap` -> `FavLoaded` state -> `favourites_screen.dart`.
2. **Three places.** Network: fresh people; it cannot store anything and needs internet. shared_preferences: theme, page size, nationalities, seed; small values, no need for tables, and the network cannot remember them. SQLite: favourites; many structured rows that we sort, search and count, which prefs cannot do and the API cannot keep.
3. **seed and page.** The seed picks the "list" and the page picks the part of that list. The app saves the seed so after a restart the user sees the same people, and Load more keeps going on the same list.
4. **onCreate / onUpgrade.** `onCreate` runs once, when the database file does not exist. `onUpgrade` runs when the file exists with a lower version than the code asks for. If the fix is reinstalling, the user loses all saved favourites and notes.
5. **`?` and constant keys.** `?` keeps values out of the SQL text, so a quote cannot break the query and no one can inject SQL. Constant keys stop typos: a misspelled key silently reads null and writes to a key nobody reads.
