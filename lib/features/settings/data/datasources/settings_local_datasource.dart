import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/app_settings.dart';

abstract class SettingsLocalDataSource {
  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
  Future<void> toggleBookmark(int chapterNumber);
  Future<void> setLastReadChapter(int chapterNumber);
  Future<void> setFontFamily(String family);
  Future<void> setFontScale(double scale);
  Future<void> setReadingMode(ReadingMode mode);
  Future<void> setNotificationsEnabled(bool enabled);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final SharedPreferences sharedPreferences;

  static const String _fontFamilyKey = 'fontFamily';
  static const String _fontScaleKey = 'fontScale';
  static const String _bookmarksKey = 'bookmarks';
  static const String _lastReadChapterKey = 'lastReadChapter';
  static const String _readingModeKey = 'readingMode';
  static const String _notificationsEnabledKey = 'notificationsEnabled';

  SettingsLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<AppSettings> getSettings() async {
    final fontFamily = sharedPreferences.getString(_fontFamilyKey) ?? 'Rabat';
    final fontScale = sharedPreferences.getDouble(_fontScaleKey) ?? 1.0;
    final bookmarks = sharedPreferences.getStringList(_bookmarksKey)?.map(int.parse).toList() ?? [];
    final lastReadChapter = sharedPreferences.getInt(_lastReadChapterKey);
    final readingModeIndex = sharedPreferences.getInt(_readingModeKey) ?? 0;
    final notificationsEnabled = sharedPreferences.getBool(_notificationsEnabledKey) ?? true;

    return AppSettings(
      fontFamily: fontFamily,
      fontScale: fontScale,
      bookmarks: bookmarks,
      lastReadChapter: lastReadChapter,
      readingMode: ReadingMode.values[readingModeIndex],
      notificationsEnabled: notificationsEnabled,
    );
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await sharedPreferences.setString(_fontFamilyKey, settings.fontFamily);
    await sharedPreferences.setDouble(_fontScaleKey, settings.fontScale);
    await sharedPreferences.setStringList(_bookmarksKey, settings.bookmarks.map((e) => e.toString()).toList());
    if (settings.lastReadChapter != null) {
      await sharedPreferences.setInt(_lastReadChapterKey, settings.lastReadChapter!);
    }
    await sharedPreferences.setInt(_readingModeKey, settings.readingMode.index);
    await sharedPreferences.setBool(_notificationsEnabledKey, settings.notificationsEnabled);
  }

  @override
  Future<void> toggleBookmark(int chapterNumber) async {
    final bookmarks = sharedPreferences.getStringList(_bookmarksKey) ?? [];
    final chapterStr = chapterNumber.toString();
    if (bookmarks.contains(chapterStr)) {
      bookmarks.remove(chapterStr);
    } else {
      bookmarks.add(chapterStr);
    }
    await sharedPreferences.setStringList(_bookmarksKey, bookmarks);
  }

  @override
  Future<void> setLastReadChapter(int chapterNumber) async {
    await sharedPreferences.setInt(_lastReadChapterKey, chapterNumber);
  }

  @override
  Future<void> setFontFamily(String family) async {
    await sharedPreferences.setString(_fontFamilyKey, family);
  }

  @override
  Future<void> setFontScale(double scale) async {
    await sharedPreferences.setDouble(_fontScaleKey, scale);
  }

  @override
  Future<void> setReadingMode(ReadingMode mode) async {
    await sharedPreferences.setInt(_readingModeKey, mode.index);
  }

  @override
  Future<void> setNotificationsEnabled(bool enabled) async {
    await sharedPreferences.setBool(_notificationsEnabledKey, enabled);
  }
}
