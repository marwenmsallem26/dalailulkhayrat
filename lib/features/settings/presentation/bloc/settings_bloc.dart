import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../../../core/services/notification_service.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository repository;
  final NotificationService notificationService;

  SettingsBloc(this.repository, this.notificationService) : super(SettingsInitial()) {
    on<LoadSettingsEvent>((event, emit) async {
      emit(SettingsLoading());
      try {
        final settings = await repository.getSettings();
        emit(SettingsLoaded(settings));
      } catch (e) {
        emit(SettingsError(e.toString()));
      }
    });

    on<UpdateFontFamilyEvent>((event, emit) async {
      if (state is SettingsLoaded) {
        final currentSettings = (state as SettingsLoaded).settings;
        final newSettings = currentSettings.copyWith(fontFamily: event.fontFamily);
        emit(SettingsLoaded(newSettings));
        await repository.setFontFamily(event.fontFamily);
      }
    });

    on<UpdateFontScaleEvent>((event, emit) async {
      if (state is SettingsLoaded) {
        final currentSettings = (state as SettingsLoaded).settings;
        final newSettings = currentSettings.copyWith(fontScale: event.fontScale);
        emit(SettingsLoaded(newSettings));
        await repository.setFontScale(event.fontScale);
      }
    });

    on<ToggleBookmarkEvent>((event, emit) async {
      if (state is SettingsLoaded) {
        final currentSettings = (state as SettingsLoaded).settings;
        final bookmarks = List<int>.from(currentSettings.bookmarks);
        if (bookmarks.contains(event.chapterNumber)) {
          bookmarks.remove(event.chapterNumber);
        } else {
          bookmarks.add(event.chapterNumber);
        }
        final newSettings = currentSettings.copyWith(bookmarks: bookmarks);
        emit(SettingsLoaded(newSettings));
        await repository.toggleBookmark(event.chapterNumber);
      }
    });

    on<UpdateLastReadChapterEvent>((event, emit) async {
      if (state is SettingsLoaded) {
        final currentSettings = (state as SettingsLoaded).settings;
        final newSettings = currentSettings.copyWith(lastReadChapter: event.chapterNumber);
        emit(SettingsLoaded(newSettings));
        await repository.setLastReadChapter(event.chapterNumber);
      }
    });

    on<UpdateReadingModeEvent>((event, emit) async {
      if (state is SettingsLoaded) {
        final currentSettings = (state as SettingsLoaded).settings;
        final newSettings = currentSettings.copyWith(readingMode: event.readingMode);
        emit(SettingsLoaded(newSettings));
        await repository.setReadingMode(event.readingMode);
      }
    });

    on<ToggleNotificationsEvent>((event, emit) async {
      if (state is SettingsLoaded) {
        final currentSettings = (state as SettingsLoaded).settings;
        final newSettings = currentSettings.copyWith(notificationsEnabled: event.enabled);
        emit(SettingsLoaded(newSettings));
        await repository.setNotificationsEnabled(event.enabled);
        
        if (event.enabled) {
          await notificationService.scheduleDailyReminder(
            id: 1,
            title: 'وقت الورد الصباحي',
            body: 'حان الآن وقت قراءة ورد دلائل الخيرات ليومك',
            hour: 5,
            minute: 30,
          );
          await notificationService.scheduleDailyReminder(
            id: 2,
            title: 'وقت الورد المسائي',
            body: 'لا تنسى ورد دلائل الخيرات في هذا المساء المبارك',
            hour: 17,
            minute: 0,
          );
        } else {
          await notificationService.cancelAll();
        }
      }
    });
  }
}
