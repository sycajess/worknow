import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../providers/auth_providers.dart';
import 'banani_google_sign_in_chrome.dart';
import 'google_sign_in_render_button.dart';

class GoogleSignInButton extends ConsumerStatefulWidget {
  const GoogleSignInButton({
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final Future<void> Function()? onPressed;
  final bool isLoading;

  @override
  ConsumerState<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends ConsumerState<GoogleSignInButton> {
  StreamSubscription<GoogleSignInAccount?>? _webUserSubscription;
  bool _linkingToFirebase = false;
  static bool _webRenderButtonActive = false;
  bool _ownsWebRenderButton = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      return;
    }
    if (!_webRenderButtonActive) {
      _webRenderButtonActive = true;
      _ownsWebRenderButton = true;
      final googleSignIn = ref.read(googleSignInProvider);
      _webUserSubscription =
          googleSignIn.onCurrentUserChanged.listen(_onWebGoogleUserChanged);
    }
  }

  @override
  void dispose() {
    _webUserSubscription?.cancel();
    if (_ownsWebRenderButton) {
      _webRenderButtonActive = false;
    }
    super.dispose();
  }

  Future<void> _onWebGoogleUserChanged(GoogleSignInAccount? account) async {
    if (!mounted) {
      return;
    }
    if (account == null) {
      _linkingToFirebase = false;
      return;
    }
    if (widget.isLoading || _linkingToFirebase || widget.onPressed == null) {
      return;
    }
    _linkingToFirebase = true;
    try {
      await widget.onPressed!();
    } finally {
      if (mounted) {
        _linkingToFirebase = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const BananiGoogleSignInChrome(loading: true);
    }

    if (kIsWeb && _ownsWebRenderButton) {
      final width = MediaQuery.sizeOf(context).width.clamp(240.0, 400.0);
      return buildGoogleSignInRenderButton(minimumWidth: width);
    }

    return BananiGoogleSignInChrome(
      onPressed: widget.onPressed == null
          ? null
          : () => unawaited(widget.onPressed!()),
    );
  }
}
