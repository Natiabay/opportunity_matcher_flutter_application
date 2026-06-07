import 'package:cached_network_image/cached_network_image.dart';
import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';
import 'package:scholarpath/features/opportunities/domain/entities/opportunity.dart';
import 'package:scholarpath/features/opportunities/presentation/providers/opportunities_provider.dart';
import 'package:scholarpath/features/opportunities/presentation/widgets/deadline_chip.dart';
import 'package:scholarpath/features/opportunities/presentation/widgets/match_score_badge.dart';
import 'package:scholarpath/features/opportunities/presentation/widgets/opportunity_type_badge.dart';

class OpportunityCard extends ConsumerWidget {
  const OpportunityCard({
    super.key,
    required this.opportunity,
    this.isCompact = false,
    this.showBookmark = true,
  });

  final Opportunity opportunity;
  final bool isCompact;
  final bool showBookmark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedAsync = ref.watch(savedOpportunityIdsProvider);
    final isSaved =
        savedAsync.valueOrNull?.contains(opportunity.id) ?? false;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/opportunities/${opportunity.id}'),
        child: Padding(
          padding: EdgeInsets.all(isCompact ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: CountryFlag.fromCountryCode(
                      opportunity.countryCode,
                      width: isCompact ? 28 : 32,
                      height: isCompact ? 20 : 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          opportunity.title,
                          style: AppTextStyles.titleLarge,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          opportunity.organization,
                          style: AppTextStyles.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (showBookmark)
                    IconButton(
                      icon: Icon(
                        isSaved ? Icons.bookmark : Icons.bookmark_outline,
                        color: isSaved ? AppColors.accent : AppColors.textHint,
                      ),
                      onPressed: () => ref
                          .read(savedOpportunityIdsProvider.notifier)
                          .toggle(opportunity.id),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
              if (opportunity.logoUrl != null) ...[
                const SizedBox(height: 8),
                CachedNetworkImage(
                  imageUrl: opportunity.logoUrl!,
                  height: 24,
                  fit: BoxFit.contain,
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              ],
              SizedBox(height: isCompact ? 8 : 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OpportunityTypeBadge(
                    type: opportunity.type,
                    compact: isCompact,
                  ),
                  _FundingBadge(
                    fundingType: opportunity.fundingType,
                    compact: isCompact,
                  ),
                ],
              ),
              SizedBox(height: isCompact ? 8 : 12),
              Row(
                children: [
                  DeadlineChip(
                    deadline: opportunity.deadline,
                    compact: isCompact,
                  ),
                  if (opportunity.matchScore != null) ...[
                    const SizedBox(width: 8),
                    MatchScoreBadge(
                      score: opportunity.matchScore!,
                      compact: isCompact,
                    ),
                  ],
                  const Spacer(),
                  if (opportunity.isEthiopian)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.ethiopianGreen.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '🇪🇹 ET',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.ethiopianGreen,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FundingBadge extends StatelessWidget {
  const _FundingBadge({required this.fundingType, required this.compact});

  final FundingType fundingType;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _label(),
        style: AppTextStyles.labelMedium.copyWith(
          color: AppColors.info,
          fontSize: compact ? 11 : 12,
        ),
      ),
    );
  }

  String _label() {
    switch (fundingType) {
      case FundingType.full:
        return 'Full Funding';
      case FundingType.partial:
        return 'Partial';
      case FundingType.stipend:
        return 'Stipend';
      case FundingType.none:
        return 'Self-funded';
    }
  }
}
