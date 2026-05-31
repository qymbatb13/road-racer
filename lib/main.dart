import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/loading_screen.dart';
import 'services/game_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await GameData.instance.init();
  runApp(const RoadRacerApp());
}

class RoadRacerApp extends StatelessWidget {
  const RoadRacerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Road Racer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF3C3C),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LoadingScreen(),
    );
  }
}
