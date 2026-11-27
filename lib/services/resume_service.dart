import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

/// An error with a message that is safe to show directly to the user.
class ResumeException implements Exception {
  ResumeException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A resume the user has picked. Only the bytes are held (in memory).
class ResumeFile {
  const ResumeFile({required this.fileName, required this.bytes});

  final String fileName;
  final Uint8List bytes;

  int get sizeBytes => bytes.length;

  String get extension {
    final dot = fileName.lastIndexOf('.');
    return dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  }

  bool get isPdf => extension == 'pdf';
}

/// Picks and validates the resume, and keeps the current selection so every
/// screen can use it. In Phase 4 this class also uploads it to the backend.
class ResumeService extends ChangeNotifier {
  ResumeService._();
  static final ResumeService instance = ResumeService._();

  static const int maxBytes = 5 * 1024 * 1024; // 5 MB
  static const List<String> allowedExtensions = ['pdf', 'docx'];

  ResumeFile? _selected;

  /// The resume currently chosen by the user (null if none).
  ResumeFile? get selected => _selected;

  /// Opens the system file picker. Returns null if the user cancels.
  /// Throws [ResumeException] with a user-friendly message on any problem.
  Future<ResumeFile?> pickResume() async {
    final files = await _openPicker();
    if (files.isEmpty) return null; // user cancelled

    final picked = files.first;
    final bytes = await _readBytes(picked);

    final error = validate(fileName: picked.name, bytes: bytes);
    if (error != null) throw ResumeException(error);

    final resume = ResumeFile(fileName: picked.name, bytes: bytes);
    _selected = resume;
    notifyListeners();
    return resume;
  }

  void clear() {
    _selected = null;
    notifyListeners();
  }

  /// Returns an error message, or null if the file is acceptable.
  /// Checks extension, size, emptiness and the file's magic bytes.
  /// (Deep corruption checks happen in the backend parser in Phase 4.)
  static String? validate({
    required String fileName,
    required Uint8List bytes,
  }) {
    final dot = fileName.lastIndexOf('.');
    final ext = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();

    if (!allowedExtensions.contains(ext)) {
      return 'Only PDF and DOCX files are supported.';
    }
    if (bytes.isEmpty) return 'This file is empty.';
    if (bytes.length > maxBytes) {
      return 'This file is too large. The maximum size is 5 MB.';
    }
    if (ext == 'pdf' && !_looksLikePdf(bytes)) {
      return 'This file does not look like a valid PDF.';
    }
    // DOCX files are ZIP archives, which start with "PK".
    if (ext == 'docx' && !(bytes[0] == 0x50 && bytes.length > 1 && bytes[1] == 0x4B)) {
      return 'This file does not look like a valid DOCX document.';
    }
    return null;
  }

  static bool _looksLikePdf(Uint8List bytes) {
    // "%PDF" normally sits at byte 0; some tools add a little data before it.
    final limit = bytes.length < 1024 ? bytes.length : 1024;
    for (var i = 0; i + 3 < limit; i++) {
      if (bytes[i] == 0x25 &&
          bytes[i + 1] == 0x50 &&
          bytes[i + 2] == 0x44 &&
          bytes[i + 3] == 0x46) {
        return true;
      }
    }
    return false;
  }

  Future<List<PlatformFile>> _openPicker() async {
    try {
      return await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
      );
    } catch (_) {
      throw ResumeException(
        'Could not open the file picker. Please try again.',
      );
    }
  }

  Future<Uint8List> _readBytes(PlatformFile file) async {
    try {
      final declared = file.lengthSync() ?? await file.length();
      if (declared != null && declared > maxBytes) {
        throw ResumeException(
          'This file is too large. The maximum size is 5 MB.',
        );
      }
      return await file.readAsBytes();
    } on ResumeException {
      rethrow;
    } catch (_) {
      throw ResumeException('Could not read that file. Please try another.');
    }
  }
}
