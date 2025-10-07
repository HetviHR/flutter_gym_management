import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'pages/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // On desktop targets (Windows, macOS, Linux) when not running on web,
  // initialize the ffi implementation so sqflite's global API works.
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    try {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    } catch (e) {
      // If ffi init isn't available in this environment, ignore and fall back.
      // In a local dev setup make sure to run `flutter pub get` to fetch
      // sqflite_common_ffi so desktop DB works.
      debugPrint('sqflite ffi init failed: $e');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFF6A1B9A); // rich purple
    final secondary = const Color(0xFFFF7043); // orange accent

    return MaterialApp(
      title: 'Gym Management System',
      theme: ThemeData(
        colorScheme: ColorScheme(
          brightness: Brightness.light,
          primary: primary,
          onPrimary: Colors.white,
          secondary: secondary,
          onSecondary: Colors.white,
          error: Colors.red.shade700,
          onError: Colors.white,
          // 'background' and 'onBackground' are deprecated in recent
          // Flutter versions; prefer using 'surface' and 'onSurface'.
          surface: Colors.grey.shade50,
          onSurface: Colors.black87,
        ),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 4,
          centerTitle: true,
        ),
        // card styling is applied directly on Card widgets for compatibility
        chipTheme: ChipThemeData(
          backgroundColor: Colors.grey.shade100,
          selectedColor: primary.withOpacity(0.9),
          labelStyle: const TextStyle(color: Colors.black87),
          secondaryLabelStyle: const TextStyle(color: Colors.white),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFFF7043),
        ),
      ),
      home: const HomePage(),
    );
  }
}
