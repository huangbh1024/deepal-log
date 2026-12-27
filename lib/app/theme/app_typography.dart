import 'package:material_ui/material_ui.dart';

/// 字体与文本层级，字号 / 行高 / 字重对齐设计稿的 typography token。
///
/// 模板不内置字体文件，默认使用系统字体。接入品牌字体（Alata / Instrument
/// Sans / Red Hat Mono）时，在 pubspec.yaml 的 fonts 中声明并在 [textTheme]
/// 里追加 fontFamily。
class AppTypography {
  const AppTypography._();

  /// 中文回退字体，保证数字字体缺失时中文不会出现方框。
  static const _fontFamilyFallback = <String>[
    'PingFang SC',
    'HarmonyOS Sans SC',
    'Noto Sans SC',
    'sans-serif',
  ];

  static const _tabularFigures = <FontFeature>[FontFeature.tabularFigures()];

  /// display-lg-mobile：28 / 34，700。
  static const displaySmall = TextStyle(
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
  );

  /// headline-lg-mobile：20 / 26，700。
  static const headlineSmall = TextStyle(
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
  );

  /// headline-md：18 / 24，600。
  static const titleLarge = TextStyle(
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
  );

  /// title-md：16 / 22，600。
  static const titleMedium = TextStyle(
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
  );

  /// body-md：14 / 20，400。
  static const bodyLarge = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  );

  /// body-sm：12 / 17，400。
  static const bodyMedium = TextStyle(
    fontSize: 12,
    height: 17 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
  );

  static const bodySmall = TextStyle(
    fontSize: 11,
    height: 16 / 11,
    fontWeight: FontWeight.w400,
  );

  /// label-lg：14 / 18，600。
  static const labelLarge = TextStyle(
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  /// label-sm：12 / 14，500。
  static const labelMedium = TextStyle(
    fontSize: 12,
    height: 14 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
  );

  static const labelSmall = TextStyle(
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w500,
  );

  /// mono-sm：12 / 16，500，用于更新时间等辅助信息。
  static const monoSmall = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    fontFamily: 'monospace',
  );

  static TextTheme textTheme(Color color) {
    TextStyle withColor(TextStyle style) => style.copyWith(
      color: color,
      fontFamilyFallback: _fontFamilyFallback,
      fontFeatures: _tabularFigures,
    );

    return TextTheme(
      displaySmall: withColor(displaySmall),
      headlineSmall: withColor(headlineSmall),
      titleLarge: withColor(titleLarge),
      titleMedium: withColor(titleMedium),
      titleSmall: withColor(labelLarge),
      bodyLarge: withColor(bodyLarge),
      bodyMedium: withColor(bodyMedium),
      bodySmall: withColor(bodySmall),
      labelLarge: withColor(labelLarge),
      labelMedium: withColor(labelMedium),
      labelSmall: withColor(labelSmall),
    );
  }
}
