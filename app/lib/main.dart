import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'screens/splash_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/home/owner_home_screen.dart';
import 'screens/home/sitter_home_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/chat/chat_list_screen.dart';

void main() {
  runApp(const QodexPetApp());
}

class ThemeController extends ChangeNotifier {
  ThemeMode mode;
  ThemeController({ThemeMode? initial}) : mode = initial ?? ThemeMode.system;

  void toggleDark(bool isDark) {
    mode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}

class QodexPetApp extends StatefulWidget {
  const QodexPetApp({super.key});

  static final ThemeController themeController = ThemeController(
    initial: SchedulerBinding.instance.platformDispatcher.platformBrightness == Brightness.dark
        ? ThemeMode.dark
        : ThemeMode.light,
  );

  @override
  State<QodexPetApp> createState() => _QodexPetAppState();
}

class _QodexPetAppState extends State<QodexPetApp> {
  @override
  void initState() {
    super.initState();
    QodexPetApp.themeController.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    QodexPetApp.themeController.removeListener(_onThemeChanged);
    super.dispose();
  }

  void _onThemeChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryRed = const Color(0xFFE50914);
    const Color backgroundWhite = Colors.white;
    final Color darkSurface = const Color(0xFF121212);

    final ThemeData lightTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryRed,
        primary: primaryRed,
        secondary: primaryRed,
        surface: backgroundWhite,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: backgroundWhite,
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundWhite,
        foregroundColor: primaryRed,
        elevation: 0.5,
        centerTitle: true,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryRed,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          splashFactory: InkRipple.splashFactory,
          animationDuration: const Duration(milliseconds: 140),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryRed.withValues(alpha: 0.4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryRed.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryRed, width: 1.5),
        ),
      ),
      useMaterial3: true,
    );

    final ThemeData darkTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryRed,
        primary: primaryRed,
        secondary: primaryRed,
        surface: darkSurface,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: darkSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF121212),
        foregroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryRed,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Colors.white, width: 1.5),
        ),
      ),
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'Qodex Pet',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: QodexPetApp.themeController.mode,
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName: (_) => const SplashScreen(),
        RoleSelectionScreen.routeName: (_) => const RoleSelectionScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        SignupScreen.routeName: (_) => const SignupScreen(),
        OwnerHomeScreen.routeName: (_) => const OwnerHomeScreen(),
        SitterHomeScreen.routeName: (_) => const SitterHomeScreen(),
        '/settings': (_) => const SettingsScreen(),
        '/chat': (_) => const ChatListScreen(),
      },
    );
  }
}
