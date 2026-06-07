import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';
import 'package:scholarpath/features/auth/presentation/providers/auth_provider.dart';
import 'package:scholarpath/features/opportunities/presentation/providers/opportunities_provider.dart';

class ProfileViewPage extends ConsumerWidget {
  const ProfileViewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final savedCount =
        ref.watch(savedOpportunityIdsProvider).valueOrNull?.length ?? 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.accent,
                        child: Icon(Icons.person, size: 40, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user?.displayName ?? 'Dawit Bekele',
                        style: AppTextStyles.headlineSmall.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'AI Masters Student • Ethiopia',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatItem(label: 'Applied', value: '17'),
                  _StatItem(label: 'Saved', value: '$savedCount'),
                  const _StatItem(label: 'Countries', value: '4'),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _SettingsSection(
              title: 'My Profile',
              items: [
                _SettingsItem(
                  icon: Icons.edit,
                  label: 'Edit Profile',
                  onTap: () => context.push('/profile-setup/step1'),
                ),
                _SettingsItem(
                  icon: Icons.school,
                  label: 'Academic Info',
                  onTap: () => context.push('/profile-setup/step1'),
                ),
                _SettingsItem(
                  icon: Icons.description,
                  label: 'CV & Resume',
                  onTap: () => context.push('/profile-setup/step3'),
                ),
                _SettingsItem(
                  icon: Icons.tune,
                  label: 'Opportunity Preferences',
                  onTap: () => context.push('/profile-setup/step2'),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: _SettingsSection(
              title: 'Notifications',
              items: [
                _SettingsToggle(
                  icon: Icons.star,
                  label: 'New Matches',
                  initialValue: true,
                ),
                _SettingsToggle(
                  icon: Icons.alarm,
                  label: 'Deadline Reminders',
                  initialValue: true,
                ),
                _SettingsToggle(
                  icon: Icons.calendar_today,
                  label: 'Weekly Digest',
                  initialValue: true,
                ),
                _SettingsToggle(
                  icon: Icons.email,
                  label: 'Email Notifications',
                  initialValue: false,
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: _SettingsSection(
              title: 'App Settings',
              items: [
                _SettingsToggle(
                  icon: Icons.dark_mode,
                  label: 'Dark Mode',
                  initialValue: false,
                ),
                _SettingsItem(
                  icon: Icons.language,
                  label: 'Language: English',
                  onTap: () {},
                ),
                _SettingsItem(
                  icon: Icons.notifications,
                  label: 'Notifications',
                  onTap: () => context.push('/notifications'),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: _SettingsSection(
              title: 'Account',
              items: [
                _SettingsItem(icon: Icons.help, label: 'Help & FAQ', onTap: () {}),
                _SettingsItem(
                  icon: Icons.info,
                  label: 'About ScholarPath',
                  onTap: () {},
                ),
                _SettingsItem(
                  icon: Icons.privacy_tip,
                  label: 'Privacy Policy',
                  onTap: () {},
                ),
                _SettingsItem(
                  icon: Icons.logout,
                  label: 'Log Out',
                  color: AppColors.error,
                  onTap: () async {
                    await ref.read(authControllerProvider.notifier).signOut();
                    if (context.mounted) context.go('/auth/login');
                  },
                ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.headlineMedium),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.items});

  final String title;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(title, style: AppTextStyles.titleLarge),
          ),
          Card(
            child: Column(children: items),
          ),
        ],
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  const _SettingsItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.secondary),
      title: Text(
        label,
        style: AppTextStyles.bodyLarge.copyWith(color: color),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
      onTap: onTap,
    );
  }
}

class _SettingsToggle extends StatefulWidget {
  const _SettingsToggle({
    required this.icon,
    required this.label,
    required this.initialValue,
  });

  final IconData icon;
  final String label;
  final bool initialValue;

  @override
  State<_SettingsToggle> createState() => _SettingsToggleState();
}

class _SettingsToggleState extends State<_SettingsToggle> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(widget.icon, color: AppColors.secondary),
      title: Text(widget.label, style: AppTextStyles.bodyLarge),
      value: _value,
      activeThumbColor: AppColors.secondary,
      onChanged: (v) => setState(() => _value = v),
    );
  }
}
