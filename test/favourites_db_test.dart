import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _makePerson(String uuid, String firstName) => Person(
      uuid: uuid,
      firstName: firstName,
      lastName: 'Tester',
      email: '$uuid@example.com',
      phone: '123456',
      city: 'London',
      country: 'United Kingdom',
      postcode: 'SW1A 1AA',
      nat: 'GB',
      age: 30,
      birthday: DateTime.utc(1995, 5, 10),
      latitude: 51.5074,
      longitude: -0.1278,
      idValue: null,
      thumbnail: 'https://example.com/$uuid-thumb.jpg',
      picture: 'https://example.com/$uuid-large.jpg',
    );

void main() {
  sqfliteFfiInit();
  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('all returns newest first and duplicate add keeps count at 2',
      () async {
    final first = _makePerson('u1', 'Alice');
    final second = _makePerson('u2', 'Bob');

    await db.add(first, savedAt: 100);
    await db.add(second, savedAt: 200);

    final list = await db.all();
    expect(list.map((p) => p.uuid).toList(), ['u2', 'u1']);
    expect(await db.count(), 2);

    await db.add(first, savedAt: 300);
    expect(await db.count(), 2);
  });

  test('isFavourite is false after remove', () async {
    final person = _makePerson('u1', 'Alice');
    await db.add(person, savedAt: 100);
    expect(await db.isFavourite('u1'), isTrue);

    await db.remove('u1');
    expect(await db.isFavourite('u1'), isFalse);
  });
}