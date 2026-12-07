import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../widgets/person_tile.dart';
import 'favourites_screen.dart';
import 'person_detail_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const FavouritesScreen(),
                ),
              );
            },
            child: const Text('Favourites'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
            child: const Text('Settings'),
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) {
          return switch (state) {
            PeopleLoading() => const Center(child: CircularProgressIndicator()),
            PeopleError(:final message, :final seed) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(message, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () =>
                            context.read<PeopleCubit>().load(seed: seed),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            PeopleLoaded(:final people, :final loadingMore) => RefreshIndicator(
                onRefresh: () => context.read<PeopleCubit>().refresh(),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: people.length + 1,
                  separatorBuilder: (_, index) {
                    if (index >= people.length - 1) {
                      return const SizedBox.shrink();
                    }
                    return const Divider(height: 1);
                  },
                  itemBuilder: (context, index) {
                    if (index == people.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: loadingMore
                              ? const CircularProgressIndicator()
                              : OutlinedButton(
                                  onPressed: () =>
                                      context.read<PeopleCubit>().loadMore(),
                                  child: Text(
                                    'Load more (${people.length} shown)',
                                  ),
                                ),
                        ),
                      );
                    }
                    final person = people[index];
                    return PersonTile(
                      person: person,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PersonDetailScreen(person: person),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          };
        },
      ),
    );
  }
}