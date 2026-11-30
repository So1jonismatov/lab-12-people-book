import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/settings_cubit.dart';

const _nats = ['US', 'GB', 'FR', 'DE', 'ES', 'NL', 'DK', 'BR', 'CA', 'AU'];

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, s) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                value: s.darkMode,
                onChanged: cubit.setDarkMode,
              ),
              const SizedBox(height: 12),
              const Text('People per page'),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 10, label: Text('10')),
                  ButtonSegment(value: 20, label: Text('20')),
                  ButtonSegment(value: 50, label: Text('50')),
                ],
                selected: {s.pageSize},
                onSelectionChanged: (v) => cubit.setPageSize(v.first),
              ),
              const SizedBox(height: 16),
              const Text('Nationalities (none picked means all)'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final n in _nats)
                    FilterChip(
                      label: Text(n),
                      selected: s.nationalities.contains(n),
                      onSelected: (_) => cubit.toggleNat(n),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton(onPressed: cubit.reset, child: const Text('Reset')),
            ],
          );
        },
      ),
    );
  }
}
