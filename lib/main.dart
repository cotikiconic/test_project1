import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/shared_preferences_service.dart';
import 'models/user.dart' as app_models;
import 'pages/login_page.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ozdhdsrgugihpqnbjeqh.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im96ZGhkc3JndWdpaHBxbmJqZXFoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIyOTk4OTIsImV4cCI6MjA3Nzg3NTg5Mn0.rGXbmoSZu5-57XcvVKGPcefVrclAxx6E6GOkp27tTr4',
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // Добавляем именованные маршруты
      routes: {
        '/login': (context) => LoginPage(),
        '/home': (context) => FutureBuilder<app_models.User?>(
          future: SharedPreferencesService.getUser(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            if (snapshot.hasData && snapshot.data != null) {
              return HomePage(user: snapshot.data!);
            }
            return LoginPage();
          },
        ),
      },
      home: FutureBuilder<app_models.User?>(
        future: SharedPreferencesService.getUser(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(body: Center(child: CircularProgressIndicator()));
          }

          if (snapshot.hasData && snapshot.data != null) {
            return HomePage(user: snapshot.data!);
          }

          return LoginPage();
        },
      ),
    );
  }
}