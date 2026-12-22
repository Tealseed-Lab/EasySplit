import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class SessionUtil {
  static const _uuid = Uuid();
  static const _key = 'sessionId';

  static Future<String>? _sessionId;

  /// The install's session id, created and stored on first use. Concurrent
  /// first calls share one lookup, so they can't store different ids.
  static Future<String> sessionId() => _sessionId ??= _loadOrCreate();

  static Future<String> _loadOrCreate() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_key);
    if (id == null) {
      id = _uuid.v4();
      await prefs.setString(_key, id);
    }
    return id;
  }
}
