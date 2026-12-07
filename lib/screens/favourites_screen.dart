import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../widgets/person_tile.dart';
import 'person_detail_screen.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final totalCount = state is FavouritesLoaded ? state.totalCount : 0;

        return Scaffold(
          appBar: AppBar(
            title: Text('Favourites ($totalCount)'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search by first or last name',
                    border: const OutlineInputBorder(),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              context.read<FavouritesCubit>().search('');
                            },
                          ),
                  ),
                  onChanged: (value) {
                    context.read<FavouritesCubit>().search(value);
                  },
                ),
              ),
              Expanded(
                child: switch (state) {
                  FavouritesLoading() =>
                    const Center(child: CircularProgressIndicator()),
                  FavouritesLoaded(:final people) when people.isEmpty =>
                    const Center(child: Text('No favourites yet')),
                  FavouritesLoaded(:final people) => ListView.separated(
                      itemCount: people.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final person = people[index];
                        return Dismissible(
                          key: ValueKey(person.uuid),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 16),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          onDismissed: (_) {
                            context
                                .read<FavouritesCubit>()
                                .remove(person.uuid);
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              PersonTile(
                                person: person,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PersonDetailScreen(person: person),
                                    ),
                                  );
                                },
                              ),
                              if (person.note != null &&
                                  person.note!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    72,
                                    0,
                                    16,
                                    8,
                                  ),
                                  child: Text(
                                    person.note!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}