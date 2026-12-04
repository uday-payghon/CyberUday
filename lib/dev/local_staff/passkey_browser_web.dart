import 'dart:js_interop';

@JS('PublicKeyCredential.isUserVerifyingPlatformAuthenticatorAvailable')
external JSPromise<JSBoolean> _available();
@JS('PublicKeyCredential.parseCreationOptionsFromJSON')
external JSObject _creation(JSObject value);
@JS('PublicKeyCredential.parseRequestOptionsFromJSON')
external JSObject _request(JSObject value);
@JS('navigator.credentials')
external _Credentials get _credentials;
extension type _Credentials(JSObject _) implements JSObject {
  external JSPromise<_Credential?> create(JSObject options);
  external JSPromise<_Credential?> get(JSObject options);
}
extension type _Credential(JSObject _) implements JSObject {
  external JSObject toJSON();
}

Future<bool> platformPasskeyAvailable() async {
  try {
    return (await _available().toDart).toDart;
  } catch (_) {
    return false;
  }
}

Future<Map<String, dynamic>> performPasskey(
  Map<String, dynamic> options, {
  required bool registration,
}) async {
  final publicKey = Map<String, dynamic>.from(options['publicKey'] as Map);
  final parsed = registration
      ? _creation(publicKey.jsify()! as JSObject)
      : _request(publicKey.jsify()! as JSObject);
  final wrapper = {'publicKey': parsed}.jsify()! as JSObject;
  final credential =
      await (registration
              ? _credentials.create(wrapper)
              : _credentials.get(wrapper))
          .toDart;
  if (credential == null) throw StateError('Passkey cancelled.');
  return Map<String, dynamic>.from(credential.toJSON().dartify()! as Map);
}
