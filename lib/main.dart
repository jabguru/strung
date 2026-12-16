import 'package:flutter/material.dart';
import 'package:strung/app/app.dart';
import 'package:strung/app/app_manager.dart';
import 'package:strung/core/network/endpoints.dart';

void main() async {
  await AppManager.initialize();

  Endpoints.baseUrl = 'https://strung-demo.vercel.app';

  runApp(const MyApp());
}
