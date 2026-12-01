import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/services.dart';
import 'app/theme.dart';
import 'pages/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Storage.init();
  await Sound.init();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: JColors.night,
  ));
  runApp(const JpbApp());
}

class JpbApp extends StatelessWidget {
  const JpbApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JPB · Juegos para Beber',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const SplashPage(),
    );
  }
}
