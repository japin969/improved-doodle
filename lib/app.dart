import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/main_scaffold.dart';

/// Root aplikasi Jaylircy.
class JaylircyApp extends StatelessWidget {
  const JaylircyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jaylircy',
      theme: AppTheme.dark,
      home: const MainScaffold(),
      debugShowCheckedModeBanner: false,
    );
  }
}
