import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/firestore_study_document_datasource.dart';
import '../../domain/entities/document_filter.dart';
import '../../domain/entities/study_document.dart';
import '../../domain/repositories/study_document_repository.dart';

final studyDocumentRepositoryProvider = Provider<StudyDocumentRepository>(
  (ref) => FirestoreStudyDocumentDataSource(),
);

/// Filter state, keyed by document kind so Notes and PYQs are independent.
final documentFilterProvider = StateProvider.family<DocumentFilter, DocumentKind>(
  (ref, kind) => DocumentFilter(kind: kind),
);

class DocumentListState {
  final List<StudyDocument> items;
  final Object? cursor;
  final bool hasMore;
  final bool loading;

  const DocumentListState({
    this.items = const [],
    this.cursor,
    this.hasMore = true,
    this.loading = false,
  });
}

class DocumentListNotifier
    extends AutoDisposeFamilyNotifier<DocumentListState, DocumentKind> {
  @override
  DocumentListState build(DocumentKind arg) {
    ref.watch(documentFilterProvider(arg));
    Future.microtask(refresh);
    return const DocumentListState(loading: true);
  }

  Future<void> refresh() async {
    final filter = ref.read(documentFilterProvider(arg));
    state = const DocumentListState(loading: true);
    final page =
        await ref.read(studyDocumentRepositoryProvider).fetch(filter, limit: 20);
    state = DocumentListState(
      items: page.items,
      cursor: page.cursor,
      hasMore: page.hasMore,
      loading: false,
    );
  }

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    final filter = ref.read(documentFilterProvider(arg));
    final page = await ref
        .read(studyDocumentRepositoryProvider)
        .fetch(filter, cursor: state.cursor, limit: 20);
    state = DocumentListState(
      items: [...state.items, ...page.items],
      cursor: page.cursor,
      hasMore: page.hasMore,
      loading: false,
    );
  }
}

final documentListProvider = AutoDisposeNotifierProviderFamily<
    DocumentListNotifier, DocumentListState, DocumentKind>(
  DocumentListNotifier.new,
);
