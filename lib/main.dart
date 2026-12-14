import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'ui/game_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const Lig4App());
}

class Lig4App extends StatelessWidget {
  const Lig4App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lig 4',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF37474F)),
        useMaterial3: true,
      ),
      home: const GamePage(),
    );
  }
}
