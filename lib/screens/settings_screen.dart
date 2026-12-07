import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _pageSizes = [10, 20, 50];
  static const _natCodes = ['au', 'ca', 'de', 'dk', 'es', 'fr', 'gb', 'us'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                value: state.darkMode,
                onChanged: (value) {
                  context.read<SettingsCubit>().setDarkMode(value);
                },
              ),
              const SizedBox(height: 16),
              Text(
                'People per page',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _pageSizes.map((size) {
                  return ChoiceChip(
                    label: Text('$size'),
                    selected: state.pageSize == size,
                    onSelected: (_) {
                      context.read<SettingsCubit>().setPageSize(size);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text(
                'Nationalities (empty means all)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _natCodes.map((code) {
                  return FilterChip(
                    label: Text(code.toUpperCase()),
                    selected: state.nationalities.contains(code),
                    onSelected: (_) {
                      context.read<SettingsCubit>().toggleNationality(code);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              OutlinedButton(
                onPressed: () async {
                  final shouldReloadManually =
                      state.pageSize == 20 && state.nationalities.isEmpty;
                  await context.read<SettingsCubit>().reset();
                  if (shouldReloadManually && context.mounted) {
                    context.read<PeopleCubit>().load();
                  }
                },
                child: const Text('Reset'),
              ),
            ],
          );
        },
      ),
    );
  }
}