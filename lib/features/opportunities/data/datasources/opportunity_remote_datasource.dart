import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/opportunity.dart';

class OpportunityRemoteDataSource {
  OpportunityRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String _collection = 'opportunities';

  Stream<List<Opportunity>> watchActiveOpportunities() {
    return _firestore
        .collection(_collection)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final list = _mapSnapshot(snapshot);
      list.sort((a, b) => a.deadline.compareTo(b.deadline));
      return list;
    });
  }

  Future<Opportunity?> getOpportunityById(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return Opportunity.fromFirestore(doc.data()!, id: doc.id);
  }

  Future<List<Opportunity>> searchOpportunities(String query) async {
    final trimmedQuery = query.trim().toLowerCase();
    if (trimmedQuery.isEmpty) return [];

    final snapshot = await _firestore
        .collection(_collection)
        .where('isActive', isEqualTo: true)
        .get();

    return _mapSnapshot(snapshot).where((opportunity) {
      return opportunity.title.toLowerCase().contains(trimmedQuery) ||
          opportunity.organization.toLowerCase().contains(trimmedQuery) ||
          opportunity.country.toLowerCase().contains(trimmedQuery) ||
          opportunity.description.toLowerCase().contains(trimmedQuery) ||
          opportunity.tags.any(
            (tag) => tag.toLowerCase().contains(trimmedQuery),
          );
    }).toList();
  }

  Stream<List<Opportunity>> getExpiringSoon({int withinDays = 30}) {
    return watchActiveOpportunities().map((list) {
      final now = DateTime.now();
      final upper = now.add(Duration(days: withinDays));
      return list
          .where(
            (o) =>
                o.deadline.isAfter(now) &&
                !o.deadline.isAfter(upper),
          )
          .toList();
    });
  }

  Stream<List<Opportunity>> getEthiopianOpportunities() {
    return watchActiveOpportunities().map(
      (list) => list.where((o) => o.isEthiopian).toList(),
    );
  }

  List<Opportunity> _mapSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs
        .map((doc) => Opportunity.fromFirestore(doc.data(), id: doc.id))
        .toList();
  }
}
