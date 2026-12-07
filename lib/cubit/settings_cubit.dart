import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/settings_store.dart';

@immutable
class Settings {
  const Settings({
    required this.darkMode,
    required this.pageSize,
    required this.nationalities,
  });

  final bool darkMode;
  final int pageSize;
  final List<String> nationalities;

  Settings copyWith({
    bool? darkMode,
    int? pageSize,
    List<String>? nationalities,
  }) {
    return Settings(
      darkMode: darkMode ?? this.darkMode,
      pageSize: pageSize ?? this.pageSize,
      nationalities: nationalities ?? this.nationalities,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Settings &&
          runtimeType == other.runtimeType &&
          darkMode == other.darkMode &&
          pageSize == other.pageSize &&
          listEquals(nationalities, other.nationalities);

  @override
  int get hashCode =>
      Object.hash(darkMode, pageSize, Object.hashAll(nationalities));
}

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store)
      : super(
          Settings(
            darkMode: _store.darkMode,
            pageSize: _store.pageSize,
            nationalities: _store.nationalities,
          ),
        );

  final SettingsStore _store;

  Future<void> setDarkMode(bool value) async {
    await _store.setDarkMode(value);
    emit(state.copyWith(darkMode: value));
  }

  Future<void> setPageSize(int value) async {
    await _store.setPageSize(value);
    emit(state.copyWith(pageSize: value));
  }

  Future<void> toggleNationality(String code) async {
    final updated = List<String>.from(state.nationalities);
    if (updated.contains(code)) {
      updated.remove(code);
    } else {
      updated.add(code);
    }
    await _store.setNationalities(updated);
    emit(state.copyWith(nationalities: updated));
  }

  Future<void> reset() async {
    await _store.reset();
    emit(
      Settings(
        darkMode: _store.darkMode,
        pageSize: _store.pageSize,
        nationalities: _store.nationalities,
      ),
    );
  }
}