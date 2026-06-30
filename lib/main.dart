import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // The app still starts and shows a configuration hint in the UI.
  }

  runApp(const JonasDriveApp());
}

class JonasDriveApp extends StatelessWidget {
  const JonasDriveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Jonas Drive',
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}
