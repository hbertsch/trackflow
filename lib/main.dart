import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'services/event_repository.dart';
import 'services/notification_service.dart';
import 'services/storage/file_storage.dart';
import 'state/event_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.initialize();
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

    return MaterialApp(
      title: 'TrackFlow',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: darkTheme,
      darkTheme: darkTheme,
      home: const HomeScreen(),
    );
  }
}
