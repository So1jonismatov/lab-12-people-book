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

  String get fullName => '$firstName $lastName';

  factory Person.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as Map<String, dynamic>;
    final loc = json['location'] as Map<String, dynamic>;
    final pic = json['picture'] as Map<String, dynamic>;
    final dob = json['dob'] as Map<String, dynamic>;
    final coords = loc['coordinates'] as Map<String, dynamic>;
    final id = json['id'] as Map<String, dynamic>?;

    return Person(
      uuid: (json['login'] as Map<String, dynamic>)['uuid'] as String,
      firstName: name['first'] as String,
      lastName: name['last'] as String,
      email: json['email'] as String,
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
