import 'package:flutter/material.dart';

import 'app/app.dart';
import 'init.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeApp();
  runApp(SalesManagementApp());
}
