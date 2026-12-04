import 'dart:convert';
import 'dart:math';

import 'package:cyberuday/services/citizen_phone_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Runs against a disposable Auth emulator through the actual FlutterFire SDK.
/// The page shows only outcomes, never credentials or verification codes.
class CitizenPhoneEmulatorChecks extends StatefulWidget {
  const CitizenPhoneEmulatorChecks({
    super.key,
    required this.auth,
    required this.port,
  });

  final FirebaseAuth auth;
  final int port;

  @override
  State<CitizenPhoneEmulatorChecks> createState() =>
      _CitizenPhoneEmulatorChecksState();
}

class _CitizenPhoneEmulatorChecksState
    extends State<CitizenPhoneEmulatorChecks> {
  late final Future<List<String>> _result = _run();

  Future<List<String>> _run() async {
    final auth = widget.auth;
    final runId = DateTime.now().microsecondsSinceEpoch;
    final start = Random.secure().nextInt(20) * 4 + 10;
    String number(int i) =>
        '+165055501${(start + i).toString().padLeft(2, '0')}';
    final outcomes = <String>[];
    var phase = 'start';
    FirebaseCitizenPhoneAuth adapter() =>
        FirebaseCitizenPhoneAuth.forLocalEmulator(auth)!;

    void check(bool value) {
      if (!value) throw StateError('check failed');
    }

    Future<String> codeFor(String phone) async {
      final response = await http.get(
        Uri.http(
          '127.0.0.1:${widget.port}',
          '/emulator/v1/projects/${auth.app.options.projectId}/verificationCodes',
        ),
      );
      check(response.statusCode == 200);
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final matches = (body['verificationCodes'] as List)
          .whereType<Map<String, dynamic>>()
          .where((record) => record['phoneNumber'] == phone);
      final code = matches.last['code'] as String;
      check(RegExp(r'^\d{6}$').hasMatch(code));
      return code;
    }

    Future<void> reject(
      Future<void> Function() action,
      Set<String> allowed,
    ) async {
      try {
        await action();
      } on FirebaseAuthException catch (error) {
        if (allowed.contains(error.code)) return;
        rethrow;
      }
      throw StateError('unexpected success');
    }

    const conflicts = {
      'credential-already-in-use',
      'account-exists-with-different-credential',
      'phone-number-already-exists',
    };
    try {
      await auth.signOut();
      phase = 'Phone-only sign-in, duplicate request and incorrect code';
      final login = adapter();
      final first = login.request(number(0));
      await reject(() async => login.request(number(0)), {'phone-cooldown'});
      final phoneOnly = await first;
      check(login.retryInSeconds > 0);
      final code = await codeFor(number(0));
      final wrong = code == '000000' ? '111111' : '000000';
      await reject(() => phoneOnly.confirm!(wrong), {
        'invalid-verification-code',
      });
      check(auth.currentUser == null);
      await phoneOnly.confirm!(code);
      final phoneUid = auth.currentUser!.uid;
      check(
        auth.currentUser!.email == null &&
            auth.currentUser!.phoneNumber == number(0),
      );
      outcomes.add('PASS: $phase');

      phase = 'Link mobile number to email account without changing UID';
      await auth.signOut();
      final owner = await auth.createUserWithEmailAndPassword(
        email: 'mobile-check-$runId@example.test',
        password: 'Local-fixture-$runId-1',
      );
      final uid = owner.user!.uid;
      final link = await adapter().request(number(1), ownerUid: uid);
      await link.confirm!(await codeFor(number(1)));
      check(
        auth.currentUser?.uid == uid &&
            auth.currentUser?.phoneNumber == number(1),
      );
      check(
        auth.currentUser!.providerData.any((p) => p.providerId == 'password'),
      );
      outcomes.add('PASS: $phase');

      phase = 'Reject a number owned by another account without merging';
      final conflict = await adapter().request(number(0), ownerUid: uid);
      await reject(
        () async => conflict.confirm!(await codeFor(number(0))),
        conflicts,
      );
      check(
        auth.currentUser?.uid == uid &&
            auth.currentUser?.phoneNumber == number(1),
      );
      outcomes.add('PASS: $phase');

      phase = 'Replace verified number through Firebase without changing UID';
      final change = await adapter().request(number(2), ownerUid: uid);
      await change.confirm!(await codeFor(number(2)));
      check(
        auth.currentUser?.uid == uid &&
            auth.currentUser?.phoneNumber == number(2),
      );
      check(
        auth.currentUser!.providerData.any((p) => p.providerId == 'password'),
      );
      outcomes.add('PASS: $phase');

      phase =
          'Reject stale link after sign-out and sign in to original UID by phone';
      final stale = await adapter().request(number(3), ownerUid: uid);
      final staleCode = await codeFor(number(3));
      await auth.signOut();
      await reject(() => stale.confirm!(staleCode), {'user-mismatch'});
      check(auth.currentUser == null);
      final linkedLogin = await adapter().request(number(2));
      await linkedLogin.confirm!(await codeFor(number(2)));
      check(auth.currentUser?.uid == uid && uid != phoneUid);
      outcomes.add('PASS: $phase');
    } catch (error) {
      final reason =
          error is FirebaseAuthException &&
              RegExp(r'^[a-z-]{1,70}$').hasMatch(error.code)
          ? error.code
          : 'assertion or emulator response mismatch';
      outcomes.add('FAIL: $phase ($reason)');
    } finally {
      await auth.signOut();
    }
    return outcomes;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Local phone emulator checks')),
    body: FutureBuilder<List<String>>(
      future: _result,
      builder: (context, snapshot) => snapshot.hasData
          ? ListView(
              children: [
                for (final status in snapshot.data!)
                  ListTile(title: Text(status)),
              ],
            )
          : snapshot.hasError
          ? const Center(child: Text('Emulator checks could not run'))
          : const Center(child: CircularProgressIndicator()),
    ),
  );
}
