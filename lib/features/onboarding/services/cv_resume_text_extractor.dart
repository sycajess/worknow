import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:xml/xml.dart';

/// Maximum file size for client-side CV text extraction (bytes).
const int kCvResumeMaxExtractBytes = 8 * 1024 * 1024;

/// Plain-text extraction from common CV formats (PDF, DOCX, TXT).
/// Legacy `.doc` is not supported here.
class CvResumeTextExtractor {
  CvResumeTextExtractor._();

  static Future<String?> extractPlainText({
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (bytes.isEmpty) return null;
    final ext = _extension(fileName);
    switch (ext) {
      case 'txt':
        return _decodeUtf8Lenient(bytes);
      case 'docx':
        return _extractDocxPlainText(bytes);
      case 'pdf':
        return _extractPdfPlainText(bytes, fileName);
      case 'doc':
        return null;
      default:
        return null;
    }
  }

  static String _extension(String fileName) {
    final i = fileName.lastIndexOf('.');
    if (i < 0 || i >= fileName.length - 1) return '';
    return fileName.substring(i + 1).toLowerCase().trim();
  }

  static String? _decodeUtf8Lenient(Uint8List bytes) {
    try {
      return utf8.decode(bytes, allowMalformed: true);
    } catch (_) {
      return null;
    }
  }

  static String? _extractDocxPlainText(Uint8List bytes) {
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      ArchiveFile? doc;
      for (final f in archive.files) {
        if (f.isFile && f.name.endsWith('word/document.xml')) {
          doc = f;
          break;
        }
      }
      if (doc == null) return null;
      final xmlBytes = doc.readBytes();
      if (xmlBytes == null || xmlBytes.isEmpty) return null;
      final xmlStr = String.fromCharCodes(xmlBytes);
      final root = XmlDocument.parse(xmlStr);
      final buffer = StringBuffer();
      for (final node in root.descendants) {
        if (node is XmlElement && node.name.local == 't') {
          buffer.write(node.innerText);
          buffer.write(' ');
        }
      }
      final s = buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
      return s.isEmpty ? null : s;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _extractPdfPlainText(Uint8List bytes, String fileName) async {
    await pdfrxFlutterInitialize(dismissPdfiumWasmWarnings: true);
    PdfDocument? doc;
    try {
      doc = await PdfDocument.openData(
        bytes,
        sourceName: fileName,
        allowDataOwnershipTransfer: true,
      );
      final out = StringBuffer();
      for (final page in doc.pages) {
        final loaded = await page.waitForLoaded(timeout: const Duration(seconds: 20));
        final p = loaded ?? page;
        final raw = await p.loadText();
        if (raw != null && raw.fullText.trim().isNotEmpty) {
          if (out.isNotEmpty) out.writeln();
          out.write(raw.fullText);
        }
      }
      final s = out.toString().trim();
      return s.isEmpty ? null : s;
    } catch (_) {
      return null;
    } finally {
      await doc?.dispose();
    }
  }
}
