import 'package:flutter/material.dart';
import 'package:strung/app/app.dart';
import 'package:strung/app/app_manager.dart';
import 'package:strung/core/network/endpoints.dart';

void main() async {
  await AppManager.initialize();

  Endpoints.baseUrl = 'https://api.example.com';

  runApp(const MyApp());
}
