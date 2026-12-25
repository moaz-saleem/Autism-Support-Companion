import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:autism_support_companion/core/state/app_state.dart';
import 'package:autism_support_companion/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Splash -> Child Visual Login -> Home -> AAC Talk -> Schedule flow',
      (WidgetTester tester) async {
    final appState = AppState();
    await appState.initialize();

    await tester.pumpWidget(
      AutismSupportCompanionApp(
        appState: appState,
        useGoogleFonts: false,
      ),
    );
    await tester.pumpAndSettle();

    // Screen 1: Splash & Portal Selection
    expect(find.text('Autism Support Companion'), findsOneWidget);
    expect(find.text('Caregiver & Therapist Portal'), findsOneWidget);
    expect(find.text('Quick Sensory Login (Child)'), findsOneWidget);

    // Navigate to Child Visual Login (Screen 4)
    final childBtn = find.text('Quick Sensory Login (Child)');
    await tester.ensureVisible(childBtn);
    await tester.tap(childBtn);
    await tester.pumpAndSettle();
    expect(find.text('Who is playing today?'), findsOneWidget);

    // Enter Child Home (Screen 9)
    final enterHome = find.text('Enter Home');
    await tester.ensureVisible(enterHome);
    await tester.tap(enterHome);
    await tester.pumpAndSettle();
    expect(find.text('Hi, Leo!'), findsOneWidget);
    expect(find.text('My Routine'), findsOneWidget);
    expect(find.text('Talk to Me'), findsOneWidget);

    // Open AAC Talk Board (Screen 11) via bottom nav
    await tester.tap(find.text('AAC Talk'));
    await tester.pumpAndSettle();
    expect(find.text('AAC Talk Board'), findsOneWidget);

    // Tap AAC cards to build sentence
    await tester.tap(find.text('I want'));
    await tester.pump();
    await tester.tap(find.text('Help'));
    await tester.pump();
    expect(find.byType(Chip), findsNWidgets(2));

    // Open Schedule (Screen 15) via bottom nav
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text("Today's Schedule"), findsOneWidget);
    expect(find.text('Eat Breakfast'), findsOneWidget);

    // Open Calm Corner (Screen 19) via bottom nav
    await tester.tap(find.text('Calm'));
    await tester.pumpAndSettle();
    expect(find.text('Calm Corner'), findsOneWidget);
    expect(find.text('Breathe with Me'), findsOneWidget);
  });

  testWidgets('Caregiver login -> Dashboard -> Mood Log & Routine Builder',
      timeout: const Timeout(Duration(seconds: 20)),
      (WidgetTester tester) async {
    final appState = AppState();
    await appState.initialize();

    await tester.pumpWidget(
      AutismSupportCompanionApp(
        appState: appState,
        useGoogleFonts: false,
      ),
    );
    await tester.pumpAndSettle();

    final portalBtn = find.text('Caregiver & Therapist Portal');
    await tester.ensureVisible(portalBtn);
    await tester.tap(portalBtn);
    await tester.pumpAndSettle();
    expect(find.text('Caregiver Sign In'), findsOneWidget);

    final signInBtn = find.text('Sign In as Caregiver');
    await tester.ensureVisible(signInBtn);
    await tester.tap(signInBtn);
    await tester.pumpAndSettle();
    expect(find.text('Guardian Dashboard'), findsOneWidget);
    expect(find.text("Today's Schedule Progress"), findsOneWidget);

    // Open Mood & Incident Log
    final fullLogBtn = find.text('Full Log');
    await tester.ensureVisible(fullLogBtn);
    await tester.tap(fullLogBtn);
    await tester.pumpAndSettle();
    expect(find.text('Mood & Incident Log'), findsOneWidget);
  });
}
