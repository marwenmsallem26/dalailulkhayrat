import 'package:get_it/get_it.dart';
import '../data/chapters/chapters_data.dart';
import '../../features/chapters/data/datasources/chapter_local_datasource.dart';
import '../../features/chapters/data/repositories/chapter_repository_impl.dart';
import '../../features/chapters/domain/repositories/chapter_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/chapters/presentation/bloc/chapters_bloc.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/data/datasources/settings_local_datasource.dart';
import '../../features/chapters/domain/usecases/get_chapters.dart';
import '../../features/chapters/domain/usecases/get_hizb_of_the_day.dart';
import '../services/notification_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // Core
  sl.registerLazySingleton(() => NotificationService());

  // Features - Chapters
  sl.registerFactory(() => ChaptersBloc(
    getChapters: sl(),
    getHizbOfTheDay: sl(),
  ));

  sl.registerLazySingleton(() => GetChapters(sl()));
  sl.registerLazySingleton(() => GetHizbOfTheDay(sl()));

  sl.registerLazySingleton<ChapterRepository>(
    () => ChapterRepositoryImpl(localDataSource: sl()),
  );

  sl.registerLazySingleton<ChapterLocalDataSource>(
    () => ChapterLocalDataSourceImpl(),
  );

  // Features - Settings
  sl.registerFactory(() => SettingsBloc(sl(), sl()));

  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl()),
  );

  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSourceImpl(sl()),
  );
}
