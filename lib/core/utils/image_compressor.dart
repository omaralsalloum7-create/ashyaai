import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

class ImageCompressor {
  ImageCompressor._();

  /// ضغط صورة من ملف
  static Future<Uint8List?> compressImage(File file) async {
    try {
      final result = await FlutterImageCompress.compressWithFile(
        file.absolute.path,
        quality: 85,
        minWidth: 800,
        minHeight: 600,
        keepExif: false,
      );
      return result;
    } catch (e) {
      return null;
    }
  }

  /// ضغط صورة من XFile (image_picker)
  static Future<Uint8List?> compressXFile(XFile file) async {
    try {
      final result = await FlutterImageCompress.compressWithFile(
        file.path,
        quality: 85,
        minWidth: 800,
        minHeight: 600,
        keepExif: false,
      );
      return result;
    } catch (e) {
      return null;
    }
  }

  /// ضغط صورة من Uint8List
  static Future<Uint8List?> compressBytes(Uint8List bytes) async {
    try {
      final result = await FlutterImageCompress.compressWithList(
        bytes,
        quality: 85,
        minWidth: 800,
        minHeight: 600,
      );
      return result;
    } catch (e) {
      return null;
    }
  }
}
