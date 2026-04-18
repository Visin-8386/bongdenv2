import 'package:flutter/material.dart';
import 'package:smart_home_app/app.dart';
import 'package:smart_home_app/core/constants/app_config.dart';

void main() {
  // Prominent startup banner for quick environment verification in the console.
  print(AppConfig.startupBanner);
  runApp(const SmartifyApp());
}
