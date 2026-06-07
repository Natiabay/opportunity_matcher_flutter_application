import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';
import 'package:scholarpath/features/opportunities/domain/entities/opportunity.dart';
import 'package:scholarpath/features/opportunities/presentation/providers/opportunities_provider.dart';
import 'package:scholarpath/features/opportunities/presentation/widgets/opportunity_card.dart';
import 'package:scholarpath/shared/widgets/sp_empty_state.dart';

enum SavedTab { all, active, expired }

final savedTabProvider = StateProvider<SavedTab>((ref) => SavedTab.active);

class SavedOpportunitiesPage extends ConsumerWidget {
  const SavedOpportunitiesPage({super.key});

  List<Opportunity> _filter(List<Opportunity> saved, SavedTab tab) {
    switch (tab) {
      case SavedTab.all:
        return saved;
      case SavedTab.active:
        return saved.where((o) => o.daysUntilDeadline >= 0).toList();
      case SavedTab.expired:
        return saved.where((o) => o.daysUntilDeadline < 0).toList();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedAsync = ref.watch(savedOpportunitiesProvider);
    final tab = ref.watch(savedTabProvider);

    return savedAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Saved Opportunities')),
        body: SPEmptyState(
          icon: Icons.error_outline,
          title: 'Failed to load',
          message: e.toString(),
        ),
      ),
      data: (saved) {
        final filtered = _filter(saved, tab)
          ..sort((a, b) => a.deadline.compareTo(b.deadline));

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const Text('Saved Opportunities'),
                if (saved.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${saved.length}',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: SegmentedButton<SavedTab>(
                  segments: const [
                    ButtonSegment(value: SavedTab.all, label: Text('All')),
                    ButtonSegment(value: SavedTab.active, label: Text('Active')),
                    ButtonSegment(
                      value: SavedTab.expired,
                      label: Text('Expired'),
                    ),
                  ],
                  selected: {tab},
                  onSelectionChanged: (s) =>
                      ref.read(savedTabProvider.notifier).state = s.first,
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const SPEmptyState(
                        icon: Icons.bookmark_border,
                        title: 'No saved opportunities yet',
                        message: 'Bookmark opportunities to track them here.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final opp = filtered[i];
                          final isExpired = opp.daysUntilDeadline < 0;
                          return Stack(
                            children: [
                              Opacity(
                                opacity: isExpired ? 0.6 : 1,
                                child: OpportunityCard(opportunity: opp),
                              ),
                              if (isExpired)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.textSecondary,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'EXPIRED',
                                      style: AppTextStyles.labelMedium.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {},
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.primaryDark,
            icon: const Icon(Icons.add),
            label: const Text('Add Manual'),
          ),
        );
      },
    );
  }
}
