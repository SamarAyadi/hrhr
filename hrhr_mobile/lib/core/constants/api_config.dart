/// Central API configuration.
///
/// ── Choosing the right baseUrl ───────────────────────────────────────────────
///
/// Android emulator:
///   'http://10.0.2.2:8080/api/v1'
///   The Android emulator's localhost (127.0.0.1) points to the emulator itself.
///   10.0.2.2 is the special alias that maps to your host machine's localhost.
///
/// iOS Simulator:
///   'http://localhost:8080/api/v1'
///   The iOS simulator shares the host's network, so localhost works directly.
///
/// Real physical device (same WiFi network):
///   'http://YOUR_LAN_IP:8080/api/v1'
///   Replace YOUR_LAN_IP with your machine's LAN IP (e.g. 192.168.1.42).
///   Run `ipconfig` (Windows) or `ifconfig` / `ip addr` (macOS/Linux) to find it.
///
/// Production / Replit deployed backend:
///   'https://YOUR_REPLIT_DOMAIN/api/v1'
/// ─────────────────────────────────────────────────────────────────────────────
abstract class ApiConfig {
  /// Active base URL — change this to match your current development target.
  /// Android emulator → host machine's localhost:8080
  static const String baseUrl = 'http://10.0.2.2:8080/api/v1';

  // Uncomment the appropriate line for your environment:
  // static const String baseUrl = 'http://localhost:8080/api/v1';     // iOS Simulator
  // static const String baseUrl = 'http://192.168.1.42:8080/api/v1'; // Real device (replace IP)

  // ── Timeouts ──────────────────────────────────────────────────────────
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // ── Headers ───────────────────────────────────────────────────────────
  static const String contentType = 'application/json';
  static const String authorizationHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer';

  // ── Auth endpoints ────────────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String getMe = '/auth/me';

  // ── Employee endpoints ────────────────────────────────────────────────
  static const String employeeProfile = '/employees/me/profile';

  // ── Feed endpoints ────────────────────────────────────────────────────
  /// GET /feed/videos — paginated public WorkShots feed (requires auth token).
  /// Query params: page, limit, sort, search, skill, location
  static const String feedVideos = '/feed/videos';

  // ── Upload timeout ────────────────────────────────────────────────────
  /// Longer send timeout for multipart video upload (up to 300 s ≈ 100 MB on
  /// average mobile connection). Individual upload calls override the global
  /// 30-second timeout set in [DioClient].
  static const Duration uploadSendTimeout = Duration(seconds: 300);

  // ── Video endpoints ───────────────────────────────────────────────────
  /// POST /videos — multipart/form-data (video, title, description, skills, visibility).
  static const String uploadVideo = '/videos';
  static const String videos = '/videos/me';
  static const String jobs = '/jobs';
  static const String applications = '/applications';
  static const String savedJobs = '/saved-jobs';
  static const String notifications = '/notifications/me';
}
