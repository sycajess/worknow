import 'package:flutter/widgets.dart';

/// Non-web platforms do not use the GIS render button.
Widget buildGoogleSignInRenderButton({double? minimumWidth}) =>
    const SizedBox.shrink();
