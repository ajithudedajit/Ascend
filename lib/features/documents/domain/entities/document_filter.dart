import 'study_document.dart';

/// Immutable filter for listing study documents.
class DocumentFilter {
  final DocumentKind kind;
  final String? branch;
  final String? year;
  final String? subject; // primarily for PYQs

  const DocumentFilter({
    required this.kind,
    this.branch,
    this.year,
    this.subject,
  });

  DocumentFilter copyWith({
    String? branch,
    String? year,
    String? subject,
    bool clearBranch = false,
    bool clearYear = false,
    bool clearSubject = false,
  }) =>
      DocumentFilter(
        kind: kind,
        branch: clearBranch ? null : (branch ?? this.branch),
        year: clearYear ? null : (year ?? this.year),
        subject: clearSubject ? null : (subject ?? this.subject),
      );
}

/// A page of documents plus an opaque cursor for the next page.
class DocumentPage {
  final List<StudyDocument> items;
  final Object? cursor;
  final bool hasMore;

  const DocumentPage({
    required this.items,
    required this.cursor,
    required this.hasMore,
  });
}
