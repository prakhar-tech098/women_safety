import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:womens_safety_app/main.dart';
import 'package:womens_safety_app/features/safety/logic/sos_state.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  // ── SOSState unit tests ────────────────────────────────────────────────────

  group('SOSState', () {
    test('SOSIdle equality', () {
      expect(const SOSIdle(), const SOSIdle());
    });

    test('SOSActive carries filePath and call index', () {
      const s = SOSActive(
        filePath: '/tmp/sos.m4a',
        currentCallIndex: 0,
        totalContacts: 3,
      );
      expect(s.filePath, '/tmp/sos.m4a');
      expect(s.currentCallIndex, 0);
      expect(s.totalContacts, 3);
    });

    test('SOSRecordingOnly carries filePath', () {
      const s = SOSRecordingOnly(filePath: '/tmp/sos.m4a');
      expect(s.filePath, '/tmp/sos.m4a');
    });

    test('SOSError carries message', () {
      const s = SOSError(message: 'Something went wrong');
      expect(s.message, 'Something went wrong');
    });

    test('SOSIdle props are empty', () {
      expect(const SOSIdle().props, isEmpty);
    });

    test('SOSActive props include all fields', () {
      const s = SOSActive(
        filePath: '/tmp/sos.m4a',
        currentCallIndex: 1,
        totalContacts: 3,
      );
      expect(s.props, ['/tmp/sos.m4a', 1, 3]);
    });
  });

  // ── Widget tests ───────────────────────────────────────────────────────────

  group('WomensSafetyApp', () {
    Future<void> pumpApp(WidgetTester tester) async {
      // Simulate a standard phone screen (360 × 800 logical pixels).
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const WomensSafetyApp());
      await tester.pumpAndSettle();
    }

    testWidgets('App renders without crashing', (WidgetTester tester) async {
      await pumpApp(tester);
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('Permission screen shows all three permission tiles',
            (WidgetTester tester) async {
          await pumpApp(tester);
          expect(find.text('Microphone'), findsOneWidget);
          expect(find.text('Phone'), findsOneWidget);
          expect(find.text('Motion Sensor'), findsOneWidget);
        });

    testWidgets('Permission screen shows Permissions Required heading',
            (WidgetTester tester) async {
          await pumpApp(tester);
          expect(find.text('Permissions Required'), findsOneWidget);
        });

    testWidgets('Continue button is present on permission screen',
            (WidgetTester tester) async {
          await pumpApp(tester);
          expect(find.text('Continue to App'), findsOneWidget);
        });
  });
}
