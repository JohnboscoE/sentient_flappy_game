import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:sentient_flappy/splash_screen.dart';



Future<void> main() async {
  //runApp(MyApp());
  runApp(DevicePreview(enabled: false, builder: (context) => MyApp()));
  //MusicManager.playBackgroundMusic();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: SplashScreen());
  }
}