import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource localDataSource;

  SettingsRepositoryImpl(this.localDataSource);

  @override
  Future<AppSettings> getSettings() async {
    return await localDataSource.getSettings();
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await localDataSource.saveSettings(settings);
  }

  @override
  Future<void> toggleBookmark(int chapterNumber) async {
    await localDataSource.toggleBookmark(chapterNumber);
  }

  @override
  Future<void> setLastReadChapter(int chapterNumber) async {
    await localDataSource.setLastReadChapter(chapterNumber);
  }

  @override
  Future<void> setFontFamily(String family) async {
    await localDataSource.setFontFamily(family);
  }

  @override
  Future<void> setFontScale(double scale) async {
    await localDataSource.setFontScale(scale);
  }

  @override
  Future<void> setReadingMode(ReadingMode mode) async {
    await localDataSource.setReadingMode(mode);
  }

  @override
  Future<void> setNotificationsEnabled(bool enabled) async {
    await localDataSource.setNotificationsEnabled(enabled);
  }
}
