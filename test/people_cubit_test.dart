import 'dart:io';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixture = File('test/fixtures/people.json').readAsStringSync();
  late SettingsStore settings;

  blocTest<PeopleCubit, PeopleState>(
    'load emits PeopleLoading then PeopleLoaded',
    setUp: () async {
      SharedPreferences.setMockInitialValues({'seed': 'lab12'});
      final prefs = await SharedPreferences.getInstance();
      settings = SettingsStore(prefs);
    },
    build: () {
      final client = MockClient((request) async {
        return http.Response(fixture, 200);
      });
      return PeopleCubit(PeopleApi(client: client), settings);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<PeopleLoading>(),
      isA<PeopleLoaded>(),
    ],
  );
}