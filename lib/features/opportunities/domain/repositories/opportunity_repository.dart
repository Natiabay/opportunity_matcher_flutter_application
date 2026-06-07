import '../entities/opportunity.dart';

abstract class OpportunityRepository {
  Stream<List<Opportunity>> watchActiveOpportunities();

  Future<Opportunity?> getOpportunityById(String id);

  Future<List<Opportunity>> searchOpportunities(String query);

  Stream<List<Opportunity>> watchExpiringSoon({int withinDays = 30});

  Stream<List<Opportunity>> watchEthiopianOpportunities();

  Stream<List<Opportunity>> watchSavedOpportunities(String userId);

  Future<void> saveOpportunity(String userId, String opportunityId);

  Future<void> removeSavedOpportunity(String userId, String opportunityId);
}
