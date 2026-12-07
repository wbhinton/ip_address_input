import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ip_address_keypad/ip_address_keypad.dart';

void main() {
  testWidgets('IpAddressInput renders correctly with default values', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: IpAddressInput(onCompleted: (_) {})),
      ),
    );

    // Verify hint text is visible
    expect(find.text('10.0.0.1'), findsOneWidget);

    // Verify AP Mode button is visible by default
    expect(find.text('AP MODE (10.0.0.1)'), findsOneWidget);
  });

  testWidgets(
    'IpAddressInput hides AP Mode button when showApModeButton is false',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IpAddressInput(onCompleted: (_) {}, showApModeButton: false),
          ),
        ),
      );

      // Verify AP Mode button is not visible
      expect(find.text('AP MODE (10.0.0.1)'), findsNothing);
    },
  );

  testWidgets(
    'IpAddressInput renders custom AP Mode IP address and triggers completion',
    (WidgetTester tester) async {
      String completedIp = '';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IpAddressInput(
              onCompleted: (ip) {
                completedIp = ip;
              },
              apModeIpAddress: '192.168.4.1',
            ),
          ),
        ),
      );

      // Verify custom AP Mode button text is visible
      expect(find.text('AP MODE (192.168.4.1)'), findsOneWidget);

      // Tap the button and verify onCompleted is triggered with the correct value
      await tester.tap(find.text('AP MODE (192.168.4.1)'));
      await tester.pump();

      expect(completedIp, '192.168.4.1');
    },
  );

  testWidgets('IpAddressInput renders dynamically in landscape orientation', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: IpAddressInput(onCompleted: (_) {})),
      ),
    );

    // Verify Row widget exists (used for landscape layout)
    expect(find.byType(Row), findsWidgets);
    expect(find.text('AP MODE (10.0.0.1)'), findsOneWidget);
  });

  testWidgets('hintText disappears when the input field gets focus', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: IpAddressInput(onCompleted: (_) {}, hintText: '192.168.1.1'),
        ),
      ),
    );

    // Hint text is visible initially
    expect(find.text('192.168.1.1'), findsOneWidget);

    // Focus the text field
    final finder = find.byType(TextFormField);
    await tester.tap(finder);
    await tester.pumpAndSettle();

    // Hint text should disappear
    expect(find.text('192.168.1.1'), findsNothing);
  });

  // Regression for 1.x: the field came from the SDK material library and
  // threw in MaterialLocalizations.of under a material_ui MaterialApp,
  // including with non-English localizations.
  for (final locale in const [Locale('en'), Locale('de')]) {
    testWidgets(
      'builds under material_ui localizations (${locale.languageCode})',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            supportedLocales: const [Locale('en'), Locale('de')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: Scaffold(body: IpAddressInput(onCompleted: (_) {})),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(TextFormField), findsOneWidget);

        await tester.tap(find.text('1'));
        await tester.pump();
        expect(find.widgetWithText(TextFormField, '1'), findsOneWidget);
      },
    );
  }
}
