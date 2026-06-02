import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate_common/study_mate_common.dart';

import 'package:peer_app/main.dart';

void main() {
  testWidgets('Peer app renders StudyFinder shell', (WidgetTester tester) async {
    FirebaseService().init(sessionId: 'test-peer-session');

    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('StudyFinder (Peer)'), findsOneWidget);
    expect(find.text('Suggested Groups'), findsOneWidget);
    expect(find.text('Suggested Students'), findsOneWidget);

    FirebaseService().stopLocalSyncForTesting();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
