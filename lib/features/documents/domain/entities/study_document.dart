/// Document collections backed by PDFs in Firebase Storage.
enum DocumentKind {
  notes('notes', 'Notes'),
  pyqs('pyqs', 'PYQs');

  const DocumentKind(this.collection, this.label);
  final String collection;
  final String label;
}

/// Unified entity for Notes and PYQs. Pure domain, no framework imports.
class StudyDocument {
  final String id;
  final DocumentKind kind;
  final String title;
  final String subject;
  final String branch;
  final String year;
  final String fileUrl;
  final int fileSize;
  final String? examType; // PYQs only
  final bool isApproved;

  const StudyDocument({
    required this.id,
    required this.kind,
    required this.title,
    required this.subject,
    required this.branch,
    required this.year,
    required this.fileUrl,
    this.fileSize = 0,
    this.examType,
    this.isApproved = false,
  });
}
