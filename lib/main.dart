import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'emi/ui/emi_page.dart';

void main() => runApp(const EmiApp());

class EmiApp extends StatelessWidget {
  const EmiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EMI Calculator',
      debugShowCheckedModeBanner: false,
      // Light theme only, whatever the device setting.
      theme: buildTheme(),
      themeMode: ThemeMode.light,
      home: const EmiPage(),
    );
  }
}
