import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/worknow_banani_palette.dart';
import 'sign_in_page.dart';
import 'terms_and_conditions_page.dart';

/// Legacy `/web-auth` route — redirects to Banani mobile auth screens.
class WebAuthPage extends ConsumerStatefulWidget {
  const WebAuthPage({super.key, this.initialTab = 0});

  /// 0 = login, 1 = sign up (from marketing landing deep links).
  final int initialTab;

  static const String routeName = 'web-auth';
  static const String routePath = '/web-auth';

  @override
  ConsumerState<WebAuthPage> createState() => _WebAuthPageState();
}

class _WebAuthPageState extends ConsumerState<WebAuthPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirect());
  }

  void _redirect() {
    if (!mounted) return;
    final path = widget.initialTab == 1
        ? TermsAndConditionsPage.routePath
        : SignInPage.routePath;
    if (GoRouterState.of(context).uri.path != path) {
      context.go(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: WorkNowBananiPalette.background,
      body: Center(
        child: CircularProgressIndicator(color: WorkNowBananiPalette.primary),
      ),
    );
  }
}
