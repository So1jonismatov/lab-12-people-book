import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('fixture gives three people with text postcode and double coords', () {
    final json = jsonDecode(File('test/fixtures/people.json').readAsStringSync());
    final page = PeoplePage.fromJson(json as Map<String, dynamic>);

    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);
    for (final p in page.people) {
      expect(p.postcode, isA<String>());
      expect(p.lat, isA<double>());
      expect(p.lng, isA<double>());
    }
  });

  test('number postcode and null id do not crash', () {
    final p = Person.fromJson({
      'name': {'first': 'Ann', 'last': 'Lee'},
      'location': {
        'city': 'Oslo',
        'country': 'Norway',
        'postcode': 12345,
        'coordinates': {'latitude': '-69.8246', 'longitude': '10.5'},
      },
      'email': 'ann@example.com',
      'login': {'uuid': 'abc'},
      'dob': {'date': '1990-01-02T00:00:00.000Z', 'age': 35},
      'phone': '123',
      'id': {'name': '', 'value': null},
      'picture': {'large': 'l', 'thumbnail': 't'},
      'nat': 'NO',
    });

    expect(p.postcode, '12345');
    expect(p.idValue, isNull);
    expect(p.lat, -69.8246);
  });
}
