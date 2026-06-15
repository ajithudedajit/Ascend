import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

/// Downloads a document to local storage and opens it. Used for offline access
/// to Notes/PYQs PDFs. Streams to disk to avoid loading large files in memory.
class DownloadService {
  DownloadService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<void> downloadAndOpen({
    required String url,
    required String fileName,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final path = '${dir.path}/$safeName.pdf';
    await _dio.download(url, path);
    await OpenFilex.open(path);
  }
}
