
import 'package:flutter/material.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const KasMobiApp());
}

class KasMobiApp extends StatelessWidget {
  const KasMobiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KasMobi',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF4F8F7),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF008A98),
        ),
      ),
      home: const LoginPage(),
    );
  }
}
