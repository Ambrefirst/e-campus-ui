import 'package:e_campus_ui/main.dart';
import 'package:e_campus_ui/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Widget _app() {
  return ChangeNotifierProvider(
    create: (_) => AppState(),
    child: const EcampusApp(),
  );
}

void main() {
  testWidgets('affiche l\'écran de connexion au démarrage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app());

    expect(find.text('Connexion eCampus'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Bonjour, Amina.'), findsNothing);
  });

  testWidgets('la connexion simulée étudiante ouvre l\'accueil', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.widgetWithText(ElevatedButton, 'Se connecter'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('Bonjour, Amina.'), findsOneWidget);
  });
}
