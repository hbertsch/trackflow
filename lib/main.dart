import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:provider/provider.dart';
import 'package:medi_tracker/l10n/app_localizations.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'screens/home_screen.dart';
import 'services/event_repository.dart';
import 'services/notification_service.dart';
import 'services/storage/file_storage.dart';
import 'state/event_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize timezone data for scheduled notifications
  tz.initializeTimeZones();
  try {
    final timeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZone.identifier));
    debugPrint('Configured local timezone: ${timeZone.identifier}');
  } catch (error) {
    debugPrint('Failed to set local timezone, using default: $error');
  }
  
  await NotificationService.instance.initialize();
  
  // Check and request notification permissions on app startup
  await NotificationService.instance.checkAndRequestPermissionsOnStartup();
  
  final repository = EventRepository(FileStorage());
  runApp(
    ChangeNotifierProvider(
      create: (_) => EventController(repository: repository)..initialize(),
      child: const TrackFlowApp(),
    ),
  );
}

class TrackFlowApp extends StatelessWidget {
  const TrackFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF5C6BC0),
      brightness: Brightness.dark,
    );
    final darkScheme = baseScheme.copyWith(
      surface: const Color(0xFF1B1B1B),
      surfaceContainerHighest: const Color(0xFF222222),
    );
    final darkTheme = ThemeData(
      colorScheme: darkScheme,
      scaffoldBackgroundColor: const Color(0xFF050505),
      cardColor: const Color(0xFF1B1B1B),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF050505),
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1B1B1B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: EdgeInsets.zero,
      ),
    );

    return Consumer<EventController>(
      builder: (context, controller, _) {
        return MaterialApp(
          locale: controller.locale,
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.dark,
          theme: darkTheme,
          darkTheme: darkTheme,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('de'),
          ],
          home: const HomeScreen(),
        );
      },
    );
  }
}
