import '../entities/document_filter.dart';

/// Contract for reading approved study documents (Notes / PYQs).
/// Queries are server-filtered and cursor-paginated.
abstract interface class StudyDocumentRepository {
  Future<DocumentPage> fetch(
    DocumentFilter filter, {
    Object? cursor,
    int limit = 20,
  });
}
