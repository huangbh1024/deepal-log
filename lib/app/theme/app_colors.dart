import 'package:material_ui/material_ui.dart';

/// 应用语义色，对应 Stitch 设计稿的 Material 色彩角色。
///
/// 业务代码不要直接写十六进制颜色，统一从 `context.palette` 或
/// `Theme.of(context).colorScheme` 取值，保证深浅色一致。
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.primarySoft,
    required this.primarySoftStrong,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.secondarySoft,
    required this.secondarySoftFaint,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiarySoft,
    required this.error,
    required this.onError,
    required this.errorSoft,
    required this.chartOther,
    required this.cardBorder,
    required this.shadow,
  });

  final Color background;
  final Color surface;

  /// 卡片最底层表面（设计稿 `surface-container-lowest`）。
  final Color surfaceLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  /// 浅主色底：状态胶囊、次级按钮、图标底。
  final Color primarySoft;
  final Color primarySoftStrong;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color secondarySoft;
  final Color secondarySoftFaint;
  final Color tertiary;
  final Color onTertiary;
  final Color tertiarySoft;
  final Color error;
  final Color onError;
  final Color errorSoft;

  /// 趋势图「其他开销」曲线与填充。
  final Color chartOther;
  final Color cardBorder;
  final Color shadow;

  static const light = AppPalette(
    background: Color(0xFFFAF8FF),
    surface: Color(0xFFFFFFFF),
    surfaceLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF3F3FE),
    surfaceContainer: Color(0xFFEDEDF9),
    surfaceContainerHigh: Color(0xFFE7E7F3),
    surfaceContainerHighest: Color(0xFFE1E2ED),
    onSurface: Color(0xFF191B23),
    onSurfaceVariant: Color(0xFF434655),
    outline: Color(0xFF737686),
    outlineVariant: Color(0xFFC3C6D7),
    primary: Color(0xFF004AC6),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF2563EB),
    onPrimaryContainer: Color(0xFFEEEFFF),
    primarySoft: Color(0xFFEEF0FF),
    primarySoftStrong: Color(0xFFDBE1FF),
    secondary: Color(0xFF006C4A),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFF82F5C1),
    onSecondaryContainer: Color(0xFF00714E),
    secondarySoft: Color(0xFFBEFFDC),
    secondarySoftFaint: Color(0xFFF4FFF6),
    tertiary: Color(0xFF824500),
    onTertiary: Color(0xFFFFFFFF),
    tertiarySoft: Color(0xFFFFEDE3),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorSoft: Color(0xFFFFDAD6),
    chartOther: Color(0xFFD97707),
    cardBorder: Color(0x4DC3C6D7),
    shadow: Color(0xFF191B23),
  );

  static const dark = AppPalette(
    background: Color(0xFF11131B),
    surface: Color(0xFF0C0E16),
    surfaceLowest: Color(0xFF0C0E16),
    surfaceContainerLow: Color(0xFF191B23),
    surfaceContainer: Color(0xFF1D1F27),
    surfaceContainerHigh: Color(0xFF282A32),
    surfaceContainerHighest: Color(0xFF32343D),
    onSurface: Color(0xFFE1E2ED),
    onSurfaceVariant: Color(0xFFC3C6D7),
    outline: Color(0xFF8D90A0),
    outlineVariant: Color(0xFF434655),
    primary: Color(0xFFB4C5FF),
    onPrimary: Color(0xFF002A78),
    primaryContainer: Color(0xFF2563EB),
    onPrimaryContainer: Color(0xFFEEEFFF),
    primarySoft: Color(0xFF1D2740),
    primarySoftStrong: Color(0xFF2A3A5F),
    secondary: Color(0xFF68DBA9),
    onSecondary: Color(0xFF003825),
    secondaryContainer: Color(0xFF25A475),
    onSecondaryContainer: Color(0xFF002114),
    secondarySoft: Color(0xFF153D31),
    secondarySoftFaint: Color(0xFF0F2620),
    tertiary: Color(0xFFFFB77D),
    onTertiary: Color(0xFF4D2600),
    tertiarySoft: Color(0xFF3D2A1B),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorSoft: Color(0xFF93000A),
    chartOther: Color(0xFFFFB77D),
    cardBorder: Color(0x4D434655),
    shadow: Color(0xFF000000),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) {
      return this;
    }
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceLowest: Color.lerp(surfaceLowest, other.surfaceLowest, t)!,
      surfaceContainerLow: Color.lerp(
        surfaceContainerLow,
        other.surfaceContainerLow,
        t,
      )!,
      surfaceContainer: Color.lerp(
        surfaceContainer,
        other.surfaceContainer,
        t,
      )!,
      surfaceContainerHigh: Color.lerp(
        surfaceContainerHigh,
        other.surfaceContainerHigh,
        t,
      )!,
      surfaceContainerHighest: Color.lerp(
        surfaceContainerHighest,
        other.surfaceContainerHighest,
        t,
      )!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant: Color.lerp(
        onSurfaceVariant,
        other.onSurfaceVariant,
        t,
      )!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      onPrimaryContainer: Color.lerp(
        onPrimaryContainer,
        other.onPrimaryContainer,
        t,
      )!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      primarySoftStrong: Color.lerp(
        primarySoftStrong,
        other.primarySoftStrong,
        t,
      )!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      secondaryContainer: Color.lerp(
        secondaryContainer,
        other.secondaryContainer,
        t,
      )!,
      onSecondaryContainer: Color.lerp(
        onSecondaryContainer,
        other.onSecondaryContainer,
        t,
      )!,
      secondarySoft: Color.lerp(secondarySoft, other.secondarySoft, t)!,
      secondarySoftFaint: Color.lerp(
        secondarySoftFaint,
        other.secondarySoftFaint,
        t,
      )!,
      tertiary: Color.lerp(tertiary, other.tertiary, t)!,
      onTertiary: Color.lerp(onTertiary, other.onTertiary, t)!,
      tertiarySoft: Color.lerp(tertiarySoft, other.tertiarySoft, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      errorSoft: Color.lerp(errorSoft, other.errorSoft, t)!,
      chartOther: Color.lerp(chartOther, other.chartOther, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
