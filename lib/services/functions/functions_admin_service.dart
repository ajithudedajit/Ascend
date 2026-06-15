import 'package:cloud_functions/cloud_functions.dart';

import '../../core/error/exceptions.dart';
import '../../features/admin/domain/repositories/admin_repository.dart';
import '../logging/secure_logger.dart';

/// Calls the privileged content callables. Server-side guards enforce role and
/// App Check; this client wrapper only marshals data and surfaces errors.
class FunctionsAdminService implements AdminRepository {
  FunctionsAdminService({
    FirebaseFunctions? functions,
    SecureLogger log = const SecureLogger(),
  })  : _functions = functions ?? FirebaseFunctions.instance,
        _log = log;

  final FirebaseFunctions _functions;
  final SecureLogger _log;

  @override
  Future<String> createContent(
    String collection,
    Map<String, Object?> data,
  ) async {
    try {
      final callable = _functions.httpsCallable('createContent');
      final res = await callable.call<Map<String, dynamic>>({
        'collection': collection,
        'data': data,
      });
      _log.event('admin.content.created', {'collection': collection});
      return (res.data['id'] as String?) ?? '';
    } on FirebaseFunctionsException catch (e) {
      _log.error('admin.content.create_failed', e);
      throw ServerException(e.message ?? 'Create failed');
    }
  }

  @override
  Future<void> approveContent(
    String collection,
    String id,
    bool approved,
  ) async {
    try {
      final callable = _functions.httpsCallable('approveContent');
      await callable.call<Map<String, dynamic>>({
        'collection': collection,
        'id': id,
        'approved': approved,
      });
      _log.event('admin.content.approved', {'collection': collection});
    } on FirebaseFunctionsException catch (e) {
      _log.error('admin.content.approve_failed', e);
      throw ServerException(e.message ?? 'Approval failed');
    }
  }
}
