import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/welcome/welcome_screen.dart';
import 'state/assessment_session.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AssessmentSession(),
      child: const MindUpApp(),
    ),
  );
}

class MindUpApp extends StatelessWidget {
  const MindUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MindUp',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const WelcomeScreen(),
    );
  }
}
