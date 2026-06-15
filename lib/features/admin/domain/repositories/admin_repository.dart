/// Contract for privileged admin actions. All operations are executed through
/// Cloud Functions; the client never writes content collections directly.
abstract interface class AdminRepository {
  Future<String> createContent(String collection, Map<String, Object?> data);
  Future<void> approveContent(String collection, String id, bool approved);
}
