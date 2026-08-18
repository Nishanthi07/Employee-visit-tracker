import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';
import 'employee_visit_tracker.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  final isLoggedIn =
      prefs.getBool('is_logged_in') ?? false;

  runApp(
    EmployeeVisitTrackerApp(
      isLoggedIn: isLoggedIn,
    ),
  );
}

class EmployeeVisitTrackerApp extends StatelessWidget {
  final bool isLoggedIn;

  const EmployeeVisitTrackerApp({
    super.key,
    required this.isLoggedIn,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Employee Visit Tracker',

      theme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),

        scaffoldBackgroundColor:
        const Color(0xFFF7F9FC),

        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
        ),

        inputDecorationTheme:
        InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,

          border: OutlineInputBorder(
            borderRadius:
            BorderRadius.all(
              Radius.circular(14),
            ),
            borderSide: BorderSide.none,
          ),

          enabledBorder:
          OutlineInputBorder(
            borderRadius:
            BorderRadius.all(
              Radius.circular(14),
            ),
            borderSide: BorderSide(
              color: Color(0xFFE2E8F0),
            ),
          ),

          focusedBorder:
          OutlineInputBorder(
            borderRadius:
            BorderRadius.all(
              Radius.circular(14),
            ),
            borderSide: BorderSide(
              color: Colors.blue,
              width: 1.5,
            ),
          ),
        ),

        elevatedButtonTheme:
        ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize:
            const Size(double.infinity, 54),
            shape: RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(14),
            ),
          ),
        ),
      ),

      home: isLoggedIn
          ? const VisitListScreen()
          : const LoginScreen(),
    );
  }
}