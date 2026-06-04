import 'package:flutter/material.dart';



import '../../../../core/theme/employer_ui_theme.dart';

import '../../../../core/theme/worknow_banani_palette.dart';



/// Employer company profile edit — dark surfaces, pink accent.

abstract final class EmployerProfileFormTheme {

  static const Color pageTop = WorkNowBananiPalette.background;

  static const Color pageMid = WorkNowBananiPalette.carbonCard;

  static const Color pageBottom = WorkNowBananiPalette.background;



  static const Color appBarFill = WorkNowBananiPalette.carbonCard;



  static const Color cardInner = WorkNowBananiPalette.carbonCard;

  static const Color cardBorder = WorkNowBananiPalette.carbonBorder;



  static const Color inputFill = WorkNowBananiPalette.input;

  static const Color inputBorder = WorkNowBananiPalette.border;

  static const Color inputBorderFocused = EmployerUiTheme.accent;



  static const Color title = WorkNowBananiPalette.foreground;

  static const Color subtitle = WorkNowBananiPalette.mutedForeground;

  static const Color hint = WorkNowBananiPalette.mutedForeground;



  static const Color accent = EmployerUiTheme.accent;

  static const Color accentEmerald = EmployerUiTheme.accent;

  static const Color accentViolet = EmployerUiTheme.accentMuted;



  static const LinearGradient pageBackground = LinearGradient(

    begin: Alignment.topCenter,

    end: Alignment.bottomCenter,

    colors: [pageTop, pageMid, pageBottom],

    stops: [0.0, 0.45, 1.0],

  );



  static const LinearGradient cardRingGradient = EmployerUiTheme.cardRing;



  static List<BoxShadow> cardShadow = const [

    BoxShadow(

      color: Color(0x35000000),

      blurRadius: 12,

      offset: Offset(0, 4),

    ),

  ];

}


