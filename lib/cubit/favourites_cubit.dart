import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded(
    this.people,
    this.uuids, {
    required this.totalCount,
    this.query = '',
  });

  final List<Person> people;
  final Set<String> uuids;
  final int totalCount;
  final String query;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());
  final FavouritesDb _db;

  String _query = '';

  Future<void> load({String? query}) async {
    if (query != null) {
      _query = query;
    }
    final allPeople = await _db.all();
    final uuids = allPeople.map((p) => p.uuid).toSet();
    final total = await _db.count();
    final trimmed = _query.trim();
    final visible = trimmed.isEmpty ? allPeople : await _db.search(trimmed);
    if (isClosed) return;
    emit(
      FavouritesLoaded(
        visible,
        uuids,
        totalCount: total,
        query: _query,
      ),
    );
  }

  Future<void> toggle(Person person) async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load();
  }

  Future<void> search(String query) => load(query: query);

  Future<void> updateNote(String uuid, String note) async {
    await _db.updateNote(uuid, note);
    await load();
  }
}