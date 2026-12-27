import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

/// 由语义色 + 布局 token 组装 ThemeData。
///
/// 需要定制组件样式（按钮、输入框、导航栏等）时，在 [_build] 里统一添加
/// 对应组件的 theme，避免在每个页面重复写 style。
class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(
    brightness: Brightness.light,
    palette: AppPalette.light,
    tokens: AppTokens.light,
  );

  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    palette: AppPalette.dark,
    tokens: AppTokens.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required AppPalette palette,
    required AppTokens tokens,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: palette.primary,
      onPrimary: palette.onPrimary,
      primaryContainer: palette.primaryContainer,
      onPrimaryContainer: palette.onPrimaryContainer,
      secondary: palette.secondary,
      onSecondary: palette.onSecondary,
      secondaryContainer: palette.secondaryContainer,
      onSecondaryContainer: palette.onSecondaryContainer,
      tertiary: palette.tertiary,
      onTertiary: palette.onTertiary,
      error: palette.error,
      onError: palette.onError,
      errorContainer: palette.errorSoft,
      onErrorContainer: palette.onError,
      surface: palette.surface,
      onSurface: palette.onSurface,
      onSurfaceVariant: palette.onSurfaceVariant,
      outline: palette.outline,
      outlineVariant: palette.outlineVariant,
      shadow: palette.shadow,
      scrim: palette.shadow,
      inverseSurface: palette.onSurface,
      onInverseSurface: palette.surface,
      surfaceContainerLowest: palette.surfaceLowest,
      surfaceContainerLow: palette.surfaceContainerLow,
      surfaceContainer: palette.surfaceContainer,
      surfaceContainerHigh: palette.surfaceContainerHigh,
      surfaceContainerHighest: palette.surfaceContainerHighest,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.surface,
      textTheme: AppTypography.textTheme(palette.onSurface),
      extensions: <ThemeExtension<dynamic>>[palette, tokens],
      dividerTheme: DividerThemeData(
        color: palette.outlineVariant.withValues(alpha: 0.25),
        thickness: 1,
        space: 1,
      ),
    );
  }
}
