import 'package:flutter/material.dart';

import 'screens/onboarding/splash_screen.dart';
import 'screens/onboarding/onboarding1_screen.dart';
import 'screens/onboarding/onboarding2_screen.dart';
import 'screens/onboarding/onboarding3_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/home/favorites_screen.dart';
import 'screens/home/folders_screen.dart';
import 'screens/home/calendar_screen.dart';
import 'screens/home/profile_screen.dart';
import 'screens/home/create_note_screen.dart';
import 'screens/home/note_detail_screen.dart';
import 'screens/home/search_screen.dart';
import 'screens/home/settings_screen.dart';
import 'screens/home/reminders_screen.dart';
import 'screens/overlay/overlay_mini_screen.dart';

// OVERLAY ENTRY - Bubble click panna idhu dhaan run aagum
@pragma("vm:entry-point")
void overlayMain() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: OverlayMiniScreen(),
    ),
  );
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MindnoteApp());
}

class MindnoteApp extends StatelessWidget {
  const MindnoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF6C4DFF);
    const background = Color(0xFFF8F7FF);
    const darkText = Color(0xFF27213A);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mindnote',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: background,
        primaryColor: purple,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          primary: purple,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: darkText,
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFECE9F5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFECE9F5)),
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
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: purple,
          unselectedItemColor: Color(0xFF9993A8),
          type: BottomNavigationBarType.fixed,
          elevation: 10,
        ),
      ),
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
      },
    );
  }
}
