import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/opportunity.dart';
import '../../domain/repositories/opportunity_repository.dart';
import '../datasources/opportunity_remote_datasource.dart';

class OpportunityRepositoryImpl implements OpportunityRepository {
  OpportunityRepositoryImpl({
    required OpportunityRemoteDataSource remoteDataSource,
    FirebaseFirestore? firestore,
  })  : _remoteDataSource = remoteDataSource,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final OpportunityRemoteDataSource _remoteDataSource;
  final FirebaseFirestore _firestore;

  @override
  Stream<List<Opportunity>> watchActiveOpportunities() {
    return _remoteDataSource.watchActiveOpportunities();
  }

  @override
  Future<Opportunity?> getOpportunityById(String id) {
    return _remoteDataSource.getOpportunityById(id);
  }

  @override
  Future<List<Opportunity>> searchOpportunities(String query) {
    return _remoteDataSource.searchOpportunities(query);
  }

  @override
  Stream<List<Opportunity>> watchExpiringSoon({int withinDays = 30}) {
    return _remoteDataSource.getExpiringSoon(withinDays: withinDays);
  }

  @override
  Stream<List<Opportunity>> watchEthiopianOpportunities() {
    return _remoteDataSource.getEthiopianOpportunities();
  }

  @override
  Stream<List<Opportunity>> watchSavedOpportunities(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('saved_opportunities')
        .orderBy('savedAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      final opportunities = <Opportunity>[];

      for (final doc in snapshot.docs) {
        final opportunityId =
            doc.data()['opportunityId'] as String? ?? doc.id;
        final opportunity = await getOpportunityById(opportunityId);
        if (opportunity != null) {
          opportunities.add(opportunity);
        }
      }

      return opportunities;
    });
  }

  @override
  Future<void> saveOpportunity(String userId, String opportunityId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('saved_opportunities')
        .doc(opportunityId)
        .set({
      'opportunityId': opportunityId,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> removeSavedOpportunity(
    String userId,
    String opportunityId,
  ) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('saved_opportunities')
        .doc(opportunityId)
        .delete();
  }
}
