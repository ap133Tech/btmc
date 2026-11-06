// lib/core/constants/storage_keys.dart

abstract class StorageKeys {
  // Secure storage keys (encrypted at rest)
  static const authToken = 'auth_token';
  static const userId = 'user_id';
  static const userRole = 'user_role'; // 'Driver' | 'Conductor'
  static const fcmToken = 'fcm_token';

  // SharedPreferences keys (non-sensitive app state / cache)
  static const userProfile = 'user_profile_json';
  static const appTheme = 'app_theme'; // 'light' | 'dark' | 'system'
  static const appLanguage = 'app_language'; // 'en' | 'hi'
  static const onboardingDone = 'onboarding_done';

  // Cached lists previously stored in Hive, now serialized JSON in prefs.
  static const notifications = 'notifications_cache';
  static const assignments = 'assignments_cache';
  static const expenseTypes = 'expense_types_cache';
  static const pendingQueue = 'pending_queue_cache';
}
