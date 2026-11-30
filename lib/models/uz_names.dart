const _men = [
  'Jasur',
  'Sardor',
  'Bekzod',
  'Otabek',
  'Sherzod',
  'Dilshod',
  'Aziz',
  'Rustam',
  'Javohir',
  'Ulugbek',
  'Farrux',
  'Shoxrux',
  'Islom',
  'Temur',
  'Bobur',
  'Akmal',
  'Nodir',
  'Sanjar',
  'Doniyor',
  'Asilbek',
];

const _women = [
  'Dilnoza',
  'Madina',
  'Nilufar',
  'Gulnora',
  'Shahnoza',
  'Malika',
  'Zarina',
  'Sevara',
  'Kamola',
  'Mohira',
  'Nodira',
  'Feruza',
  'Dildora',
  'Laylo',
  'Munisa',
  'Gulruh',
  'Sabina',
  'Yulduz',
  'Mavluda',
  'Odina',
];

const _surnames = [
  'Karimov',
  'Rahimov',
  'Tursunov',
  'Yusupov',
  'Abdullayev',
  'Ismoilov',
  'Nazarov',
  'Sobirov',
  'Qodirov',
  'Mirzayev',
  'Ergashev',
  'Hasanov',
  'Toshmatov',
  'Aliyev',
  'Saidov',
  'Usmonov',
  'Jo\'rayev',
  'Xolmatov',
  'Norboyev',
  'Rasulov',
];

// same uuid always gives the same name, so it does not change after a restart
({String first, String last}) uzName(String uuid, String? gender) {
  final h = uuid.codeUnits.fold(7, (a, c) => (a * 31 + c) & 0x7fffffff);
  final female = gender == 'female';
  final first = (female ? _women : _men)[h % 20];
  final last = _surnames[(h ~/ 20) % 20];
  return (first: first, last: female ? '${last}a' : last);
}
