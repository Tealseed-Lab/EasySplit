/// Endpoints and local settings. Replace the placeholders before running.
abstract final class Env {
  /// Base URL of your easysplit_server, e.g. `http://localhost:8080` for the
  /// iOS simulator or `http://192.168.1.100:8080` for a device on your LAN.
  static const String localBaseUrl = 'YOUR_LOCAL_BASE_URL';

  /// The URL the app calls. Points at your local server by default.
  static const String cloudBaseUrl = localBaseUrl;

  /// Password of the shared log zip (shake on Home → Share Logs). Not a
  /// secret: it only keeps the logs from being read by whoever the file
  /// passes through. Open it with `tar --passphrase <password> -xf ezlog.zip`.
  static const String developerPassword = 'YOUR_LOG_ZIP_PASSWORD';
}
