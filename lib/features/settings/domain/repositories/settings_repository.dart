import '../entities/app_settings.dart';

abstract class SettingsRepository {
  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
  Future<void> toggleBookmark(int chapterNumber);
  Future<void> setLastReadChapter(int chapterNumber);
  Future<void> setFontFamily(String family);
  Future<void> setFontScale(double scale);
  Future<void> setReadingMode(ReadingMode mode);
  Future<void> setNotificationsEnabled(bool enabled);
}
