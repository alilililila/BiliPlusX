import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart'
    show
        BorderRadius,
        Radius,
        BoxConstraints,
        ButtonStyle,
        VisualDensity,
        FontWeight,
        TextStyle;

abstract final class Style {
  static const cardSpace = 9.0;
  static const safeSpace = 12.0;
  static const mdRadius = BorderRadius.all(imgRadius);
  static const imgRadius = Radius.circular(10);
  static const borderRadius6 = BorderRadius.all(.circular(6));
  static const pillRadius = BorderRadius.all(.circular(20));
  static const aspectRatio = 16 / 10;
  static const aspectRatio16x9 = 16 / 9;
  static const aspectRatio3x4 = 3 / 4;
  static const imgMaxRatio = 2.6;
  static const bottomSheetRadius = BorderRadius.vertical(top: .circular(18));
  static const dialogFixedConstraints = BoxConstraints.tightFor(width: 420);
  static const topBarHeight = 52.0;
  static const buttonStyle = ButtonStyle(
    visualDensity: VisualDensity(horizontal: -2, vertical: -1.25),
    tapTargetSize: .shrinkWrap,
  );
  static const placeHolder = '\uFFFC';
  static const cardTitleStyle = TextStyle(height: 1.38, fontSize: 15);
  static TextStyle get introTitleStyle {
    final base = Pref.appFontWeight;
    final weight = Pref.boldIntroTitle
        ? (base == null ? FontWeight.w600 : Pref.boldWeightOf(base))
        : base;
    return TextStyle(
      fontSize: 16,
      fontWeight: weight,
      fontVariations: weight == null ? null : Pref.fontVariationsOf(weight),
      height: 1.35,
    );
  }
}
