import 'dart:async';
import 'dart:io';

import 'package:cyberuday/screens/home/pages/accessible_file_review_page.dart';
import 'package:cyberuday/services/accessible_file_review.dart';
import 'package:cyberuday/services/file_hash_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = AccessibleFileReview.channel;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'streaming fingerprint is exact and capped; a renamed file is not an APK',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'ds04-fingerprint-test',
      );
      addTearDown(() => dir.delete(recursive: true));
      final file = await File('${dir.path}/sample').writeAsString('hello');
      expect(await sha256ForReference(file.path, maxBytes: 4), isNull);
      final result = await inspectStagedFile((
        reference: file.path,
        name: 'sample.apk',
        size: 5,
        zip: false,
        mime: null,
      ));
      expect(
        result.sha256,
        '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824',
      );
      expect(result.status, FileInspectionStatus.partial);
      expect(result.signature!.status, ApkVerificationStatus.unavailable);
      expect(result.observations, [FileObservation.formatMismatch]);
    },
  );

  test(
    'scope cap is enforced and skipped files have no invented fingerprint',
    () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'pick') return {'total': 21};
        return {'name': 'sample', 'issue': 'limit'};
      });
      const review = AccessibleFileReview();
      await expectLater(
        review.pick('test', folder: true),
        throwsFormatException,
      );
      final skipped = await review.next('test');
      expect(skipped?.status, FileInspectionStatus.limited);
      expect(skipped?.sha256, isNull);
    },
  );

  testWidgets(
    'explicit consent is required and cancelled picker work may not start a scan',
    (tester) async {
      tester.view.physicalSize = const Size(412, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final active = ValueNotifier(true);
      addTearDown(active.dispose);
      final calls = <String>[];
      final pending = Completer<Map<String, Object?>>();
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return call.method == 'pick' ? pending.future : null;
      });
      await tester.pumpWidget(
        MaterialApp(home: AccessibleFileReviewPage(sessionActive: active)),
      );
      await tester.pumpAndSettle();
      final choose = find.widgetWithText(OutlinedButton, 'Choose folder');
      expect(tester.widget<OutlinedButton>(choose).onPressed, isNull);
      expect(calls, isEmpty);
      await tester.tap(find.byKey(const Key('file-review-consent')));
      await tester.pump();
      await tester.tap(choose);
      await tester.pump();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      pending.complete({'total': 1});
      await tester.pumpAndSettle();
      expect(calls, containsAllInOrder(['pick', 'cancel']));
      expect(calls, isNot(contains('next')));
      expect(
        find.text('Review cancelled. No partial results kept.'),
        findsOneWidget,
      );
    },
  );
}
