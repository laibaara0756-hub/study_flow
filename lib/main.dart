import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'Splash_screen.dart';
import 'Home_Screen.dart';
import 'Profile_Screen.dart';
import 'l10n/app_localizations.dart';
import 'AppStateProvider.dart';
import 'lang_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: const MyApp(), // Ab ye MyApp ko successfully dhoond sakega
    ),
  );
}

// 1. MyApp class ko sahi se define kiya taake MaterialApp sahi se load ho
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkMode = true;

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appLocale = Provider.of<AppStateProvider>(context).locale;

    final lightTheme = ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
      cardColor: Colors.grey.shade100,
      colorScheme: ColorScheme.light(
        primary: const Color(0xFF6C63FF),
        secondary: const Color(0xFF00D2FF),
        surface: Colors.white,
        onSurface: Colors.black87,
        outlineVariant: Colors.grey.shade300,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: Color(0xFF6C63FF),
        unselectedItemColor: Colors.grey,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.black87),
        bodyMedium: TextStyle(color: Colors.black54),
      ),
    );

    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFF0F111A),
      cardColor: const Color(0xFF1A1F2E),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF6C63FF),
        secondary: Color(0xFF00D2FF),
        surface: Color(0xFF1A1F2E),
        onSurface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1A1F2E),
        selectedItemColor: Color(0xFF6C63FF),
        unselectedItemColor: Colors.grey,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white70),
      ),
    );

    return MaterialApp(
      title: 'Study Flow AI',
      debugShowCheckedModeBanner: false, // Debug banner ko hide karne ke liye
      locale: appLocale,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: lightTheme,
      darkTheme: darkTheme,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('ur'),
        Locale('de'),
        Locale('fr'),
      ],
      home: const StudyFlowSplashScreen(),
      routes: {
        'StudyApp': (context) => StudyApp(
          onLocaleChange: (Locale newLocale) {
            Provider.of<AppStateProvider>(context, listen: false).setLocale(newLocale);
          },
        ),
        'ProfileScreen': (context) => ProfileScreen(
          isDark: isDarkMode,
          studentName: 'Laiba Sabir',
          averageScore: 85,
          onNameChanged: (newName) {},
          onScoreChanged: (newScore) {},
        ),
      },
    );
  }
}