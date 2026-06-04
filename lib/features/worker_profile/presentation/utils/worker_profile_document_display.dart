/// Helpers for worker profile document maps (`url`, `name`, `sizeBytes`, `uploadedAtMs`).
class WorkerProfileDocumentDisplay {
  WorkerProfileDocumentDisplay._();

  static Map<String, dynamic>? primaryResume(
    List<Map<String, dynamic>> documents,
  ) {
    if (documents.isEmpty) return null;
    return documents.first;
  }

  static String resumeName(Map<String, dynamic> doc) {
    final name = (doc['name'] as String?)?.trim();
    if (name != null && name.isNotEmpty) return name;
    return 'Resume';
  }

  static String? resumeUrl(Map<String, dynamic> doc) {
    final url = (doc['url'] as String?)?.trim();
    return url != null && url.isNotEmpty ? url : null;
  }

  static String uploadedLabel(Map<String, dynamic> doc) {
    final ms = doc['uploadedAtMs'];
    if (ms is int && ms > 0) {
      final date = DateTime.fromMillisecondsSinceEpoch(ms);
      final now = DateTime.now();
      final sameYear = date.year == now.year;
      final month = _monthShort(date.month);
      if (sameYear) {
        return 'Uploaded $month ${date.day}';
      }
      return 'Uploaded $month ${date.day}, ${date.year}';
    }
    return 'Saved to your profile';
  }

  static String sizeLabel(Map<String, dynamic> doc) {
    final bytes = doc['sizeBytes'];
    if (bytes is int && bytes > 0) {
      if (bytes < 1024) return '$bytes B';
      if (bytes < 1024 * 1024) {
        return '${(bytes / 1024).toStringAsFixed(bytes < 10 * 1024 ? 1 : 0)} KB';
      }
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return 'Document on file';
  }

  static String fileExtensionLabel(Map<String, dynamic> doc) {
    final name = (doc['name'] as String?) ?? '';
    final idx = name.lastIndexOf('.');
    if (idx == -1 || idx == name.length - 1) return 'FILE';
    return name.substring(idx + 1).toUpperCase();
  }

  static String _monthShort(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }
}
