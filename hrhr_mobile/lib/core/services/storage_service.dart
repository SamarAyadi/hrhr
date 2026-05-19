import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around [SharedPreferences] for typed key–value storage.
///
/// All keys are centralised as constants to prevent typo bugs.
///
/// Storage keys used:
///   access_token           — JWT access token
///   user_id                — logged-in user's MongoDB id
///   user_role              — 'employee' | 'employer' | 'admin'
///   user_json              — full AuthUserModel serialised as JSON string
///   onboarding_done        — whether the onboarding flow has been completed
///   onboarding_account_type — 'employee' | 'employer' selected during onboarding
class StorageService {
  StorageService._internal();
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;

  late SharedPreferences _prefs;

  // ── Keys ───────────────────────────────────────────────────────────────
  static const String _keyAccessToken = 'access_token';
  static const String _keyUserId = 'user_id';
  static const String _keyUserRole = 'user_role';
  static const String _keyUserJson = 'user_json';
  static const String _keyOnboardingDone = 'onboarding_done';
  static const String _keyLanguage = 'app_language';
  static const String _keyAccountType = 'onboarding_account_type';
  static const String _keyThemeMode = 'app_theme_mode';

  // ── Initialisation ─────────────────────────────────────────────────────
  /// Must be called once in [main] before using any other method.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Auth token ─────────────────────────────────────────────────────────
  String? get accessToken => _prefs.getString(_keyAccessToken);
  Future<void> setAccessToken(String token) =>
      _prefs.setString(_keyAccessToken, token);
  Future<void> clearAccessToken() => _prefs.remove(_keyAccessToken);

  // ── User info ──────────────────────────────────────────────────────────
  String? get userId => _prefs.getString(_keyUserId);
  Future<void> setUserId(String id) => _prefs.setString(_keyUserId, id);

  String? get userRole => _prefs.getString(_keyUserRole);
  Future<void> setUserRole(String role) =>
      _prefs.setString(_keyUserRole, role);

  /// Full serialised [AuthUserModel] JSON string.
  String? get userJson => _prefs.getString(_keyUserJson);
  Future<void> setUserJson(String json) =>
      _prefs.setString(_keyUserJson, json);

  // ── App state ──────────────────────────────────────────────────────────
  bool get isOnboardingDone => _prefs.getBool(_keyOnboardingDone) ?? false;
  Future<void> completeOnboarding() =>
      _prefs.setBool(_keyOnboardingDone, true);

  // ── Settings ───────────────────────────────────────────────────────────
  String? get language => _prefs.getString(_keyLanguage);
  Future<void> setLanguage(String lang) =>
      _prefs.setString(_keyLanguage, lang);

  /// 'employee' | 'employer' — selected during onboarding account-type step.
  String? get accountType => _prefs.getString(_keyAccountType);
  Future<void> setAccountType(String type) =>
      _prefs.setString(_keyAccountType, type);

  String? get themeModeString => _prefs.getString(_keyThemeMode);
  Future<void> setThemeModeString(String mode) =>
      _prefs.setString(_keyThemeMode, mode);

  // ── Session helpers ────────────────────────────────────────────────────
  bool get hasSession => accessToken != null && accessToken!.isNotEmpty;

  Future<void> clearSession() async {
    await Future.wait([
      clearAccessToken(),
      _prefs.remove(_keyUserId),
      _prefs.remove(_keyUserRole),
      _prefs.remove(_keyUserJson),
    ]);
  }
}
