import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonDetailScreen extends StatelessWidget {
  const PersonDetailScreen({super.key, required this.person});

  final Person person;

  String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final isFav =
            state is FavouritesLoaded && state.uuids.contains(person.uuid);
        String? savedNote = person.note;
        if (state is FavouritesLoaded) {
          for (final item in state.people) {
            if (item.uuid == person.uuid) {
              savedNote = item.note;
              break;
            }
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(person.fullName),
            actions: [
              IconButton(
                icon: Icon(
                  isFav ? Icons.star : Icons.star_border,
                  color: isFav ? Colors.amber : null,
                ),
                onPressed: () =>
                    context.read<FavouritesCubit>().toggle(person),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    person.picture,
                    width: 180,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 180,
                        height: 180,
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        child: const Icon(Icons.person, size: 72),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  person.fullName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.email),
                title: const Text('Email'),
                subtitle: Text(person.email),
              ),
              ListTile(
                leading: const Icon(Icons.phone),
                title: const Text('Phone'),
                subtitle: Text(person.phone),
              ),
              ListTile(
                leading: const Icon(Icons.location_on),
                title: const Text('Address'),
                subtitle: Text(
                  '${person.city}, ${person.country} ${person.postcode} (${person.nat})',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.cake),
                title: const Text('Birthday'),
                subtitle: Text(
                  '${_formatDate(person.birthday)} (Age ${person.age})',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.explore),
                title: const Text('Coordinates'),
                subtitle: Text('${person.latitude}, ${person.longitude}'),
              ),
              if (person.idValue != null)
                ListTile(
                  leading: const Icon(Icons.badge),
                  title: const Text('ID'),
                  subtitle: Text(person.idValue!),
                ),
              if (isFav) ...[
                const Divider(height: 32),
                _NoteSection(
                  uuid: person.uuid,
                  initialNote: savedNote ?? '',
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _NoteSection extends StatefulWidget {
  const _NoteSection({
    required this.uuid,
    required this.initialNote,
  });

  final String uuid;
  final String initialNote;

  @override
  State<_NoteSection> createState() => _NoteSectionState();
}

class _NoteSectionState extends State<_NoteSection> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote);
  }

  @override
  void didUpdateWidget(covariant _NoteSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialNote != widget.initialNote &&
        _controller.text != widget.initialNote) {
      _controller.text = widget.initialNote;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Favourite note',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          maxLines: 3,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Write a short note...',
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () async {
            await context
                .read<FavouritesCubit>()
                .updateNote(widget.uuid, _controller.text.trim());
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Note saved')),
            );
          },
          child: const Text('Save note'),
        ),
      ],
    );
  }
}