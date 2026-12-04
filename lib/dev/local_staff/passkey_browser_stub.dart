Future<bool> platformPasskeyAvailable() async => false;
Future<Map<String, dynamic>> performPasskey(
  Map<String, dynamic> options, {
  required bool registration,
}) => throw UnsupportedError('Local browser passkeys unavailable.');
