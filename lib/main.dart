import 'package:flutter/material.dart';
import 'features/safety/ui/screens/permission_setup_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WomensSafetyApp());
}

class WomensSafetyApp extends StatelessWidget {
  const WomensSafetyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Safety Alert',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE91E8C),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const PermissionSetupScreen(),
    );
  }
}
