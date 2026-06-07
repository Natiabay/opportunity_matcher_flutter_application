import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';
import 'package:scholarpath/core/utils/date_utils.dart';
import 'package:scholarpath/features/opportunities/domain/entities/opportunity.dart';
import 'package:scholarpath/features/opportunities/presentation/providers/opportunities_provider.dart';
import 'package:scholarpath/features/opportunities/presentation/widgets/deadline_chip.dart';
import 'package:scholarpath/features/opportunities/presentation/widgets/opportunity_type_badge.dart';
import 'package:scholarpath/shared/widgets/sp_button.dart';
import 'package:scholarpath/shared/widgets/sp_empty_state.dart';
import 'package:url_launcher/url_launcher.dart';

class OpportunityDetailPage extends ConsumerStatefulWidget {
  const OpportunityDetailPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<OpportunityDetailPage> createState() =>
      _OpportunityDetailPageState();
}

class _OpportunityDetailPageState extends ConsumerState<OpportunityDetailPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final opportunityAsync = ref.watch(opportunityByIdProvider(widget.id));
    final savedAsync = ref.watch(savedOpportunityIdsProvider);
    final isSaved =
        savedAsync.valueOrNull?.contains(widget.id) ?? false;

    return opportunityAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: SPEmptyState(
          icon: Icons.error_outline,
          title: 'Failed to load',
          message: e.toString(),
        ),
      ),
      data: (opportunity) {
        if (opportunity == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const SPEmptyState(
              icon: Icons.search_off,
              title: 'Opportunity not found',
              message: 'This opportunity may have been removed.',
            ),
          );
        }

        return Scaffold(
          body: NestedScrollView(
            headerSliverBuilder: (_, __) => [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                actions: [
                  IconButton(
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_outline,
                      color: isSaved ? AppColors.accent : Colors.white,
                    ),
                    onPressed: () => ref
                        .read(savedOpportunityIdsProvider.notifier)
                        .toggle(widget.id),
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primaryDark, AppColors.primaryLight],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: opportunity.coverImageUrl != null
                        ? Image.network(
                            opportunity.coverImageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          )
                        : null,
                  ),
                ),
              ),
            ],
            body: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        children: [
                          OpportunityTypeBadge(type: opportunity.type),
                          const SizedBox(width: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: CountryFlag.fromCountryCode(
                              opportunity.countryCode,
                              width: 26,
                              height: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(opportunity.country, style: AppTextStyles.bodyMedium),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(opportunity.title, style: AppTextStyles.headlineMedium),
                      const SizedBox(height: 8),
                      Text(
                        opportunity.organization,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (opportunity.authenticityScore != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              opportunity.authenticityScore! >= 70
                                  ? Icons.verified
                                  : Icons.info_outline,
                              size: 18,
                              color: opportunity.authenticityScore! >= 70
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Verified ${opportunity.authenticityScore!.round()}% — sourced from official site',
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          DeadlineChip(
                            deadline: opportunity.deadline,
                            showDate: true,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            opportunity.fundingLabel,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                      if (opportunity.matchScore != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          'AI Match Score: ${opportunity.matchScore!.round()}%',
                          style: AppTextStyles.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        LinearPercentIndicator(
                          lineHeight: 10,
                          percent: opportunity.matchScore! / 100,
                          backgroundColor: AppColors.border,
                          progressColor: AppColors.accent,
                          barRadius: const Radius.circular(5),
                          padding: EdgeInsets.zero,
                        ),
                      ],
                      const SizedBox(height: 16),
                      TabBar(
                        controller: _tabController,
                        labelColor: AppColors.primary,
                        unselectedLabelColor: AppColors.textSecondary,
                        indicatorColor: AppColors.secondary,
                        tabs: const [
                          Tab(text: 'Overview'),
                          Tab(text: 'Requirements'),
                          Tab(text: 'How to Apply'),
                        ],
                      ),
                      SizedBox(
                        height: 320,
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _OverviewTab(opportunity: opportunity),
                            _RequirementsTab(requirements: opportunity.requirements),
                            _HowToApplyTab(
                              guidance: opportunity.applicationGuidance,
                              url: opportunity.applicationUrl,
                              onLaunch: _launchUrl,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SPButton(
                          label: 'Apply Now →',
                          onPressed: () => _launchUrl(opportunity.applicationUrl),
                          variant: SPButtonVariant.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SPButton(
                          label: 'Track Application',
                          onPressed: () {},
                          variant: SPButtonVariant.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.opportunity});

  final Opportunity opportunity;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(opportunity.displayDescription, style: AppTextStyles.bodyLarge),
          const SizedBox(height: 16),
          Text('Benefits', style: AppTextStyles.titleLarge),
          const SizedBox(height: 8),
          ...opportunity.benefits.map<Widget>(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check, size: 18, color: AppColors.success),
                  const SizedBox(width: 8),
                  Expanded(child: Text(b, style: AppTextStyles.bodyMedium)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Deadline: ${AppDateUtils.formatDeadline(opportunity.deadline)}',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _RequirementsTab extends StatelessWidget {
  const _RequirementsTab({required this.requirements});

  final List<String> requirements;

  @override
  Widget build(BuildContext context) {
    if (requirements.isEmpty) {
      return Center(
        child: Text(
          'Requirements will be updated from the official source.',
          style: AppTextStyles.bodyMedium,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(top: 16),
      itemCount: requirements.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(requirements[i], style: AppTextStyles.bodyLarge),
          ),
        ],
      ),
    );
  }
}

class _HowToApplyTab extends StatelessWidget {
  const _HowToApplyTab({
    required this.guidance,
    required this.url,
    required this.onLaunch,
  });

  final String? guidance;
  final String url;
  final Future<void> Function(String) onLaunch;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (guidance != null)
            Text(guidance!, style: AppTextStyles.bodyLarge)
          else
            Text(
              'Visit the official university application portal to create an account and submit your application. Prepare your transcripts, CV, and recommendation letters in advance.',
              style: AppTextStyles.bodyLarge,
            ),
          const SizedBox(height: 24),
          if (url.isNotEmpty)
            SPButton(
              label: 'Open Application Portal',
              onPressed: () => onLaunch(url),
              icon: Icons.open_in_new,
              variant: SPButtonVariant.outlined,
            ),
        ],
      ),
    );
  }
}
