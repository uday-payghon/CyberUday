import 'dart:io';

import 'package:crypto/crypto.dart';

Future<String?> sha256ForReference(
  String reference, {
  required int maxBytes,
}) async {
  if (reference.startsWith('content://') || reference.startsWith('picker://')) {
    return null;
  }
  final File file = reference.startsWith('file://')
      ? File.fromUri(Uri.parse(reference))
      : File(reference);
  if (!await file.exists()) return null;
  final int size = await file.length();
  if (size < 0 || size > maxBytes) return null;
  String? digest;
  try {
    digest = (await sha256.bind(_bounded(file, maxBytes)).single).toString();
  } on FileSystemException {
    return null;
  } on FormatException {
    return null;
  }
  return digest;
}

Stream<List<int>> _bounded(File file, int maxBytes) async* {
  var total = 0;
  await for (final chunk in file.openRead()) {
    total += chunk.length;
    if (total > maxBytes) throw const FormatException('File limit exceeded');
    yield chunk;
  }
}
