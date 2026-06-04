import 'package:flutter/material.dart';

import '../theme/worknow_banani_palette.dart';

/// Reusable section that lists profile documents and provides upload / remove
/// affordances. Backed by a list of plain maps so it can be embedded in both
/// worker and employer profile forms without coupling them to a domain class.
class ProfileDocumentsSection extends StatelessWidget {
  const ProfileDocumentsSection({
    required this.title,
    required this.documents,
    required this.onPickDocument,
    required this.onRemoveDocument,
    required this.isUploading,
    required this.uploadProgress,
    this.errorMessage,
    this.emptyHint = 'No documents uploaded yet.',
    this.darkMode = false,
    super.key,
  });

  final String title;

  /// Each document is a `{url, name, sizeBytes, uploadedAtMs}` map.
  final List<Map<String, dynamic>> documents;

  final VoidCallback onPickDocument;
  final ValueChanged<int> onRemoveDocument;
  final bool isUploading;
  final double uploadProgress;
  final String? errorMessage;
  final String emptyHint;
  final bool darkMode;

  @override
  Widget build(BuildContext context) {
    if (darkMode) {
      return _ProfileDocumentsSectionDark(
        title: title,
        documents: documents,
        onPickDocument: onPickDocument,
        onRemoveDocument: onRemoveDocument,
        isUploading: isUploading,
        uploadProgress: uploadProgress,
        errorMessage: errorMessage,
        emptyHint: emptyHint,
      );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.folder_rounded,
                size: 20,
                color: WorkNowBananiPalette.success,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (documents.isEmpty && !isUploading) ...[
            Text(
              emptyHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
          ] else ...[
            for (var i = 0; i < documents.length; i++) ...[
              _DocumentTile(
                document: documents[i],
                onRemove: () => onRemoveDocument(i),
                disabled: isUploading,
              ),
              const SizedBox(height: 6),
            ],
          ],
          if (isUploading) ...[
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: uploadProgress == 0 ? null : uploadProgress,
            ),
            const SizedBox(height: 4),
            Text(
              'Uploading… ${(uploadProgress * 100).toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton.icon(
            onPressed: isUploading ? null : onPickDocument,
            icon: const Icon(Icons.upload_file_rounded),
            label: const Text('Upload document'),
          ),
          if (errorMessage != null && errorMessage!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              errorMessage!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileDocumentsSectionDark extends StatelessWidget {
  const _ProfileDocumentsSectionDark({
    required this.title,
    required this.documents,
    required this.onPickDocument,
    required this.onRemoveDocument,
    required this.isUploading,
    required this.uploadProgress,
    this.errorMessage,
    required this.emptyHint,
  });

  final String title;
  final List<Map<String, dynamic>> documents;
  final VoidCallback onPickDocument;
  final ValueChanged<int> onRemoveDocument;
  final bool isUploading;
  final double uploadProgress;
  final String? errorMessage;
  final String emptyHint;

  static const Color _surface = Color(0xFF1C2333);
  static const Color _border = Color(0xFF3D4F6F);
  static const Color _muted = Color(0xFF94A3B8);
  static const Color _title = Color(0xFFF1F5F9);
  static const Color _accent = Color(0xFF34D399);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.folder_rounded, size: 20, color: _accent.withValues(alpha: 0.95)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: _title,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (documents.isEmpty && !isUploading) ...[
            Text(
              emptyHint,
              style: const TextStyle(fontSize: 12, color: _muted, height: 1.35),
            ),
            const SizedBox(height: 8),
          ] else ...[
            for (var i = 0; i < documents.length; i++) ...[
              _DocumentTile(
                document: documents[i],
                onRemove: () => onRemoveDocument(i),
                disabled: isUploading,
                dark: true,
              ),
              const SizedBox(height: 6),
            ],
          ],
          if (isUploading) ...[
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: uploadProgress == 0 ? null : uploadProgress,
                backgroundColor: _border.withValues(alpha: 0.5),
                color: _accent,
                minHeight: 4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Uploading… ${(uploadProgress * 100).toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 12, color: _muted),
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton.icon(
            onPressed: isUploading ? null : onPickDocument,
            style: OutlinedButton.styleFrom(
              foregroundColor: _accent,
              side: BorderSide(color: _accent.withValues(alpha: 0.55)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            icon: const Icon(Icons.upload_file_rounded, size: 18),
            label: const Text('Upload document'),
          ),
          if (errorMessage != null && errorMessage!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              errorMessage!,
              style: const TextStyle(
                color: Color(0xFFF87171),
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({
    required this.document,
    required this.onRemove,
    required this.disabled,
    this.dark = false,
  });

  final Map<String, dynamic> document;
  final VoidCallback onRemove;
  final bool disabled;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final name = (document['name'] as String?)?.trim().isNotEmpty == true
        ? document['name'] as String
        : 'document';
    final size = (document['sizeBytes'] as num?)?.toInt() ?? 0;
    final bg = dark ? const Color(0xFF232A3D) : const Color(0xFFF8FAFC);
    final border = dark ? const Color(0xFF3D4A5F) : const Color(0xFFE2E8F0);
    final titleColor = dark ? const Color(0xFFE2E8F0) : const Color(0xFF0F172A);
    final metaColor = dark ? const Color(0xFF94A3B8) : null;
    final iconColor = dark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.description_rounded,
            size: 22,
            color: iconColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                if (size > 0)
                  Text(
                    _formatBytes(size),
                    style: metaColor != null
                        ? TextStyle(fontSize: 12, color: metaColor)
                        : Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove',
            onPressed: disabled ? null : onRemove,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: dark ? const Color(0xFF94A3B8) : null,
            ),
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(1)} MB';
  }
}
