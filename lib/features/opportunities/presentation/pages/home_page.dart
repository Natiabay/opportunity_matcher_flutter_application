import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_constants.dart';
import 'package:scholarpath/features/auth/presentation/providers/auth_provider.dart';
import 'package:scholarpath/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:scholarpath/features/opportunities/presentation/providers/opportunities_provider.dart';
import 'package:scholarpath/features/opportunities/presentation/widgets/opportunity_card.dart';
import 'package:scholarpath/features/profile/presentation/providers/profile_provider.dart';
import 'package:scholarpath/shared/widgets/sp_button.dart';
import 'package:scholarpath/shared/widgets/sp_empty_state.dart';
import 'package:scholarpath/shared/widgets/sp_loading.dart';
import 'package:scholarpath/shared/widgets/streak_banner.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _displayName(WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final user = ref.watch(currentUserProvider);
    return profile?.profile?.fullName ??
        profile?.displayName ??
        user?.displayName ??
        user?.email.split('@').first ??
        'Student';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final opportunitiesAsync = ref.watch(opportunitiesProvider);
    final expiringSoon = ref.watch(expiringSoonProvider).valueOrNull ?? const [];
    final matched = ref.watch(matchedOpportunitiesProvider);
    final ethiopian =
        ref.watch(ethiopianOpportunitiesProvider).valueOrNull ?? const [];
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final needsCv = ref.watch(needsCvBannerProvider);
    final displayName = _displayName(ref);

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.teal,
        backgroundColor: AppColors.surface,
        onRefresh: () async {
          ref.invalidate(activeOpportunitiesProvider);
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              pinned: true,
              backgroundColor: AppColors.background,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  color: AppColors.background,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 16, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${_greeting()}, $displayName',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppConstants.appTagline,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.teal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => context.push('/notifications'),
                            icon: Badge(
                              isLabelVisible: unreadCount > 0,
                              backgroundColor: AppColors.teal,
                              label: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  color: AppColors.tealDark,
                                  fontSize: 10,
                                ),
                              ),
                              child: const Icon(
                                Icons.notifications_outlined,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.go('/profile'),
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: AppColors.teal.withValues(alpha: 0.15),
                              child: Text(
                                displayName.isNotEmpty
                                    ? displayName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: AppColors.teal,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 16, bottom: 8),
                child: StreakBanner(),
              ),
            ),
            if (needsCv)
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.teal.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Upload your CV for personalized matches',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'We analyze your resume to score scholarships you actually qualify for.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      SPButton(
                        label: 'Upload CV Now',
                        onPressed: () => context.go('/profile-setup/step3'),
                      ),
                    ],
                  ),
                ),
              ),
            opportunitiesAsync.when(
              loading: () => const SliverToBoxAdapter(child: SPLoading()),
              error: (e, _) => SliverToBoxAdapter(
                child: SPEmptyState(
                  icon: Icons.error_outline,
                  title: 'Could not load opportunities',
                  message: 'Check your connection and try again.',
                  actionLabel: 'Retry',
                  onAction: () => ref.invalidate(opportunitiesProvider),
                ),
              ),
              data: (all) {
                if (all.isEmpty) {
                  return SliverToBoxAdapter(
                    child: SPEmptyState(
                      icon: Icons.hourglass_empty,
                      title: 'Fetching live opportunities',
                      message:
                          'New scholarships are being verified and added from official sources. Check back soon.',
                      actionLabel: 'Refresh',
                      onAction: () => ref.invalidate(opportunitiesProvider),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildListDelegate([
                    if (matched.isNotEmpty)
                      _MatchesBanner(count: matched.length),
                    _SectionHeader(
                      title: '🔥 Expiring Soon',
                      actionLabel: 'View All',
                      onAction: () => context.go('/search'),
                    ),
                    if (expiringSoon.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'No deadlines in the next 30 days.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      )
                    else
                      SizedBox(
                        height: 200,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: expiringSoon.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (_, i) => SizedBox(
                            width: 300,
                            child: OpportunityCard(
                              opportunity: expiringSoon[i],
                              isCompact: true,
                            ),
                          ),
                        ),
                      ),
                    _SectionHeader(
                      title: needsCv
                          ? '⭐ Top Opportunities'
                          : '⭐ Best Matches for You',
                    ),
                    if (matched.isEmpty && !needsCv)
                      ...all
                          .take(5)
                          .map(
                            (o) => Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: OpportunityCard(opportunity: o),
                            ),
                          )
                    else if (matched.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Upload your CV to unlock AI match scores.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      )
                    else
                      ...matched.take(5).map(
                            (o) => Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: OpportunityCard(opportunity: o),
                            ),
                          ),
                    _SectionHeader(title: '🇪🇹 Ethiopian Opportunities'),
                    if (ethiopian.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'No Ethiopian opportunities right now.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      )
                    else
                      ...ethiopian.take(5).map(
                            (o) => Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: OpportunityCard(opportunity: o),
                            ),
                          ),
                    const SizedBox(height: 24),
                  ]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchesBanner extends StatelessWidget {
  const _MatchesBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: AppColors.teal),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$count opportunities match your profile',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(color: AppColors.teal),
              ),
            ),
        ],
      ),
    );
  }
}
