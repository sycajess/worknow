import 'dart:async' show unawaited;
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

const int _kMaxCoverImageBytes = 12 * 1024 * 1024;

/// Full-bleed cover image for cards (HTTP/S or Firebase Storage `gs://`).
class NetworkCoverImage extends StatelessWidget {
  const NetworkCoverImage({
    required this.url,
    required this.errorPlaceholder,
    this.alignment = Alignment.center,
    super.key,
  });

  final String url;
  final Widget errorPlaceholder;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return errorPlaceholder;
    }

    if (trimmed.startsWith('gs://')) {
      final ref = FirebaseStorage.instance.refFromURL(trimmed);
      if (kIsWeb) {
        return _StorageBytesImage(
          storagePath: ref.fullPath,
          alignment: alignment,
          errorPlaceholder: errorPlaceholder,
        );
      }
      return FutureBuilder<String>(
        future: ref.getDownloadURL(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return _loadingBox();
          }
          final downloadUrl = snapshot.data;
          if (downloadUrl == null || downloadUrl.isEmpty) {
            return errorPlaceholder;
          }
          return _NetworkImageBody(
            url: downloadUrl,
            errorPlaceholder: errorPlaceholder,
            alignment: alignment,
          );
        },
      );
    }

    return _NetworkImageBody(
      url: trimmed,
      errorPlaceholder: errorPlaceholder,
      alignment: alignment,
    );
  }

  static Widget _loadingBox() {
    return Container(
      color: const Color(0xFF0F172A),
      alignment: Alignment.center,
      child: const SizedBox(
        width: 32,
        height: 32,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: Color(0xFFF5C542),
        ),
      ),
    );
  }
}

class _NetworkImageBody extends StatefulWidget {
  const _NetworkImageBody({
    required this.url,
    required this.errorPlaceholder,
    required this.alignment,
  });

  final String url;
  final Widget errorPlaceholder;
  final Alignment alignment;

  @override
  State<_NetworkImageBody> createState() => _NetworkImageBodyState();
}

class _NetworkImageBodyState extends State<_NetworkImageBody> {
  late String _resolvedUrl;
  int _reloadGeneration = 0;
  bool _showPlaceholder = false;

  @override
  void initState() {
    super.initState();
    _resolvedUrl = widget.url;
  }

  @override
  void didUpdateWidget(covariant _NetworkImageBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _resolvedUrl = widget.url;
      _reloadGeneration = 0;
      _showPlaceholder = false;
    }
  }

  Future<void> _retryStorageLoad() async {
    final storagePath = _firebaseStorageObjectPath(_resolvedUrl);
    if (storagePath == null) {
      if (mounted) setState(() => _showPlaceholder = true);
      return;
    }
    if (!mounted) return;
    setState(() {
      _reloadGeneration++;
      _showPlaceholder = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showPlaceholder) {
      return widget.errorPlaceholder;
    }

    if (kIsWeb) {
      final storagePath = _firebaseStorageObjectPath(_resolvedUrl);
      if (storagePath != null) {
        return _StorageBytesImage(
          key: ValueKey<String>('storage_bytes_$_reloadGeneration|$storagePath'),
          storagePath: storagePath,
          alignment: widget.alignment,
          errorPlaceholder: widget.errorPlaceholder,
          onHardFailure: () {
            if (_reloadGeneration == 0) {
              _reloadGeneration = 1;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) unawaited(_retryStorageLoad());
              });
              return;
            }
            if (mounted) setState(() => _showPlaceholder = true);
          },
        );
      }
    }

    return Image.network(
      _resolvedUrl,
      key: ValueKey<String>('cover_$_reloadGeneration|$_resolvedUrl'),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      alignment: widget.alignment,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      webHtmlElementStrategy: WebHtmlElementStrategy.never,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return NetworkCoverImage._loadingBox();
      },
      errorBuilder: (_, _, _) {
        if (_reloadGeneration == 0) {
          _reloadGeneration = 1;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) unawaited(_retryStorageLoad());
          });
          return NetworkCoverImage._loadingBox();
        }
        return widget.errorPlaceholder;
      },
    );
  }
}

/// Loads via Storage [Reference.getData] (required on web — needs bucket CORS).
class _StorageBytesImage extends StatefulWidget {
  const _StorageBytesImage({
    required this.storagePath,
    required this.alignment,
    required this.errorPlaceholder,
    this.onHardFailure,
    super.key,
  });

  final String storagePath;
  final Alignment alignment;
  final Widget errorPlaceholder;
  final VoidCallback? onHardFailure;

  @override
  State<_StorageBytesImage> createState() => _StorageBytesImageState();
}

class _StorageBytesImageState extends State<_StorageBytesImage> {
  late Future<Uint8List?> _bytesFuture;

  @override
  void initState() {
    super.initState();
    _bytesFuture = _load();
  }

  @override
  void didUpdateWidget(covariant _StorageBytesImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storagePath != widget.storagePath) {
      _bytesFuture = _load();
    }
  }

  Future<Uint8List?> _load() {
    return FirebaseStorage.instance
        .ref(widget.storagePath)
        .getData(_kMaxCoverImageBytes);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _bytesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return NetworkCoverImage._loadingBox();
        }
        if (snapshot.hasError) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => widget.onHardFailure?.call(),
          );
          return NetworkCoverImage._loadingBox();
        }
        final bytes = snapshot.data;
        if (bytes == null || bytes.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => widget.onHardFailure?.call(),
          );
          return NetworkCoverImage._loadingBox();
        }
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          alignment: widget.alignment,
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => widget.onHardFailure?.call(),
            );
            return widget.errorPlaceholder;
          },
        );
      },
    );
  }
}

/// Parses `.../o/worker_profiles%2F...?alt=media` into `worker_profiles/...`.
String? _firebaseStorageObjectPath(String url) {
  final match = RegExp(r'/o/([^?]+)').firstMatch(url);
  if (match == null) return null;
  return Uri.decodeComponent(match.group(1)!);
}

/// Benign failures when Storage returns HTML (403/CORS) or the file is missing.
bool isBenignNetworkImageFailure(Object? error) {
  if (error == null) return false;
  final message = error.toString();
  if (message.contains('ImageCodecException')) return true;
  if (message.contains('HTTP request failed')) return true;
  if (message.contains('statusCode: 0')) return true;
  if (message.contains('<!DOCTYPE')) return true;
  if (message.contains('CORS')) return true;
  return false;
}
