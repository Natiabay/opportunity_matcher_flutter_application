import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../../core/utils/match_service.dart';
import '../../data/datasources/opportunity_remote_datasource.dart';
import '../../data/repositories/opportunity_repository_impl.dart';
import '../../domain/entities/opportunity.dart';
import '../../domain/repositories/opportunity_repository.dart';

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final opportunityRemoteDataSourceProvider =
    Provider<OpportunityRemoteDataSource>((ref) {
  return OpportunityRemoteDataSource(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

final opportunityRepositoryProvider = Provider<OpportunityRepository>((ref) {
  return OpportunityRepositoryImpl(
    remoteDataSource: ref.watch(opportunityRemoteDataSourceProvider),
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

List<Opportunity> _withUserScores(Ref ref, List<Opportunity> list) {
  final profile = ref.watch(userProfileProvider).valueOrNull;
  return MatchService.withScores(profile, list);
}

final activeOpportunitiesProvider =
    StreamProvider<List<Opportunity>>((ref) {
  final repository = ref.watch(opportunityRepositoryProvider);
  return repository.watchActiveOpportunities().map(
        (list) => _withUserScores(ref, list),
      );
});

final expiringSoonOpportunitiesProvider =
    StreamProvider<List<Opportunity>>((ref) {
  final repository = ref.watch(opportunityRepositoryProvider);
  return repository.watchExpiringSoon().map(
        (list) => _withUserScores(ref, list),
      );
});

final ethiopianOpportunitiesProvider =
    StreamProvider<List<Opportunity>>((ref) {
  final repository = ref.watch(opportunityRepositoryProvider);
  return repository.watchEthiopianOpportunities().map(
        (list) => _withUserScores(ref, list),
      );
});

final savedOpportunitiesProvider = StreamProvider<List<Opportunity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);

  final repository = ref.watch(opportunityRepositoryProvider);
  return repository.watchSavedOpportunities(user.uid).map(
        (list) => _withUserScores(ref, list),
      );
});

final opportunitySearchProvider =
    FutureProvider.family<List<Opportunity>, String>((ref, query) async {
  if (query.trim().isEmpty) return const [];
  final repository = ref.watch(opportunityRepositoryProvider);
  final results = await repository.searchOpportunities(query);
  return _withUserScores(ref, results);
});

final opportunityByIdProvider =
    FutureProvider.family<Opportunity?, String>((ref, id) async {
  final repository = ref.watch(opportunityRepositoryProvider);
  final opp = await repository.getOpportunityById(id);
  if (opp == null) return null;
  return _withUserScores(ref, [opp]).first;
});

final opportunitiesProvider = activeOpportunitiesProvider;
final expiringSoonProvider = expiringSoonOpportunitiesProvider;

final matchedOpportunitiesProvider = Provider<List<Opportunity>>((ref) {
  final list = ref.watch(activeOpportunitiesProvider).valueOrNull ?? [];
  final profile = ref.watch(userProfileProvider).valueOrNull;
  if (profile?.cvUrl == null || profile!.cvUrl!.isEmpty) return const [];
  return list
      .where((o) => (o.matchScore ?? 0) >= 60)
      .toList()
    ..sort((a, b) => (b.matchScore ?? 0).compareTo(a.matchScore ?? 0));
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchFilterProvider = StateProvider<String>((ref) => 'All');

final searchResultsProvider = Provider<List<Opportunity>>((ref) {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final filter = ref.watch(searchFilterProvider);
  final opportunities = ref.watch(opportunitiesProvider).valueOrNull ?? [];

  var results = opportunities;

  if (filter != 'All') {
    if (filter == 'Ethiopia') {
      results = results.where((o) => o.isEthiopian).toList();
    } else if (filter == 'Fully Funded') {
      results = results.where((o) => o.fundingType.name == 'full').toList();
    } else if (filter == 'USA' || filter == 'UK') {
      results = results.where((o) => o.country == filter).toList();
    } else {
      results = results
          .where(
            (o) => o.type.name.toLowerCase().contains(filter.toLowerCase()),
          )
          .toList();
    }
  }

  if (query.isNotEmpty) {
    results = results
        .where(
          (o) =>
              o.title.toLowerCase().contains(query) ||
              o.organization.toLowerCase().contains(query) ||
              o.country.toLowerCase().contains(query) ||
              o.description.toLowerCase().contains(query),
        )
        .toList();
  }

  return results;
});

class SavedOpportunityIdsNotifier extends StateNotifier<AsyncValue<Set<String>>> {
  SavedOpportunityIdsNotifier(this._ref) : super(const AsyncValue.loading()) {
    _listen();
  }

  final Ref _ref;

  void _listen() {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      state = const AsyncValue.data({});
      return;
    }

    _ref.read(firebaseFirestoreProvider)
        .collection('users')
        .doc(user.uid)
        .collection('saved_opportunities')
        .snapshots()
        .listen(
      (snapshot) {
        state = AsyncValue.data(snapshot.docs.map((d) => d.id).toSet());
      },
      onError: (e, st) => state = AsyncValue.error(e, st),
    );
  }

  Future<void> toggle(String id) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;

    final firestore = _ref.read(firebaseFirestoreProvider);
    final docRef = firestore
        .collection('users')
        .doc(user.uid)
        .collection('saved_opportunities')
        .doc(id);

    final current = state.valueOrNull ?? {};
    if (current.contains(id)) {
      await docRef.delete();
    } else {
      await docRef.set({
        'opportunityId': id,
        'savedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}

final savedOpportunityIdsProvider = StateNotifierProvider<
    SavedOpportunityIdsNotifier, AsyncValue<Set<String>>>((ref) {
  return SavedOpportunityIdsNotifier(ref);
});

final streakDaysProvider = Provider<int>((ref) {
  return ref.watch(userProfileProvider).valueOrNull?.stats.streakDays ?? 0;
});

final needsCvBannerProvider = Provider<bool>((ref) {
  final profile = ref.watch(userProfileProvider).valueOrNull;
  return profile?.cvUrl == null || profile!.cvUrl!.isEmpty;
});
