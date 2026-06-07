import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scholarpath/features/auth/presentation/providers/auth_provider.dart';
import 'package:scholarpath/features/profile/domain/entities/user_profile.dart';
import 'package:scholarpath/features/profile/presentation/providers/profile_provider.dart';
import 'package:scholarpath/features/profile/presentation/providers/profile_setup_provider.dart';
import 'package:scholarpath/shared/widgets/sp_button.dart';

class ProfileSetupStep3Page extends ConsumerStatefulWidget {
  const ProfileSetupStep3Page({super.key});

  @override
  ConsumerState<ProfileSetupStep3Page> createState() =>
      _ProfileSetupStep3PageState();
}

class _ProfileSetupStep3PageState extends ConsumerState<ProfileSetupStep3Page> {
  PlatformFile? _selectedFile;
  bool _isUploading = false;
  double _progress = 0;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: true,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _selectedFile = result.files.first);
    }
  }

  Future<void> _complete({bool skipCv = false}) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    if (!skipCv && _selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload your CV first')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _progress = 0.2;
    });

    try {
      final setup = ref.read(profileSetupProvider);
      final controller = ref.read(profileControllerProvider);
      String? cvUrl;

      if (!skipCv && _selectedFile?.bytes != null) {
        setState(() => _progress = 0.5);
        cvUrl = await controller.uploadCv(
          uid: user.uid,
          fileName: _selectedFile!.name,
          bytes: _selectedFile!.bytes!,
        );
      }

      setState(() => _progress = 0.8);

      final profile = UserProfile(
        uid: user.uid,
        email: user.email,
        displayName: setup.fullName,
        profileComplete: true,
        cvUrl: cvUrl,
        profile: setup.toProfileDetails(),
        preferences: setup.toPreferences(),
        stats: const UserStats(streakDays: 1),
        createdAt: DateTime.now(),
      );

      await controller.saveProfile(profile);
      ref.invalidate(userProfileProvider);

      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save profile: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _progress = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Your Resume')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: _StepProgress(current: 3, total: 3),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _isUploading ? null : _pickFile,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.colorScheme.secondary,
                          width: 2,
                        ),
                        color: const Color(0xFF1C2438),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.cloud_upload_outlined,
                            size: 64,
                            color: theme.colorScheme.secondary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _selectedFile != null
                                ? _selectedFile!.name
                                : 'Tap to upload your CV',
                            style: theme.textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'PDF or DOCX, max 10MB',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161D2F),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.psychology, color: theme.colorScheme.secondary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Your CV unlocks personalized match scores for every scholarship.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_isUploading) ...[
                    const SizedBox(height: 24),
                    LinearProgressIndicator(value: _progress),
                    const SizedBox(height: 12),
                    const Text('Saving your profile...'),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                SPButton(
                  label: 'Complete Setup',
                  onPressed: _isUploading ? null : () => _complete(),
                  variant: SPButtonVariant.secondary,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _isUploading ? null : () => _complete(skipCv: true),
                  child: const Text('Skip CV for now'),
                ),
              ],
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
