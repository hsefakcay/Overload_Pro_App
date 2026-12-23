import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class AppInit {
  const AppInit._();

  static Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized();

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Draw behind the system bars; app bars pick the icon brightness that
    // matches the theme.
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
    );
  }
}
