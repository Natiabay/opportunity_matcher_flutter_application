import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scholarpath/core/constants/app_constants.dart';
import 'package:scholarpath/features/profile/presentation/providers/profile_setup_provider.dart';
import 'package:scholarpath/shared/widgets/sp_button.dart';

class ProfileSetupStep2Page extends ConsumerStatefulWidget {
  const ProfileSetupStep2Page({super.key});

  @override
  ConsumerState<ProfileSetupStep2Page> createState() =>
      _ProfileSetupStep2PageState();
}

class _ProfileSetupStep2PageState extends ConsumerState<ProfileSetupStep2Page> {
  late Set<String> _selectedTypes;
  late Set<String> _selectedCountries;
  late double _englishLevel;
  late double _frenchLevel;
  late bool _includeEthiopian;

  static const _levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

  @override
  void initState() {
    super.initState();
    final setup = ref.read(profileSetupProvider);
    _selectedTypes = Set.from(setup.opportunityTypes);
    _selectedCountries = Set.from(setup.preferredCountries);
    _englishLevel = _levels
        .indexOf(setup.languages['english'] ?? 'B2')
        .clamp(0, 5)
        .toDouble();
    _frenchLevel = _levels
        .indexOf(setup.languages['french'] ?? 'A1')
        .clamp(0, 5)
        .toDouble();
    _includeEthiopian = setup.includeEthiopian;
  }

  void _next() {
    ref.read(profileSetupProvider.notifier).updateStep2(
          opportunityTypes: _selectedTypes,
          preferredCountries: _selectedCountries,
          languages: {
            'english': _levels[_englishLevel.round().clamp(0, 5)],
            'french': _levels[_frenchLevel.round().clamp(0, 5)],
          },
          includeEthiopian: _includeEthiopian,
        );
    context.go('/profile-setup/step3');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('What Are You Looking For?')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: _StepProgress(current: 2, total: 3),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Opportunity Types', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.opportunityTypes.map((type) {
                      final selected = _selectedTypes.contains(type);
                      return FilterChip(
                        label: Text(type),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedTypes.add(type);
                            } else {
                              _selectedTypes.remove(type);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Text('Preferred Countries', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.preferredCountries.map((country) {
                      final selected = _selectedCountries.contains(country);
                      return FilterChip(
                        label: Text(country),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedCountries.add(country);
                            } else {
                              _selectedCountries.remove(country);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  SwitchListTile(
                    title: const Text('Include Ethiopian Opportunities?'),
                    value: _includeEthiopian,
                    onChanged: (v) => setState(() => _includeEthiopian = v),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SPButton(
              label: 'Next: Upload CV →',
              onPressed: _next,
              variant: SPButtonVariant.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Step $current of $total'),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: current / total,
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}
