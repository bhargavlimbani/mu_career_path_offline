import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/student_dashboard.dart';
import 'screens/admin_dashboard.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/add_experience_screen.dart';
import 'screens/view_companies_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MUApp());
}

class MUApp extends StatelessWidget {
  static const Color muBlue = Color(0xFF002D72);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MU Career Path',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: muBlue,
        colorScheme: ColorScheme.fromSwatch().copyWith(secondary: muBlue),
        appBarTheme: AppBarTheme(
          backgroundColor: muBlue,
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: muBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => LoginScreen(),
        '/student': (_) => StudentDashboard(),
        '/admin': (_) => AdminDashboard(),
        '/edit_profile': (_) => EditProfileScreen(),
        '/add_experience': (_) => AddExperienceScreen(),
        '/companies': (_) => ViewCompaniesScreen(),
      },
    );
  }
}
