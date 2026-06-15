import 'opportunity.dart';

/// Immutable filter/query criteria for listing opportunities.
class OpportunityFilter {
  final OpportunityType type;
  final String? branch; // single branch value e.g. 'CSE'
  final String? searchPrefix; // normalized lowercase title prefix

  const OpportunityFilter({
    required this.type,
    this.branch,
    this.searchPrefix,
  });

  OpportunityFilter copyWith({
    OpportunityType? type,
    String? branch,
    String? searchPrefix,
    bool clearBranch = false,
    bool clearSearch = false,
  }) =>
      OpportunityFilter(
        type: type ?? this.type,
        branch: clearBranch ? null : (branch ?? this.branch),
        searchPrefix: clearSearch ? null : (searchPrefix ?? this.searchPrefix),
      );
}

/// A page of results plus an opaque cursor for fetching the next page.
class OpportunityPage {
  final List<Opportunity> items;
  final Object? cursor; // pass back to fetch the next page; null = no more
  final bool hasMore;

  const OpportunityPage({
    required this.items,
    required this.cursor,
    required this.hasMore,
  });
}
