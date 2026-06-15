import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import '../../core/error/exceptions.dart';
import '../logging/secure_logger.dart';

/// Result of a successful upload.
class UploadResult {
  final String fileUrl;
  final int fileSize;
  const UploadResult({required this.fileUrl, required this.fileSize});
}

/// Uploads PDFs to secure, deterministic Storage paths. Validates type and
/// size client-side; Storage rules (Phase 1) re-validate server-side, and the
/// createContent function validates the resulting metadata again.
class PdfUploadService {
  PdfUploadService({FirebaseStorage? storage, SecureLogger log = const SecureLogger()})
      : _storage = storage ?? FirebaseStorage.instance,
        _log = log;

  final FirebaseStorage _storage;
  final SecureLogger _log;

  static const int maxBytes = 25 * 1024 * 1024;

  /// [kind] is 'notes' or 'pyqs'. Path: {kind}/{branch}/{year}/{fileId}.pdf
  Future<UploadResult> uploadPdf({
    required String kind,
    required String branch,
    required String year,
    required String fileId,
    required File file,
  }) async {
    final length = await file.length();
    if (length == 0 || length > maxBytes) {
      throw const ServerException('File exceeds 25MB limit or is empty');
    }
    if (!file.path.toLowerCase().endsWith('.pdf')) {
      throw const ServerException('Only PDF files are allowed');
    }

    final ref = _storage.ref('$kind/$branch/$year/$fileId.pdf');
    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: 'application/pdf'),
    );
    final url = await task.ref.getDownloadURL();
    _log.event('storage.upload.success', {'kind': kind});
    return UploadResult(fileUrl: url, fileSize: length);
  }
}
