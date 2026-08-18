
abstract interface class TokenStore {
  Future<String?> readAccessToken();
  Future<void> clear();
}
