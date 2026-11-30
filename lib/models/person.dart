import 'uz_names.dart';

class Person {
  const Person({
    required this.uuid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.city,
    required this.country,
    required this.postcode,
    required this.nat,
    required this.age,
    required this.thumbnail,
    required this.picture,
    required this.birthday,
    required this.lat,
    required this.lng,
    this.idValue,
    this.note,
  });

  final String uuid;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String city;
  final String country;
  final String postcode;
  final String nat;
  final int age;
  final String thumbnail;
  final String picture;
  final DateTime birthday;
  final double lat;
  final double lng;
  final String? idValue;
  final String? note;

  String get fullName => '$firstName $lastName';

  Map<String, Object?> toMap() => {
    'uuid': uuid,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'phone': phone,
    'city': city,
    'country': country,
    'postcode': postcode,
    'nat': nat,
    'age': age,
    'thumbnail': thumbnail,
    'picture': picture,
    // sqlite has no date type, so we keep ISO text
    'birthday': birthday.toIso8601String(),
    'lat': lat,
    'lng': lng,
    'id_value': idValue,
    'note': note,
  };

  factory Person.fromMap(Map<String, Object?> row) => Person(
    uuid: row['uuid'] as String,
    firstName: row['first_name'] as String,
    lastName: row['last_name'] as String,
    email: row['email'] as String,
    phone: row['phone'] as String,
    city: row['city'] as String,
    country: row['country'] as String,
    postcode: row['postcode'] as String,
    nat: row['nat'] as String,
    age: row['age'] as int,
    thumbnail: row['thumbnail'] as String,
    picture: row['picture'] as String,
    birthday: DateTime.parse(row['birthday'] as String),
    lat: (row['lat'] as num).toDouble(),
    lng: (row['lng'] as num).toDouble(),
    idValue: row['id_value'] as String?,
    note: row['note'] as String?,
  );

  factory Person.fromJson(Map<String, dynamic> json) {
    final loc = json['location'] as Map<String, dynamic>;
    final pic = json['picture'] as Map<String, dynamic>;
    final dob = json['dob'] as Map<String, dynamic>;
    final coords = loc['coordinates'] as Map<String, dynamic>;
    final id = json['id'] as Map<String, dynamic>?;
    final uuid = (json['login'] as Map<String, dynamic>)['uuid'] as String;
    // the api has no uzbek people, so we give everyone an uzbek name
    final uz = uzName(uuid, json['gender'] as String?);

    return Person(
      uuid: uuid,
      firstName: uz.first,
      lastName: uz.last,
      email: '${uz.first}.${uz.last}@example.com'.toLowerCase().replaceAll("'", ''),
      phone: json['phone'] as String,
      city: loc['city'] as String,
      country: loc['country'] as String,
      // postcode is a number for some countries and text for others
      postcode: loc['postcode'].toString(),
      nat: json['nat'] as String,
      age: dob['age'] as int,
      thumbnail: pic['thumbnail'] as String,
      picture: pic['large'] as String,
      birthday: DateTime.parse(dob['date'] as String),
      // coordinates come as text like "-69.8246"
      lat: double.parse(coords['latitude'].toString()),
      lng: double.parse(coords['longitude'].toString()),
      idValue: id?['value'] as String?,
    );
  }
}
