import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'home_screen.dart';

void main() {
  runApp(const MyApp());
}

// We change MyApp to a StatefulWidget so it can store and update the authentication state.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // holds auth state
  bool _isLoggedIn = false;
  // loader state while reading persistence
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final loginDateStr = prefs.getString('loginDate');

    if (isLoggedIn && loginDateStr != null) {
      try {
        final loginDate = DateTime.parse(loginDateStr);
        final now = DateTime.now();

        // Compare only date parts: year, month, and day
        final today = DateTime(now.year, now.month, now.day);
        final storedDate = DateTime(loginDate.year, loginDate.month, loginDate.day);

        if (storedDate == today) {
          setState(() {
            _isLoggedIn = true;
            _isLoading = false;
          });
          return;
        } else {
          // Expiration: different date (session timeout)
          await prefs.setBool('isLoggedIn', false);
          await prefs.remove('loginDate');
        }
      } catch (e) {
        // Fallback for corrupt data
        await prefs.setBool('isLoggedIn', false);
        await prefs.remove('loginDate');
      }
    }

    setState(() {
      _isLoggedIn = false;
      _isLoading = false;
    });
  }

  Future<void> _login() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('loginDate', DateTime.now().toIso8601String());
    setState(() {
      _isLoggedIn = true;
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('loginDate');
    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // Light Theme configuration
      theme: ThemeData(
        brightness: Brightness.light,
        textTheme: GoogleFonts.lexendTextTheme(
          ThemeData(brightness: Brightness.light).textTheme,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent, // Transparent background
          elevation: 0, // No shadow under the AppBar
          titleTextStyle: GoogleFonts.lexendDeca(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          iconTheme: const IconThemeData(color: Colors.black87),
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor:
                Colors.transparent, // Transparent status bar background
            statusBarIconBrightness:
                Brightness.dark, // Dark status bar icons (black)
            statusBarBrightness: Brightness.light, // For iOS
          ),
        ),
      ),

      // Dark Theme configuration
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        textTheme: GoogleFonts.lexendTextTheme(
          ThemeData(brightness: Brightness.dark).textTheme,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent, // Transparent background
          elevation: 0, // No shadow under the AppBar
          titleTextStyle: GoogleFonts.lexendDeca(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor:
                Colors.transparent, // Transparent status bar background
            statusBarIconBrightness:
                Brightness.light, // Light status bar icons (white)
            statusBarBrightness: Brightness.dark, // For iOS
          ),
        ),
      ),

      // Tell Flutter to follow the device's system theme mode (light/dark)
      themeMode: ThemeMode.system,

      // 3. We conditionally render HomeScreen or LoginScreen based on the state.
      home: _isLoading
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            )
          : (_isLoggedIn
              ? HomeScreen(onLogout: _logout)
              : LoginScreen(onLogin: _login)),
    );
  }
}
