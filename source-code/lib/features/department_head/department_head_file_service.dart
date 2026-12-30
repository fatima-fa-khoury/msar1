import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/models/department_head/attachment_file_model.dart';

class DepartmentHeadFileException implements Exception {
  const DepartmentHeadFileException(this.message);
  final String message;
  @override
  String toString() => message;
}

class DepartmentHeadFileService {
  DepartmentHeadFileService({
    FilePickerPlatform? picker,
    this._browserDownloads = kIsWeb,
  }) : _picker = picker ?? FilePickerPlatform.instance;

  final FilePickerPlatform _picker;
  final bool _browserDownloads;
  static const maxBytes = 10 * 1024 * 1024;
  static const extensions = ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'docx'];

  Future<DepartmentHeadAttachmentFile?> pick() async {
    final file = await _picker.pickFile(
      dialogTitle: 'اختيار مرفق للمعاملة',
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    if (file == null) return null;
    final name = safeName(file.name);
    if (name.lastIndexOf('.') <= 0 ||
        !extensions.contains(name.split('.').last.toLowerCase())) {
      throw const DepartmentHeadFileException(
        'نوع الملف غير مسموح. اختر PDF أو صورة JPG/PNG/WebP أو ملف DOCX.',
      );
    }
    final size = file.lengthSync() ?? await file.length();
    if (size != null && size > maxBytes) {
      throw const DepartmentHeadFileException(
        'حجم المرفق يجب ألّا يتجاوز 10 ميغابايت.',
      );
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in file.readAsByteStream()) {
      if (bytes.length + chunk.length > maxBytes) {
        throw const DepartmentHeadFileException(
          'حجم المرفق يجب ألّا يتجاوز 10 ميغابايت.',
        );
      }
      bytes.add(chunk);
    }
    if (bytes.isEmpty) {
      throw const DepartmentHeadFileException(
        'الملف فارغ. اختر ملفاً يحتوي على بيانات.',
      );
    }
    return DepartmentHeadAttachmentFile(name: name, bytes: bytes.takeBytes());
  }

  Future<bool> save(List<int> bytes, String name, {String? mimeType}) async {
    final safe = safeName(name);
    final uri = await _picker.saveFile(
      dialogTitle: 'حفظ مرفق المعاملة',
      fileName: safe,
      bytes: Uint8List.fromList(bytes),
      mimeType: mimeType ?? mimeFor(safe),
    );
    // The web plugin's default mode starts a download and returns null.
    // Native save dialogs return null when the user cancels.
    return _browserDownloads || uri != null;
  }

  static String safeName(String name) {
    var result = name
        .split(RegExp(r'[/\\]'))
        .last
        .replaceAll(RegExp(r'[<>:"|?*\x00-\x1F]'), '_')
        .replaceAll(RegExp(r'[. ]+$'), '')
        .trim();
    if (result.isEmpty || result == '.' || result == '..') return 'attachment';
    if (RegExp(
      r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)',
      caseSensitive: false,
    ).hasMatch(result)) {
      result = '_$result';
    }
    if (result.length > 240) {
      final ext = result.split('.').last;
      result = ext.length < 12
          ? '${result.substring(0, 239 - ext.length)}.$ext'
          : result.substring(0, 240);
    }
    return result;
  }

  static String mimeFor(String name) =>
      const {
        'xlsx':
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'pdf': 'application/pdf',
        'jpg': 'image/jpeg',
        'jpeg': 'image/jpeg',
        'png': 'image/png',
        'webp': 'image/webp',
        'docx':
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      }[name.split('.').last.toLowerCase()] ??
      'application/octet-stream';

  static bool isImage(String name, String? mime) =>
      ['image/jpeg', 'image/png', 'image/webp'].contains(mime) ||
      [
        'jpg',
        'jpeg',
        'png',
        'webp',
      ].contains(name.split('.').last.toLowerCase());
}
