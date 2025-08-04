// Storage simple pour contourner le problème de flutter_secure_storage sur Linux
class SimpleStorage {
  static final Map<String, String> _storage = {};

  Future<void> write({required String key, required String value}) async {
    _storage[key] = value;
    print('Storage: Sauvegardé $key = $value');
  }

  Future<String?> read({required String key}) async {
    final value = _storage[key];
    print('Storage: Lu $key = $value');
    return value;
  }

  Future<void> delete({required String key}) async {
    _storage.remove(key);
    print('Storage: Supprimé $key');
  }

  Future<void> deleteAll() async {
    _storage.clear();
    print('Storage: Tout supprimé');
  }
}