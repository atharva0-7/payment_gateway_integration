import 'package:flutter/material.dart';

class OmnenestColorTheme extends ThemeExtension<OmnenestColorTheme> {
  OmnenestColorTheme({
    required this.accentDefault,
    required this.activeAccent,
    required this.accentPressed,
    required this.accentActiveBackground,
    required this.accentDefaultBackground,
    required this.accentHover,
    required this.semanticsTextError,
    required this.semanticsTextWarning,
    required this.semanticsTextInfo,
    required this.semanticsTextSuccess,
    required this.semanticsBackgroundError,
    required this.semanticsBackgroundWarning,
    required this.semanticsBackgroundInfo,
    required this.semanticsBackgroundSuccess,
    required this.semanticsIconError,
    required this.semanticsIconWarning,
    required this.semanticsIconInfo,
    required this.semanticsIconSuccess,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.buttonSellDefaultBackground,
    required this.buttonSellPressedBackground,
    required this.buttonSellDisabledBackground,
    required this.buttonSellLoadingBackground,
    required this.buttonBuyDefaultBackground,
    required this.buttonBuyPressedBackground,
    required this.buttonBuyDisabledBackground,
    required this.buttonBuyLoadingBackground,
    required this.primaryDefaultBackground,
    required this.primaryPressedBackground,
    required this.primaryDisabledBackground,
    required this.primaryLoadingBackground,
    required this.primaryDefaultText,
    required this.primaryDisabledText,
    required this.separator,
    required this.borderInputDefault,
    required this.borderInputDisabled,
    required this.iconTertiary,
    required this.accentDisabled,
    required this.iconPrimary,
    required this.textInversePrimary,
    required this.textInverseSecondary,
    required this.textInverseTertiary,
    required this.surfaceL1,
    required this.surfaceL2,
    required this.surfaceL3,
    required this.iconSecondary,
    required this.dataVisualization1,
    required this.dataVisualization2,
    required this.dataVisualization3,
    required this.dataVisualization4,
    required this.dataVisualization5,
    required this.secondaryDefaultTextBorder,
    required this.secondaryPressedTextBorder,
    required this.secondaryPressedBackground,
    required this.secondaryDisabledTextBorder,
    required this.secondaryDefaultText,
    required this.secondaryDisabledText,
    required this.secondaryLoadingCircleBorder,
    required this.tertiaryPressedTextIcon,
    required this.tertiaryDefaultTextIcon,
    required this.tertiaryDisabledTextBorder,
    required this.tooltipBackground,
    required this.tooltipIconText,
    required this.primaryTextDefault,
    required this.shadow,
    required this.green30,
    required this.blue20,
    required this.blue40,
    required this.blue50,
    required this.blue60,
    required this.coolGrey10,
  });

  /// PRIMARY

  final Color primaryTextDefault;
  final Color primaryDefaultBackground;
  final Color primaryPressedBackground;
  final Color primaryDisabledBackground;
  final Color primaryLoadingBackground;
  final Color primaryDefaultText;
  final Color primaryDisabledText;

  /// SECONDARY BUTTON

  final Color secondaryDefaultTextBorder;
  final Color secondaryPressedTextBorder;
  final Color secondaryPressedBackground;
  final Color secondaryDisabledTextBorder;
  final Color secondaryLoadingCircleBorder;
  final Color secondaryDefaultText;
  final Color secondaryDisabledText;

  /// TERTIARY BUTTON

  final Color tertiaryDefaultTextIcon;
  final Color tertiaryPressedTextIcon;
  final Color tertiaryDisabledTextBorder;

  /// ACCENT (SECONDARY)

  final Color accentDefault;
  final Color accentDefaultBackground;
  final Color activeAccent;
  final Color accentActiveBackground;
  final Color accentPressed;
  final Color accentDisabled;
  final Color accentHover;
  final Color buttonBuyDefaultBackground;
  final Color buttonBuyPressedBackground;
  final Color? buttonBuyLoadingBackground;
  final Color borderInputDisabled;
  final Color buttonBuyDisabledBackground;
  final Color buttonSellDisabledBackground;
  final Color buttonSellDefaultBackground;
  final Color buttonSellPressedBackground;
  final Color buttonSellLoadingBackground;

  /// SEMANTIC

  final Color semanticsTextError;
  final Color semanticsIconError;
  final Color semanticsTextWarning;
  final Color semanticsIconWarning;
  final Color semanticsTextInfo;
  final Color semanticsIconInfo;
  final Color semanticsTextSuccess;
  final Color semanticsIconSuccess;
  final Color semanticsBackgroundSuccess;
  final Color semanticsBackgroundWarning;
  final Color semanticsBackgroundError;
  final Color semanticsBackgroundInfo;

  /// NEUTRAL

  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisabled;
  final Color textInversePrimary;
  final Color textInverseSecondary;
  final Color textInverseTertiary;
  final Color surfaceL1;
  final Color surfaceL2;
  final Color surfaceL3;
  final Color separator;
  final Color borderInputDefault;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color iconTertiary;
  final Color tooltipBackground;
  final Color tooltipIconText;
  final Color shadow;

  /// DATA VISUALISATION

  final Color dataVisualization1;
  final Color dataVisualization2;
  final Color dataVisualization3;
  final Color dataVisualization4;
  final Color dataVisualization5;

  /// PALETTES
  /// Green
  final Color green30;

  /// Blue
  final Color blue20;
  final Color blue40;
  final Color blue50;
  final Color blue60;

  /// CoolGrey
  final Color coolGrey10;

  @override
  ThemeExtension<OmnenestColorTheme> copyWith({
    final Color? accentDefault,
    final Color? primaryTextDefault,
    final Color? activeAccent,
    final Color? accentPressed,
    final Color? accentHover,
    final Color? secondaryDefaultTextBorder,
    final Color? secondaryPressedTextBorder,
    final Color? secondaryPressedBackground,
    final Color? secondaryDisabledTextBorder,
    final Color? secondaryLoadingCircleBorder,
    final Color? secondaryDefaultText,
    final Color? secondaryDisabledText,
    final Color? tertiaryPressedTextIcon,
    final Color? tertiaryPressedTextBorder,
    final Color? accentActiveBackground,
    final Color? accentDefaultBackground,
    final Color? semanticsTextError,
    final Color? semanticsTextWarning,
    final Color? semanticsTextInfo,
    final Color? semanticsTextSuccess,
    final Color? semanticsBackgroundError,
    final Color? semanticsBackgroundWarning,
    final Color? semanticsBackgroundInfo,
    final Color? semanticsBackgroundSuccess,
    final Color? semanticsIconError,
    final Color? semanticsIconWarning,
    final Color? semanticsIconInfo,
    final Color? semanticsIconSuccess,
    final Color? textPrimary,
    final Color? textSecondary,
    final Color? textTertiary,
    final Color? textDisabled,
    final Color? buttonSellDefaultBackground,
    final Color? buttonSellPressedBackground,
    final Color? buttonSellDisabledBackground,
    final Color? buttonSellLoadingBackground,
    final Color? buttonBuyDefaultBackground,
    final Color? buttonBuyPressedBackground,
    final Color? buttonBuyDisabledBackground,
    final Color? primaryDefaultBackground,
    final Color? primaryPressedBackground,
    final Color? primaryDisabledBackground,
    final Color? primaryLoadingBackground,
    final Color? primaryDefaultText,
    final Color? primaryDisabledText,
    final Color? tertiaryDisabledTextBorder,
    final Color? separator,
    final Color? borderInputDefault,
    final Color? borderInputDisabled,
    final Color? iconTertiary,
    final Color? surfaceL1,
    final Color? surfaceL2,
    final Color? surfaceL3,
    final Color? iconPrimary,
    final Color? iconSecondary,
    final Color? accentDisabled,
    final Color? textInversePrimary,
    final Color? textInverseTertiary,
    final Color? dataVisualization1,
    final Color? dataVisualization2,
    final Color? dataVisualization3,
    final Color? dataVisualization4,
    final Color? dataVisualization5,
    final Color? tooltipBackground,
    final Color? tooltipIconText,
    final Color? buttonBuyLoadingBackground,
    final Color? textInverseSecondary,
    final Color? shadow,
    final Color? green30,
    final Color? blue20,
    final Color? blue40,
    final Color? blue50,
    final Color? blue60,
    final Color? coolGrey10,
  }) {
    return OmnenestColorTheme(
      accentDefault: accentDefault ?? this.accentDefault,
      activeAccent: activeAccent ?? this.activeAccent,
      accentPressed: accentPressed ?? this.accentPressed,
      accentHover: accentHover ?? this.accentHover,
      secondaryDefaultTextBorder:
          secondaryDefaultTextBorder ?? this.secondaryDefaultTextBorder,
      secondaryPressedTextBorder:
          secondaryPressedTextBorder ?? this.secondaryPressedTextBorder,
      secondaryPressedBackground:
          secondaryPressedBackground ?? this.secondaryPressedBackground,
      secondaryDisabledTextBorder:
          secondaryDisabledTextBorder ?? this.secondaryDisabledTextBorder,
      secondaryLoadingCircleBorder:
          secondaryLoadingCircleBorder ?? this.secondaryLoadingCircleBorder,
      secondaryDefaultText: secondaryDefaultText ?? this.secondaryDefaultText,
      secondaryDisabledText:
          secondaryDisabledText ?? this.secondaryDisabledText,
      tertiaryPressedTextIcon:
          tertiaryPressedTextIcon ?? this.tertiaryPressedTextIcon,
      tertiaryDefaultTextIcon: tertiaryDefaultTextIcon,
      tertiaryDisabledTextBorder:
          tertiaryDisabledTextBorder ?? this.tertiaryDisabledTextBorder,
      accentActiveBackground:
          accentActiveBackground ?? this.accentActiveBackground,
      accentDefaultBackground:
          accentDefaultBackground ?? this.accentDefaultBackground,
      semanticsTextError: semanticsTextError ?? this.semanticsTextError,
      semanticsTextWarning: semanticsTextWarning ?? this.semanticsTextWarning,
      semanticsTextInfo: semanticsTextInfo ?? this.semanticsTextInfo,
      semanticsTextSuccess: semanticsTextSuccess ?? this.semanticsTextSuccess,
      semanticsBackgroundError:
          semanticsBackgroundError ?? this.semanticsBackgroundError,
      semanticsBackgroundWarning:
          semanticsBackgroundWarning ?? this.semanticsBackgroundWarning,
      semanticsBackgroundInfo:
          semanticsBackgroundInfo ?? this.semanticsBackgroundInfo,
      semanticsBackgroundSuccess:
          semanticsBackgroundSuccess ?? this.semanticsBackgroundSuccess,
      semanticsIconError: semanticsIconError ?? this.semanticsIconError,
      semanticsIconWarning: semanticsIconWarning ?? this.semanticsIconWarning,
      semanticsIconInfo: semanticsIconInfo ?? this.semanticsIconInfo,
      semanticsIconSuccess: semanticsIconSuccess ?? this.semanticsIconSuccess,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisabled: textDisabled ?? this.textDisabled,
      buttonSellDefaultBackground:
          buttonSellDefaultBackground ?? this.buttonSellDefaultBackground,
      buttonSellPressedBackground:
          buttonSellPressedBackground ?? this.buttonSellPressedBackground,
      buttonSellDisabledBackground:
          buttonSellDisabledBackground ?? this.buttonSellDisabledBackground,
      buttonSellLoadingBackground:
          buttonSellLoadingBackground ?? this.buttonSellLoadingBackground,
      buttonBuyDefaultBackground:
          buttonBuyDefaultBackground ?? this.buttonBuyDefaultBackground,
      buttonBuyPressedBackground:
          buttonBuyPressedBackground ?? this.buttonBuyPressedBackground,
      buttonBuyDisabledBackground:
          buttonBuyDisabledBackground ?? this.buttonBuyDisabledBackground,
      buttonBuyLoadingBackground:
          buttonBuyLoadingBackground ?? this.buttonBuyLoadingBackground,
      primaryTextDefault: primaryTextDefault ?? this.primaryTextDefault,
      primaryDefaultBackground:
          primaryDefaultBackground ?? this.primaryDefaultBackground,
      primaryPressedBackground:
          primaryPressedBackground ?? this.primaryPressedBackground,
      primaryDisabledBackground:
          primaryDisabledBackground ?? this.primaryDisabledBackground,
      primaryLoadingBackground:
          primaryLoadingBackground ?? this.primaryLoadingBackground,
      primaryDefaultText: primaryDefaultText ?? this.primaryDefaultText,
      primaryDisabledText: primaryDisabledText ?? this.primaryDisabledText,
      separator: separator ?? this.separator,
      borderInputDefault: borderInputDefault ?? this.borderInputDefault,
      borderInputDisabled: borderInputDisabled ?? this.borderInputDisabled,
      iconTertiary: iconTertiary ?? this.iconTertiary,
      surfaceL1: surfaceL1 ?? this.surfaceL1,
      surfaceL2: surfaceL2 ?? this.surfaceL2,
      surfaceL3: surfaceL3 ?? this.surfaceL3,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      textInversePrimary: textInversePrimary ?? this.textInversePrimary,
      accentDisabled: accentDisabled ?? this.accentDisabled,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      tooltipBackground: tooltipBackground ?? this.tooltipBackground,
      tooltipIconText: tooltipIconText ?? this.tooltipIconText,
      textInverseSecondary: textInverseSecondary ?? this.textInverseSecondary,
      textInverseTertiary: textInverseTertiary ?? this.textInverseTertiary,
      dataVisualization1: dataVisualization1 ?? this.dataVisualization1,
      dataVisualization2: dataVisualization2 ?? this.dataVisualization2,
      dataVisualization3: dataVisualization3 ?? this.dataVisualization3,
      dataVisualization4: dataVisualization4 ?? this.dataVisualization4,
      dataVisualization5: dataVisualization5 ?? this.dataVisualization5,
      shadow: shadow ?? this.shadow,
      green30: green30 ?? this.green30,
      blue20: blue20 ?? this.blue20,
      blue40: blue40 ?? this.blue40,
      blue50: blue50 ?? this.blue50,
      blue60: blue60 ?? this.blue60,
      coolGrey10: coolGrey10 ?? this.coolGrey10,
    );
  }

  @override
  ThemeExtension<OmnenestColorTheme> lerp(
    covariant final ThemeExtension<OmnenestColorTheme>? other,
    final double t,
  ) {
    if (other is! OmnenestColorTheme) {
      return this;
    }
    return OmnenestColorTheme(
      accentDefault: Color.lerp(accentDefault, other.accentDefault, t)!,
      activeAccent: Color.lerp(activeAccent, other.activeAccent, t)!,
      accentPressed: Color.lerp(accentPressed, other.accentPressed, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      secondaryDefaultTextBorder: Color.lerp(
        secondaryDefaultTextBorder,
        other.secondaryDefaultTextBorder,
        t,
      )!,
      secondaryPressedTextBorder: Color.lerp(
        secondaryPressedTextBorder,
        other.secondaryPressedTextBorder,
        t,
      )!,
      secondaryPressedBackground: Color.lerp(
        secondaryPressedBackground,
        other.secondaryPressedBackground,
        t,
      )!,
      secondaryDisabledTextBorder: Color.lerp(
        secondaryDisabledTextBorder,
        other.secondaryDisabledTextBorder,
        t,
      )!,
      secondaryLoadingCircleBorder: Color.lerp(
        secondaryLoadingCircleBorder,
        other.secondaryLoadingCircleBorder,
        t,
      )!,
      secondaryDefaultText:
          Color.lerp(secondaryDefaultText, other.secondaryDefaultText, t)!,
      secondaryDisabledText:
          Color.lerp(secondaryDisabledText, other.secondaryDisabledText, t)!,
      tertiaryPressedTextIcon: Color.lerp(
        tertiaryPressedTextIcon,
        other.tertiaryPressedTextIcon,
        t,
      )!,
      tertiaryDefaultTextIcon: Color.lerp(
        tertiaryDefaultTextIcon,
        other.tertiaryDefaultTextIcon,
        t,
      )!,
      tertiaryDisabledTextBorder: Color.lerp(
        tertiaryDisabledTextBorder,
        other.tertiaryDisabledTextBorder,
        t,
      )!,
      accentActiveBackground:
          Color.lerp(accentActiveBackground, other.accentActiveBackground, t)!,
      accentDefaultBackground: Color.lerp(
        accentDefaultBackground,
        other.accentDefaultBackground,
        t,
      )!,
      semanticsTextError:
          Color.lerp(semanticsTextError, other.semanticsTextError, t)!,
      semanticsTextWarning:
          Color.lerp(semanticsTextWarning, other.semanticsTextWarning, t)!,
      semanticsTextInfo:
          Color.lerp(semanticsTextInfo, other.semanticsTextInfo, t)!,
      semanticsTextSuccess:
          Color.lerp(semanticsTextSuccess, other.semanticsTextSuccess, t)!,
      semanticsBackgroundError: Color.lerp(
        semanticsBackgroundError,
        other.semanticsBackgroundError,
        t,
      )!,
      semanticsBackgroundWarning: Color.lerp(
        semanticsBackgroundWarning,
        other.semanticsBackgroundWarning,
        t,
      )!,
      semanticsBackgroundInfo: Color.lerp(
        semanticsBackgroundInfo,
        other.semanticsBackgroundInfo,
        t,
      )!,
      semanticsBackgroundSuccess: Color.lerp(
        semanticsBackgroundSuccess,
        other.semanticsBackgroundSuccess,
        t,
      )!,
      semanticsIconError:
          Color.lerp(semanticsIconError, other.semanticsIconError, t)!,
      semanticsIconWarning:
          Color.lerp(semanticsIconWarning, other.semanticsIconWarning, t)!,
      semanticsIconInfo:
          Color.lerp(semanticsIconInfo, other.semanticsIconInfo, t)!,
      semanticsIconSuccess:
          Color.lerp(semanticsIconSuccess, other.semanticsIconSuccess, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      tooltipIconText: Color.lerp(tooltipIconText, other.tooltipIconText, t)!,
      buttonSellDefaultBackground: Color.lerp(
        buttonSellDefaultBackground,
        other.buttonSellDefaultBackground,
        t,
      )!,
      buttonSellPressedBackground: Color.lerp(
        buttonSellPressedBackground,
        other.buttonSellPressedBackground,
        t,
      )!,
      buttonSellDisabledBackground: Color.lerp(
        buttonSellDisabledBackground,
        other.buttonSellDisabledBackground,
        t,
      )!,
      buttonSellLoadingBackground: Color.lerp(
        buttonSellLoadingBackground,
        other.buttonSellLoadingBackground,
        t,
      )!,
      buttonBuyDefaultBackground: Color.lerp(
        buttonBuyDefaultBackground,
        other.buttonBuyDefaultBackground,
        t,
      )!,
      buttonBuyPressedBackground: Color.lerp(
        buttonBuyPressedBackground,
        other.buttonBuyPressedBackground,
        t,
      )!,
      buttonBuyDisabledBackground: Color.lerp(
        buttonBuyDisabledBackground,
        other.buttonBuyDisabledBackground,
        t,
      )!,
      buttonBuyLoadingBackground: Color.lerp(
        buttonBuyLoadingBackground,
        other.buttonBuyLoadingBackground,
        t,
      ),
      primaryTextDefault:
          Color.lerp(primaryTextDefault, other.primaryTextDefault, t)!,
      primaryDefaultBackground: Color.lerp(
        primaryDefaultBackground,
        other.primaryDefaultBackground,
        t,
      )!,
      primaryPressedBackground: Color.lerp(
        primaryPressedBackground,
        other.primaryPressedBackground,
        t,
      )!,
      primaryDisabledBackground: Color.lerp(
        primaryDisabledBackground,
        other.primaryDisabledBackground,
        t,
      )!,
      primaryLoadingBackground: Color.lerp(
        primaryLoadingBackground,
        other.primaryLoadingBackground,
        t,
      )!,
      primaryDefaultText: Color.lerp(
        primaryDefaultText,
        other.primaryDefaultText,
        t,
      )!,
      primaryDisabledText: Color.lerp(
        primaryDisabledText,
        other.primaryDisabledText,
        t,
      )!,
      surfaceL1: Color.lerp(surfaceL1, other.surfaceL1, t)!,
      surfaceL2: Color.lerp(surfaceL2, other.surfaceL2, t)!,
      surfaceL3: Color.lerp(surfaceL3, other.surfaceL3, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconSecondary: Color.lerp(iconSecondary, other.iconSecondary, t)!,
      textInversePrimary:
          Color.lerp(textInversePrimary, other.textInversePrimary, t)!,
      accentDisabled: Color.lerp(accentDisabled, other.accentDisabled, t)!,
      textInverseSecondary:
          Color.lerp(textInverseSecondary, other.textInverseSecondary, t)!,
      textInverseTertiary:
          Color.lerp(textInverseTertiary, other.textInverseTertiary, t)!,
      separator: Color.lerp(separator, other.separator, t)!,
      borderInputDefault:
          Color.lerp(borderInputDefault, other.borderInputDefault, t)!,
      borderInputDisabled:
          Color.lerp(borderInputDisabled, other.borderInputDisabled, t)!,
      iconTertiary: Color.lerp(iconTertiary, other.iconTertiary, t)!,
      tooltipBackground:
          Color.lerp(tooltipBackground, other.tooltipBackground, t)!,
      dataVisualization1: Color.lerp(
        dataVisualization1,
        other.dataVisualization1,
        t,
      )!,
      dataVisualization2: Color.lerp(
        dataVisualization2,
        other.dataVisualization2,
        t,
      )!,
      dataVisualization3: Color.lerp(
        dataVisualization3,
        other.dataVisualization3,
        t,
      )!,
      dataVisualization4: Color.lerp(
        dataVisualization4,
        other.dataVisualization4,
        t,
      )!,
      dataVisualization5: Color.lerp(
        dataVisualization5,
        other.dataVisualization5,
        t,
      )!,
      shadow: Color.lerp(
        shadow,
        other.shadow,
        t,
      )!,
      green30: Color.lerp(
        green30,
        other.green30,
        t,
      )!,
      blue20: Color.lerp(
        blue20,
        other.blue20,
        t,
      )!,
      blue40: Color.lerp(
        blue40,
        other.blue40,
        t,
      )!,
      blue50: Color.lerp(
        blue50,
        other.blue50,
        t,
      )!,
      blue60: Color.lerp(
        blue60,
        other.blue60,
        t,
      )!,
      coolGrey10: Color.lerp(
        coolGrey10,
        other.coolGrey10,
        t,
      )!,
    );
  }
}
