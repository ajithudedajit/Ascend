import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/document_filter.dart';
import '../../domain/entities/study_document.dart';
import '../providers/document_providers.dart';
import '../widgets/document_tile.dart';

/// Shared list screen for both Notes and PYQs, parameterized by [kind].
/// PYQs show the subject filter; Notes hide it.
class DocumentListScreen extends ConsumerStatefulWidget {
  const DocumentListScreen({super.key, required this.kind});
  final DocumentKind kind;

  @override
  ConsumerState<DocumentListScreen> createState() => _DocumentListScreenState();
}

class _DocumentListScreenState extends ConsumerState<DocumentListScreen> {
  final _scrollController = ScrollController();

  static const _branches = ['CSE', 'ISE', 'ECE', 'MECH', 'CIVIL', 'EEE', 'OTHER'];
  static const _years = ['1', '2', '3', '4'];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 300) {
        ref.read(documentListProvider(widget.kind).notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final state = ref.watch(documentListProvider(kind));
    final filter = ref.watch(documentFilterProvider(kind));
    final filterNotifier = ref.read(documentFilterProvider(kind).notifier);

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              for (final b in _branches)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(b),
                    selected: filter.branch == b,
                    onSelected: (sel) => filterNotifier.state =
                        sel ? filter.copyWith(branch: b) : filter.copyWith(clearBranch: true),
                  ),
                ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (final y in _years)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('Year $y'),
                    selected: filter.year == y,
                    onSelected: (sel) => filterNotifier.state =
                        sel ? filter.copyWith(year: y) : filter.copyWith(clearYear: true),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () =>
                ref.read(documentListProvider(kind).notifier).refresh(),
            child: state.items.isEmpty && !state.loading
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Center(child: Text('No documents found')),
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
                      final doc = state.items[i];
                      return DocumentTile(
                        document: doc,
                        onOpen: () => context.push(
                          '/pdf',
                          extra: {'title': doc.title, 'url': doc.fileUrl},
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
