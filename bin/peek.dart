// ignore_for_file: avoid_print
import 'dart:convert';

import 'package:http/http.dart' as http;

Future<void> main() async {
  final uri = Uri.https('randomuser.me', '/api/1.4/', {'results': '3', 'seed': 'lab12'});
  final res = await http.get(uri);
  print(res.statusCode);

  final json = jsonDecode(res.body) as Map<String, dynamic>;
  final people = json['results'] as List;
  print(people.length);
  for (final p in people) {
    print('${p['name']['first']}: ${p['location']['postcode'].runtimeType}');
  }
  print(json['info']);
}
