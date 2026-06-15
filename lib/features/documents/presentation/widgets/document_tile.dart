import 'package:flutter/material.dart';

import '../../domain/entities/study_document.dart';

/// List tile for a study document with open + subject/branch/year metadata.
class DocumentTile extends StatelessWidget {
  const DocumentTile({super.key, required this.document, required this.onOpen});

  final StudyDocument document;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final meta = [
      document.subject,
      document.branch,
      if (document.year.isNotEmpty) 'Year ${document.year}',
      if (document.examType != null) document.examType!,
    ].where((s) => s.isNotEmpty).join(' • ');

    return ListTile(
      leading: const Icon(Icons.picture_as_pdf_outlined),
      title: Text(document.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(meta),
      trailing: const Icon(Icons.chevron_right),
      onTap: onOpen,
    );
  }
}
