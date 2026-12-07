import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('fixture parses three people with String postcode and double coordinates',
      () {
    final raw = File('test/fixtures/people.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final page = PeoplePage.fromJson(json);

    expect(page.people.length, 3);
    expect(page.seed, 'lab12');
    expect(page.page, 1);

    for (final person in page.people) {
      expect(person.postcode, isA<String>());
      expect(person.latitude, isA<double>());
      expect(person.longitude, isA<double>());
      expect(person.birthday, isA<DateTime>());
    }
  });

  test('hand-written map with int postcode and null id.value does not crash',
      () {
    final map = <String, dynamic>{
      'name': {'first': 'Ada', 'last': 'Lovelace'},
      'location': {
        'city': 'London',
        'country': 'United Kingdom',
        'postcode': 12345,
        'coordinates': {'latitude': '51.5074', 'longitude': '-0.1278'},
      },
      'email': 'ada@example.com',
      'login': {'uuid': 'uuid-123'},
      'dob': {'date': '1990-12-10T00:00:00.000Z', 'age': 35},
      'phone': '123-456-7890',
      'id': {'name': 'NINO', 'value': null},
      'picture': {
        'large': 'https://example.com/large.jpg',
        'thumbnail': 'https://example.com/thumb.jpg',
      },
      'nat': 'GB',
    };

    final person = Person.fromJson(map);

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, 51.5074);
    expect(person.longitude, -0.1278);
  });
}