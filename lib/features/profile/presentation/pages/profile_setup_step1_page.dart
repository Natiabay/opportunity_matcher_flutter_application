import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scholarpath/core/constants/app_constants.dart';
import 'package:scholarpath/core/utils/validators.dart';
import 'package:scholarpath/features/profile/presentation/providers/profile_setup_provider.dart';
import 'package:scholarpath/shared/widgets/sp_button.dart';
import 'package:scholarpath/shared/widgets/sp_text_field.dart';

class ProfileSetupStep1Page extends ConsumerStatefulWidget {
  const ProfileSetupStep1Page({super.key});

  @override
  ConsumerState<ProfileSetupStep1Page> createState() =>
      _ProfileSetupStep1PageState();
}

class _ProfileSetupStep1PageState
    extends ConsumerState<ProfileSetupStep1Page> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _universityController = TextEditingController();
  String? _fieldOfStudy;
  String _degreeLevel = 'Masters';
  double _gpa = 3.5;
  int _yearOfStudy = 2;

  @override
  void initState() {
    super.initState();
    final setup = ref.read(profileSetupProvider);
    _nameController.text = setup.fullName;
    _universityController.text = setup.university;
    _fieldOfStudy = setup.fieldOfStudy;
    _degreeLevel = setup.currentDegree;
    _gpa = setup.gpa;
    _yearOfStudy = setup.yearOfStudy;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _universityController.dispose();
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate() || _fieldOfStudy == null) {
      if (_fieldOfStudy == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a field of study')),
        );
      }
      return;
    }

    ref.read(profileSetupProvider.notifier).updateStep1(
          fullName: _nameController.text.trim(),
          fieldOfStudy: _fieldOfStudy!,
          currentDegree: _degreeLevel,
          university: _universityController.text.trim(),
          gpa: _gpa,
          yearOfStudy: _yearOfStudy,
        );
    context.go('/profile-setup/step2');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Setup Profile')),
      body: Column(
        children: [
          _StepProgress(current: 1, total: 3),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: theme.colorScheme.primary.withValues(
                          alpha: 0.2,
                        ),
                        child: Icon(
                          Icons.person,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SPTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      hint: 'Your full name',
                      prefixIcon: Icons.person_outline,
                      validator: (v) => AppValidators.required(v, field: 'Name'),
                    ),
                    const SizedBox(height: 16),
                    Text('Field of Study', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _fieldOfStudy,
                      decoration: const InputDecoration(
                        hintText: 'Select field',
                      ),
                      items: AppConstants.fieldsOfStudy
                          .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                          .toList(),
                      onChanged: (v) => setState(() => _fieldOfStudy = v),
                    ),
                    const SizedBox(height: 16),
                    Text('Current Degree Level', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: AppConstants.degreeLevels.map((level) {
                        final selected = _degreeLevel == level;
                        return ChoiceChip(
                          label: Text(level),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _degreeLevel = level),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    SPTextField(
                      controller: _universityController,
                      label: 'University / Institution',
                      hint: 'e.g. Addis Ababa University',
                      prefixIcon: Icons.school_outlined,
                      validator: (v) =>
                          AppValidators.required(v, field: 'University'),
                    ),
                    const SizedBox(height: 16),
                    Text('GPA: ${_gpa.toStringAsFixed(1)}',
                        style: theme.textTheme.titleMedium),
                    Slider(
                      value: _gpa,
                      min: 0,
                      max: 4,
                      divisions: 40,
                      onChanged: (v) => setState(() => _gpa = v),
                    ),
                    Text('Year of Study: $_yearOfStudy',
                        style: theme.textTheme.titleMedium),
                    Slider(
                      value: _yearOfStudy.toDouble(),
                      min: 1,
                      max: 6,
                      divisions: 5,
                      onChanged: (v) =>
                          setState(() => _yearOfStudy = v.round()),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SPButton(
              label: 'Next: Goals →',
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Column(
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
      ),
    );
  }
}
