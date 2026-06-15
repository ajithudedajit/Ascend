import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/opportunity.dart';
import '../../domain/entities/opportunity_filter.dart';
import '../providers/opportunity_providers.dart';
import '../widgets/opportunity_card.dart';

class OpportunitiesScreen extends ConsumerStatefulWidget {
  const OpportunitiesScreen({super.key});

  @override
  ConsumerState<OpportunitiesScreen> createState() =>
      _OpportunitiesScreenState();
}

class _OpportunitiesScreenState extends ConsumerState<OpportunitiesScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 300) {
        ref.read(opportunityListProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _setType(OpportunityType type) {
    final f = ref.read(opportunityFilterProvider);
    ref.read(opportunityFilterProvider.notifier).state =
        f.copyWith(type: type);
  }

  void _search(String value) {
    final f = ref.read(opportunityFilterProvider);
    final prefix = value.trim().toLowerCase();
    ref.read(opportunityFilterProvider.notifier).state = prefix.isEmpty
        ? f.copyWith(clearSearch: true)
        : f.copyWith(searchPrefix: prefix);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(opportunityListProvider);
    final filter = ref.watch(opportunityFilterProvider);
    final savedIds = ref.watch(savedIdsProvider).valueOrNull ?? const {};
    final repo = ref.read(opportunityRepositoryProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SearchBar(
            controller: _searchController,
            hintText: 'Search ${filter.type.label.toLowerCase()}s',
            leading: const Icon(Icons.search),
            onSubmitted: _search,
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final type in OpportunityType.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type.label),
                    selected: filter.type == type,
                    onSelected: (_) => _setType(type),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () =>
                ref.read(opportunityListProvider.notifier).refresh(),
            child: state.items.isEmpty && !state.loading
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Center(child: Text('No opportunities found')),
                    ],
                  )
                : ListView.builder(
                    controller: _scrollController,
                    itemCount: state.items.length + (state.loading ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i >= state.items.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final o = state.items[i];
                      return OpportunityCard(
                        opportunity: o,
                        isSaved: savedIds.contains(o.id),
                        onToggleSave: () => savedIds.contains(o.id)
                            ? repo.unsave(o.id)
                            : repo.save(o),
                        onShare: () {/* share_plus wired in hardening phase */},
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
