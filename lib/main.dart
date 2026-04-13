import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/injection/injection_container.dart' as di;
import 'features/chapters/presentation/bloc/chapters_bloc.dart';
import 'features/chapters/presentation/bloc/chapters_event.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/settings/presentation/bloc/settings_event.dart';
import 'features/settings/presentation/bloc/settings_state.dart';
import 'features/home/presentation/splash_screen.dart';
import 'features/home/presentation/index_page.dart';
import 'features/bookmarks/presentation/bookmarks_page.dart';
import 'core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    debugPrint('Initializing Dependency Injection...');
    await di.init();
    
    debugPrint('Initializing Notification Service...');
    final notificationService = NotificationService();
    await notificationService.init();
    
    debugPrint('Scheduling default daily reminders...');
    try {
      await notificationService.scheduleDailyReminder(
        id: 1,
        title: 'وقت الورد الصباحي',
        body: 'حان الآن وقت قراءة ورد دلائل الخيرات ليومك',
        hour: 5,
        minute: 30,
      ).timeout(const Duration(seconds: 5));
      
      await notificationService.scheduleDailyReminder(
        id: 2,
        title: 'وقت الورد المسائي',
        body: 'لا تنسى ورد دلائل الخيرات في هذا المساء المبارك',
        hour: 17,
        minute: 0,
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Scheduling error (continuing): $e');
    }
    
    debugPrint('Initialization complete.');
  } catch (e) {
    debugPrint('Initialization error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => di.sl<SettingsBloc>()..add(LoadSettingsEvent()),
        ),
        BlocProvider(
          create: (_) => di.sl<ChaptersBloc>()..add(LoadChaptersEvent()),
        ),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          double fontScale = 1.0;
          String fontFamily = 'Rabat';
          
          if (state is SettingsLoaded) {
            fontScale = state.settings.fontScale;
            fontFamily = state.settings.fontFamily;
          }

          return MaterialApp(
            title: 'دلائل الخيرات الشريفة',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              fontFamily: fontFamily,
              scaffoldBackgroundColor: const Color(0xFFD6C5A1),
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF912C21), // الأحمر العريق كبذرة للألوان
                primary: const Color(0xFF912C21),
                secondary: const Color(0xFF2E5A27), // الأخضر الروحاني
                surface: const Color(0xFFD6C5A1),
                onSurface: const Color(0xFF21130D),
                onPrimary: const Color(0xFFD6C5A1),
              ),
              appBarTheme: AppBarTheme(
                backgroundColor: const Color(0xFF21130D),
                foregroundColor: const Color(0xFFD6C5A1),
                elevation: 0,
                centerTitle: true,
                iconTheme: const IconThemeData(color: Color(0xFFD6C5A1)),
                titleTextStyle: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD6C5A1),
                  fontFamily: fontFamily,
                ),
              ),
              cardTheme: CardThemeData(
                color: const Color(0xFFD6C5A1),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                  side: const BorderSide(color: Color(0x2621130D), width: 1.2),
                ),
              ),
              textTheme: const TextTheme(
                displayLarge: TextStyle(fontFamily: 'Rabat', color: Color(0xFF21130D), fontWeight: FontWeight.bold),
                headlineMedium: TextStyle(fontFamily: 'Rabat', color: Color(0xFF21130D), fontWeight: FontWeight.bold),
                bodyLarge: TextStyle(fontFamily: 'Rabat', color: Color(0xFF21130D), fontSize: 18),
                bodyMedium: TextStyle(fontFamily: 'Rabat', color: Color(0xFF21130D), fontSize: 16),
              ),
            ),
            home: const SplashScreen(),
            routes: {
              '/index': (context) => const IndexPage(),
              '/bookmarks': (context) => const BookmarksPage(),
            },
            builder: (context, child) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(fontScale),
                  ),
                  child: child!,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
