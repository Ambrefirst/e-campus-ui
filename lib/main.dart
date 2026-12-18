import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state.dart';
import 'theme.dart';
import 'screens/main_shell.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const EcampusApp(),
    ),
  );
}

class EcampusApp extends StatelessWidget {
  const EcampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'eCampus — navigation sociale adaptée au campus',
      debugShowCheckedModeBanner: false,
      theme: EcampusTheme.lightTheme,
      home: const MainShell(),
    );
  }
}
