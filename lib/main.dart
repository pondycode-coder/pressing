import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'app.dart';
import 'core/constants/seed_demo_data.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'fr_FR';
  seedDemoData();
  runApp(const ProviderScope(child: ServicexpressApp()));
}
