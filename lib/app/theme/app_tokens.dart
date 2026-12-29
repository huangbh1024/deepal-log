import 'package:material_ui/material_ui.dart';

/// 间距、圆角、阴影等布局 token，随深浅色切换。
///
/// 数值取自设计稿的 Tailwind spacing / borderRadius / shadow 配置，
/// 页面里不要散落魔法数字，优先引用 `context.tokens.xxx`。
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.pagePadding,
    required this.gutter,
    required this.spaceXs,
    required this.spaceSm,
    required this.spaceMd,
    required this.spaceLg,
    required this.spaceXl,
    required this.spaceSection,
    required this.radiusCard,
    required this.radiusLarge,
    required this.radiusMedium,
    required this.radiusSmall,
    required this.radiusTiny,
    required this.radiusPill,
    required this.bottomContentInset,
    required this.cardShadow,
    required this.navShadow,
  });

  final double pagePadding;
  final double gutter;
  final double spaceXs;
  final double spaceSm;
  final double spaceMd;
  final double spaceLg;
  final double spaceXl;

  /// 页面大区块之间的垂直间距（设计稿 `gap-section`）。
  final double spaceSection;
  final double radiusCard;
  final double radiusLarge;
  final double radiusMedium;
  final double radiusSmall;

  /// 复选框等小部件的圆角（设计稿 `rounded-sm`）。
  final double radiusTiny;
  final double radiusPill;

  /// 列表底部留白，避免内容被悬浮底栏与中央按钮遮挡。
  final double bottomContentInset;
  final List<BoxShadow> cardShadow;
  final List<BoxShadow> navShadow;

  static const light = AppTokens(
    pagePadding: 16,
    gutter: 12,
    spaceXs: 4,
    spaceSm: 8,
    spaceMd: 12,
    spaceLg: 16,
    spaceXl: 24,
    spaceSection: 20,
    radiusCard: 20,
    radiusLarge: 16,
    radiusMedium: 14,
    radiusSmall: 10,
    radiusTiny: 6,
    radiusPill: 999,
    bottomContentInset: 104,
    cardShadow: [
      BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
    ],
    navShadow: [
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 15,
        offset: Offset(0, 10),
        spreadRadius: -3,
      ),
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 6,
        offset: Offset(0, 4),
        spreadRadius: -4,
      ),
    ],
  );

  static const dark = AppTokens(
    pagePadding: 16,
    gutter: 12,
    spaceXs: 4,
    spaceSm: 8,
    spaceMd: 12,
    spaceLg: 16,
    spaceXl: 24,
    spaceSection: 20,
    radiusCard: 20,
    radiusLarge: 16,
    radiusMedium: 14,
    radiusSmall: 10,
    radiusTiny: 6,
    radiusPill: 999,
    bottomContentInset: 104,
    cardShadow: [
      BoxShadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1)),
    ],
    navShadow: [
      BoxShadow(
        color: Color(0x66000000),
        blurRadius: 15,
        offset: Offset(0, 10),
        spreadRadius: -3,
      ),
      BoxShadow(
        color: Color(0x4D000000),
        blurRadius: 6,
        offset: Offset(0, 4),
        spreadRadius: -4,
      ),
    ],
  );

  @override
  AppTokens copyWith() => this;

  @override
  AppTokens lerp(covariant AppTokens? other, double t) {
    if (other == null) {
      return this;
    }
    List<BoxShadow> lerpShadow(List<BoxShadow> a, List<BoxShadow> b) {
      if (a.length != b.length) {
        return t < 0.5 ? a : b;
      }
      return [
        for (var i = 0; i < a.length; i++)
          BoxShadow.lerp(a[i], b[i], t) ?? a[i],
      ];
    }

    return AppTokens(
      pagePadding: _lerpDouble(pagePadding, other.pagePadding, t),
      gutter: _lerpDouble(gutter, other.gutter, t),
      spaceXs: _lerpDouble(spaceXs, other.spaceXs, t),
      spaceSm: _lerpDouble(spaceSm, other.spaceSm, t),
      spaceMd: _lerpDouble(spaceMd, other.spaceMd, t),
      spaceLg: _lerpDouble(spaceLg, other.spaceLg, t),
      spaceXl: _lerpDouble(spaceXl, other.spaceXl, t),
      spaceSection: _lerpDouble(spaceSection, other.spaceSection, t),
      radiusCard: _lerpDouble(radiusCard, other.radiusCard, t),
      radiusLarge: _lerpDouble(radiusLarge, other.radiusLarge, t),
      radiusMedium: _lerpDouble(radiusMedium, other.radiusMedium, t),
      radiusSmall: _lerpDouble(radiusSmall, other.radiusSmall, t),
      radiusTiny: _lerpDouble(radiusTiny, other.radiusTiny, t),
      radiusPill: _lerpDouble(radiusPill, other.radiusPill, t),
      bottomContentInset: _lerpDouble(
        bottomContentInset,
        other.bottomContentInset,
        t,
      ),
      cardShadow: lerpShadow(cardShadow, other.cardShadow),
      navShadow: lerpShadow(navShadow, other.navShadow),
    );
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;
}

extension AppTokensContext on BuildContext {
  AppTokens get tokens =>
      Theme.of(this).extension<AppTokens>() ?? AppTokens.light;
}
