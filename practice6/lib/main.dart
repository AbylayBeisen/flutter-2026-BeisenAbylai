import 'package:flutter/material.dart';
import 'routes.dart';
import 'students_screen.dart';
import 'details_screen.dart';
import 'edit_screen.dart';
import 'students.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      initialRoute: Routes.students,
      routes: {
        Routes.students: (context) => const StudentsScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == Routes.student) {
          final student = settings.arguments as Student;
          return MaterialPageRoute(
            builder: (context) => DetailScreen(student: student),
          );
        }
        if (settings.name == Routes.edit) {
          final student = settings.arguments as Student;
          return MaterialPageRoute<String>(
            builder: (context) => EditScreen(student: student),
          );
        }
        return null;
      },
    );
  }
}