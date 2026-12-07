import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'shared/widgets/branded_home.dart';

void main() {
  runApp(const NikoWirraApp());
}

class NikoWirraApp extends StatelessWidget {
  const NikoWirraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NikoWirra',
      debugShowCheckedModeBanner: false,
      theme: buildWirraTheme(),
      home: const BrandedHome(),
    );
  }
}
