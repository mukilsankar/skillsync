import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'Screens/Auth_screens/Login_screens.dart';
import 'theme/app_theme.dart';
import 'services/theme_service.dart'; // [NEW]

import 'package:flutter/foundation.dart' show kIsWeb;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyBySSgB6MnlooXOOJFlgv1n5fBG9Hi4Iuw",
          appId: "1:920962509748:android:45cc2db5598e869433e0e1",
          messagingSenderId: "920962509748",
          projectId: "jobreq-7b966",
          storageBucket: "jobreq-7b966.firebasestorage.app",
        ),
      );
    } else {
      await Firebase.initializeApp(); // Uses google-services.json
    }
  } catch (e) {
    debugPrint("Firebase Initialization Error: $e");
  }
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    ThemeService.init();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeMode,
      builder: (context, currentMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,

          // 🌞 LIGHT THEME (DEFAULT)
          theme: AppTheme.lightTheme,

          // 🌙 DARK THEME (READY)
          darkTheme: AppTheme.darkTheme,

          // 🌗 CURRENT THEME MODE
          themeMode: currentMode,

          // 🎯 START SCREEN
          home: LoginScreens(),
        );
      },
    );
  }
}
