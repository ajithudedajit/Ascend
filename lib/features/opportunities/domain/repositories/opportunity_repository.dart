import '../entities/opportunity.dart';
import '../entities/opportunity_filter.dart';

/// Contract for reading opportunities and managing a user's saved items.
/// Queries are server-filtered and cursor-paginated to scale to millions.
abstract interface class OpportunityRepository {
  Future<OpportunityPage> fetch(
    OpportunityFilter filter, {
    Object? cursor,
    int limit = 20,
  });

  Future<void> save(Opportunity opportunity);
  Future<void> unsave(String opportunityId);
  Stream<Set<String>> savedIds();
}
