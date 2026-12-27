import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'screens/onboarding/splash_screen.dart';
import 'screens/onboarding/onboarding1_screen.dart';
import 'screens/onboarding/onboarding2_screen.dart';
import 'screens/onboarding/onboarding3_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/home/favorites_screen.dart';
import 'screens/home/analytics_dashboard_screen.dart';
import 'screens/home/recent_activity_screen.dart';
import 'screens/home/locked_notes_screen.dart';
import 'screens/home/edit_note_screen.dart';
import 'screens/home/rich_text_editor_screen.dart';
import 'screens/home/folders_screen.dart';
import 'screens/home/calendar_screen.dart';
import 'screens/home/profile_screen.dart';
import 'screens/home/create_note_screen.dart';
import 'screens/home/note_detail_screen.dart';
import 'screens/home/search_screen.dart';
import 'screens/home/settings_screen.dart';
import 'screens/home/reminders_screen.dart';
import 'screens/home/trash_screen.dart';
import 'screens/home/archive_screen.dart';
import 'screens/overlay/overlay_mini_screen.dart';
import 'services/notification_service.dart';

// ============================================================
// THEME CONTROLLER - Full App Theme Change Aagum
// ============================================================
class ThemeController {
  static final ValueNotifier<String> mode = ValueNotifier<String>('normal');

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    mode.value = prefs.getString('theme_mode') ?? 'normal';
  }

  static Future<void> setMode(String newMode) async {
    mode.value = newMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', newMode);
  }
}

// ============================================================
// OVERLAY ENTRY POINT
// ============================================================
@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.transparent,
        body: OverlayMiniScreen(),
      ),
    ),
  );
}

// ============================================================
// MAIN
// ============================================================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase start
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await ThemeController.load();
  await NotificationService.init();
  await AndroidAlarmManager.initialize();
  runApp(const MindnoteApp());
}

class MindnoteApp extends StatelessWidget {
  const MindnoteApp({super.key});

  static const Color purple = Color(0xFF6C4DFF);

  ThemeData _buildTheme(String mode) {
    final bool isDark = mode == 'dark';
    final bool isWarm = mode == 'warm';

    final Color background = isDark
        ? const Color(0xFF121212)
        : isWarm
        ? const Color(0xFFF6F1E7)
        : const Color(0xFFF8F7FF);

    final Color surface = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color text = isDark ? Colors.white : const Color(0xFF27213A);

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: background,
      primaryColor: purple,
      colorScheme: ColorScheme.fromSeed(
        seedColor: purple,
        primary: purple,
        surface: surface,
        brightness: isDark ? Brightness.dark : Brightness.light,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.white24 : const Color(0xFFECE9F5),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.white24 : const Color(0xFFECE9F5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: purple, width: 1.5),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: purple,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: purple,
        unselectedItemColor: const Color(0xFF9993A8),
        type: BottomNavigationBarType.fixed,
        elevation: 10,
      ),
      cardColor: surface,
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: text),
        bodyMedium: TextStyle(color: text),
        titleLarge: TextStyle(color: text, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(color: text, fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: ThemeController.mode,
      builder: (context, mode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Mindnote',
          localizationsDelegates:
              FlutterQuillLocalizations.localizationsDelegates,
          supportedLocales: FlutterQuillLocalizations.supportedLocales,
          theme: _buildTheme(mode),
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/onboarding1': (context) => const Onboarding1Screen(),
            '/onboarding2': (context) => const Onboarding2Screen(),
            '/onboarding3': (context) => const Onboarding3Screen(),
            '/login': (context) => const LoginScreen(),
            '/signup': (context) => const SignupScreen(),
            '/forgot-password': (context) => const ForgotPasswordScreen(),
            '/home': (context) => const HomeScreen(),
            '/favorites': (context) => const FavoritesScreen(),
            '/folders': (context) => const FoldersScreen(),
            '/calendar': (context) => const CalendarScreen(),
            '/profile': (context) => const ProfileScreen(),
            '/reminders': (context) => const RemindersScreen(),
            '/create_note': (context) => const CreateNoteScreen(),
            '/note_detail': (context) => const NoteDetailScreen(),
            '/search': (context) => const SearchScreen(),
            '/settings': (context) => const SettingsScreen(),
            '/trash': (context) => const TrashScreen(),
            '/archive': (context) => const ArchiveScreen(),
            '/analytics': (context) => const AnalyticsDashboardScreen(),
            '/recent_activity': (context) => const RecentActivityScreen(),
            '/locked_notes': (context) => const LockedNotesScreen(),
            '/edit_note': (context) => const EditNoteScreen(),
            '/rich_text_editor': (context) => const RichTextEditorScreen(),
          },
        );
      },
    );
  }
}
