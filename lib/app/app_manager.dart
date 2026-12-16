import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppManager {
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
}
