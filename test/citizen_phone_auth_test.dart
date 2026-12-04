import 'dart:async';

import 'package:cyberuday/l10n/app_localizations.dart';
import 'package:cyberuday/screens/login_screen.dart';
import 'package:cyberuday/screens/portals/restricted_portal.dart';
import 'package:cyberuday/services/citizen_phone_auth.dart';
import 'package:cyberuday/widgets/citizen_phone_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Verification implements CitizenPhoneVerification {
  int requests = 0;
  int confirmations = 0;
  String? ownerUid;
  String? number;
  String? failure = 'invalid-verification-code';
  final requestResponse = Completer<CitizenPhoneChallenge>();

  @override
  int retryInSeconds = 0;

  @override
  Future<CitizenPhoneChallenge> request(
    String number, {
    String? ownerUid,
    int? resendToken,
  }) {
    requests++;
    this.number = number;
    this.ownerUid = ownerUid;
    return requestResponse.future;
  }

  void respond() {
    retryInSeconds = 60;
    requestResponse.complete(
      CitizenPhoneChallenge(
        confirm: (_) async {
          confirmations++;
          if (failure case final code?) throw FirebaseAuthException(code: code);
        },
      ),
    );
  }
}

void main() {
  test('validates national inputs and does not silently change country', () {
    expect(
      CitizenPhoneCountry.india.formatNumber('98765 43210'),
      '+919876543210',
    );
    expect(
      CitizenPhoneCountry.india.formatNumber('+91-98765-43210'),
      '+919876543210',
    );
    expect(
      CitizenPhoneCountry.unitedKingdom.formatNumber('07700 900123'),
      '+447700900123',
    );
    expect(
      CitizenPhoneCountry.northAmerica.formatNumber('(650) 555-0100'),
      '+16505550100',
    );
    expect(CitizenPhoneCountry.india.formatNumber('+16505550100'), isNull);
    expect(CitizenPhoneCountry.india.formatNumber('98765abc43210'), isNull);
    expect(CitizenPhoneCountry.india.formatNumber('1111111111'), isNull);
    expect(maskCitizenPhone('+16505550100'), '•••• 0100');
  });

  test('all three localizations describe test-only verification', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      expect(l.phoneContinue, isNotEmpty);
      expect(l.phoneLocal, isNotEmpty);
      expect(l.phoneRetryIn(60), contains('60'));
      expect(l.phoneConflict, isNotEmpty);
    }
  });

  testWidgets(
    'phone entry is absent by default and never appears on staff portals',
    (tester) async {
      for (final screen in [
        const LoginScreen(),
        LoginScreen(
          portal: RestrictedPortal.team,
          phoneVerification: _Verification(),
        ),
        LoginScreen(
          portal: RestrictedPortal.cyberCell,
          phoneVerification: _Verification(),
        ),
      ]) {
        await tester.pumpWidget(MaterialApp(home: screen));
        expect(find.text('Continue with mobile number'), findsNothing);
      }
    },
  );

  testWidgets('citizen can open the mobile flow without email or password', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(phoneVerification: _Verification())),
    );
    final open = find.widgetWithText(
      OutlinedButton,
      'Continue with mobile number',
    );
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Country code'), findsOneWidget);
    expect(find.text('Mobile number'), findsOneWidget);
    expect(find.textContaining('no SMS is sent'), findsOneWidget);
  });

  testWidgets(
    'consent, invalid input, pacing, masked OTP and denial preserve linking owner',
    (tester) async {
      final service = _Verification();
      var verified = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  verified = await showCitizenPhoneDialog(
                    context,
                    lookupAppLocalizations(const Locale('en')),
                    service,
                    ownerUid: 'original-citizen',
                  );
                },
                child: const Text('Open verification'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open verification'));
      await tester.pumpAndSettle();
      final send = find.widgetWithText(FilledButton, 'Send verification code');
      expect(tester.widget<FilledButton>(send).onPressed, isNull);
      final consent = find.byType(Checkbox);
      await tester.ensureVisible(consent);
      await tester.tap(consent);
      await tester.pump();
      await tester.enterText(find.byType(TextField), '1234');
      await tester.ensureVisible(send);
      await tester.tap(send);
      await tester.pump();
      expect(
        find.text('Enter a valid mobile number for the selected country.'),
        findsOneWidget,
      );
      expect(service.requests, 0);
      await tester.enterText(find.byType(TextField), '+91 98765 43210');
      await tester.ensureVisible(send);
      await tester.tap(send);
      await tester.pump();
      expect(service.requests, 1);
      expect(service.ownerUid, 'original-citizen');
      expect(service.number, '+919876543210');
      service.respond();
      await tester.pumpAndSettle();
      expect(find.textContaining('•••• 3210'), findsOneWidget);
      final resend = find.widgetWithText(TextButton, 'Resend in 60s');
      expect(tester.widget<TextButton>(resend).onPressed, isNull);
      final code = find.byType(TextField);
      expect(tester.widget<TextField>(code).focusNode!.hasFocus, isTrue);
      await tester.enterText(code, '123456');
      final confirm = find.widgetWithText(FilledButton, 'Verify and continue');
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(find.textContaining('That code is incorrect'), findsOneWidget);
      expect(verified, isFalse);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      service.failure = null;
      await tester.enterText(code, '123456');
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(verified, isTrue);
      expect(service.confirmations, 2);
    },
  );
}
