import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/firestore_opportunity_datasource.dart';
import '../../domain/entities/opportunity.dart';
import '../../domain/entities/opportunity_filter.dart';
import '../../domain/repositories/opportunity_repository.dart';

final opportunityRepositoryProvider = Provider<OpportunityRepository>(
  (ref) => FirestoreOpportunityDataSource(),
);

/// Current filter (type defaults to internships).
final opportunityFilterProvider = StateProvider<OpportunityFilter>(
  (ref) => const OpportunityFilter(type: OpportunityType.internship),
);

/// Stream of the user's saved opportunity IDs for quick lookup in the UI.
final savedIdsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(opportunityRepositoryProvider).savedIds(),
);

/// Paginated list state for the active filter.
class OpportunityListState {
  final List<Opportunity> items;
  final Object? cursor;
  final bool hasMore;
  final bool loading;

  const OpportunityListState({
    this.items = const [],
    this.cursor,
    this.hasMore = true,
    this.loading = false,
  });

  OpportunityListState copyWith({
    List<Opportunity>? items,
    Object? cursor,
    bool? hasMore,
    bool? loading,
  }) =>
      OpportunityListState(
        items: items ?? this.items,
        cursor: cursor,
        hasMore: hasMore ?? this.hasMore,
        loading: loading ?? this.loading,
      );
}

class OpportunityListNotifier
    extends AutoDisposeNotifier<OpportunityListState> {
  @override
  OpportunityListState build() {
    ref.watch(opportunityFilterProvider); // rebuild on filter change
    Future.microtask(refresh);
    return const OpportunityListState(loading: true);
  }

  Future<void> refresh() async {
    final filter = ref.read(opportunityFilterProvider);
    state = const OpportunityListState(loading: true);
    final page = await ref
        .read(opportunityRepositoryProvider)
        .fetch(filter, limit: 20);
    state = OpportunityListState(
      items: page.items,
      cursor: page.cursor,
      hasMore: page.hasMore,
      loading: false,
    );
  }

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    state = state.copyWith(loading: true, cursor: state.cursor);
    final filter = ref.read(opportunityFilterProvider);
    final page = await ref
        .read(opportunityRepositoryProvider)
        .fetch(filter, cursor: state.cursor, limit: 20);
    state = OpportunityListState(
      items: [...state.items, ...page.items],
      cursor: page.cursor,
      hasMore: page.hasMore,
      loading: false,
    );
  }
}

final opportunityListProvider = AutoDisposeNotifierProvider<
    OpportunityListNotifier, OpportunityListState>(OpportunityListNotifier.new);
