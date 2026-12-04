import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as image;
import 'package:shared_preferences/shared_preferences.dart';

class LocalProfileAvatar {
  static const maxInputBytes = 2 * 1024 * 1024;
  static const maxSourceEdge = 2048;
  static const edge = 128;
  static const maxOutputBytes = 96 * 1024;

  static Future<Uint8List?> pick() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
      withData: false,
      withReadStream: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    final stream = file.readStream;
    if (file.size < 1 || file.size > maxInputBytes || stream == null) {
      throw const FormatException('avatar-size');
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in stream) {
      if (bytes.length + chunk.length > maxInputBytes) {
        throw const FormatException('avatar-size');
      }
      bytes.add(chunk);
    }
    return normalize(bytes.takeBytes());
  }

  /// Checks the real format and dimensions before decoding a single frame.
  /// Copies pixels into a fresh image so no source metadata is serialized.
  static Uint8List normalize(Uint8List bytes) {
    if (bytes.isEmpty || bytes.length > maxInputBytes) {
      throw const FormatException('avatar-size');
    }
    try {
      if (bytes.length < 12) throw const FormatException('avatar-format');
      final header = ByteData.sublistView(bytes);
      final image.Decoder decoder;
      if (header.getUint32(0) == 0x89504e47 &&
          header.getUint32(4) == 0x0d0a1a0a) {
        decoder = image.PngDecoder();
      } else if (header.getUint16(0) == 0xffd8 && bytes[2] == 0xff) {
        decoder = image.JpegDecoder();
      } else if (header.getUint32(0) == 0x52494646 &&
          header.getUint32(8) == 0x57454250) {
        decoder = image.WebPDecoder();
      } else {
        throw const FormatException('avatar-format');
      }
      final info = decoder.startDecode(bytes);
      final unsupportedFrames = info is image.WebPInfo
          ? info.hasAnimation
          : info?.numFrames != 1;
      if (info == null ||
          unsupportedFrames ||
          info.width < 1 ||
          info.height < 1 ||
          info.width > maxSourceEdge ||
          info.height > maxSourceEdge) {
        throw const FormatException('avatar-dimensions');
      }
      final source = decoder.decodeFrame(0);
      if (source == null ||
          source.width > maxSourceEdge ||
          source.height > maxSourceEdge) {
        throw const FormatException('avatar-decode');
      }
      final resized = image.copyResizeCropSquare(
        source,
        size: edge,
        interpolation: image.Interpolation.average,
      );
      final pixels = image.Image(width: edge, height: edge, numChannels: 4);
      image.compositeImage(pixels, resized, blend: image.BlendMode.direct);
      final avatar = image.encodePng(pixels);
      if (!_validStoredAvatar(avatar)) {
        throw const FormatException('avatar-output');
      }
      return avatar;
    } catch (_) {
      throw const FormatException('invalid-avatar');
    }
  }

  static String _key(String uid) {
    if (uid.isEmpty) throw ArgumentError('A signed-in owner is required');
    return 'cyber_uday.avatar.v1.${sha256.convert(utf8.encode(uid))}';
  }

  static bool _validStoredAvatar(Uint8List bytes) {
    if (bytes.length < 29 || bytes.length > maxOutputBytes) return false;
    final header = ByteData.sublistView(bytes);
    return header.getUint32(0) == 0x89504e47 &&
        header.getUint32(4) == 0x0d0a1a0a &&
        header.getUint32(8) == 13 &&
        header.getUint32(12) == 0x49484452 &&
        header.getUint32(16) == edge &&
        header.getUint32(20) == edge;
  }

  Future<Uint8List?> read(String uid) async {
    final raw = (await SharedPreferences.getInstance()).getString(_key(uid));
    if (raw == null || raw.length > ((maxOutputBytes + 2) ~/ 3) * 4) {
      return null;
    }
    try {
      final bytes = base64Decode(raw);
      return _validStoredAvatar(bytes) ? bytes : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> save(String uid, Uint8List? bytes) async {
    final key = _key(uid);
    final storage = await SharedPreferences.getInstance();
    if (bytes != null && !_validStoredAvatar(bytes)) {
      throw const FormatException('invalid-avatar');
    }
    final saved = bytes == null
        ? await storage.remove(key)
        : await storage.setString(key, base64Encode(bytes));
    if (!saved) throw StateError('Device-local avatar storage unavailable');
  }
}
