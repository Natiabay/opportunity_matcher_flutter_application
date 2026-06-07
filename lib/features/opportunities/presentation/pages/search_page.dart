import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';
import 'package:scholarpath/features/opportunities/presentation/providers/opportunities_provider.dart';
import 'package:scholarpath/features/opportunities/presentation/widgets/opportunity_card.dart';
import 'package:scholarpath/shared/widgets/sp_empty_state.dart';
import 'package:scholarpath/shared/widgets/sp_loading.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _searchController = TextEditingController();

  static const _filters = [
    'All',
    'Scholarship',
    'Fellowship',
    'Internship',
    'Ethiopia',
    'USA',
    'UK',
    'Fully Funded',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final opportunitiesAsync = ref.watch(opportunitiesProvider);
    final results = ref.watch(searchResultsProvider);
    final activeFilter = ref.watch(searchFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Search Opportunities')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search scholarships, universities...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(searchQueryProvider.notifier).state = '';
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.secondary,
                    width: 2,
                  ),
                ),
              ),
              onChanged: (v) {
                ref.read(searchQueryProvider.notifier).state = v;
                setState(() {});
              },
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final filter = _filters[i];
                final selected = activeFilter == filter;
                return FilterChip(
                  label: Text(filter),
                  selected: selected,
                  onSelected: (_) =>
                      ref.read(searchFilterProvider.notifier).state = filter,
                  selectedColor: AppColors.primary,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: opportunitiesAsync.when(
              loading: () => const SPLoading(),
              error: (e, _) => SPEmptyState(
                icon: Icons.error_outline,
                title: 'Search failed',
                message: e.toString(),
              ),
              data: (_) {
                if (results.isEmpty) {
                  return const SPEmptyState(
                    icon: Icons.search_off,
                    title: 'No matches found',
                    message: 'Try different filters or search terms.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) =>
                      OpportunityCard(opportunity: results[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
