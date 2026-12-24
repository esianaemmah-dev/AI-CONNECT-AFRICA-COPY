import 'package:flutter/material.dart';

/// AI Connect Africa brand tokens — white-first canvas, deep navy type, and
/// the logo's cyan→blue→violet gradient reserved for emphasis.
///
/// Every hue here is sampled from the app icon
/// (`assets/branding/ai-connect-africa-logo.png`): cyan #00A8EB at the top of
/// the ring, blue ~#0075E9 through the "AI", electric violet ~#5800E6 at the
/// bottom. Tokens used as text are nudged just dark enough to pass WCAG AA
/// on white; the raw logo values appear only inside gradients.
class AppColors {
  const AppColors._({
    required this.bgTop,
    required this.bgBottom,
    required this.pageGradientMid,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.border,
    required this.iconWell,
    required this.isDark,
  });

  final Color bgTop;
  final Color bgBottom;
  final Color pageGradientMid;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color border;
  final Color iconWell;
  final bool isDark;

  Color get textOnSurface => textPrimary;
  Color get pageBg => bgBottom;
  Color get card => surface;

  static const AppColors light = AppColors._(
    bgTop: Color(0xFFEEF3FC),
    bgBottom: Color(0xFFF6F9FF),
    pageGradientMid: Color(0xFFF2F6FE),
    surface: Color(0xFFF9FBFF),
    textPrimary: Color(0xFF0B132B),
    textSecondary: Color(0xFF4D5C7D),
    textHint: Color(0xFF8392B0),
    border: Color(0xFFE0E8F6),
    iconWell: Color(0xFFEBF1FC),
    isDark: false,
  );

  static const AppColors darkTheme = AppColors._(
    bgTop: Color(0xFF070E22),
    bgBottom: Color(0xFF0A1330),
    pageGradientMid: Color(0xFF0A1330),
    surface: Color(0xFF131E42),
    textPrimary: Color(0xFFE8EEFC),
    textSecondary: Color(0xFFA3B2D6),
    textHint: Color(0xFF7385AD),
    border: Color(0xFF26345E),
    iconWell: Color(0xFF1A2750),
    isDark: true,
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTheme : light;

  static Color pageBackground(BuildContext context) =>
      of(context).isDark ? darkTheme.bgBottom : light.bgBottom;

  /// Soft-lit ice-slate shell canvas; HomeAtmosphereBackground adds glow.
  static BoxDecoration pageDecoration(BuildContext context) {
    final c = of(context);
    if (c.isDark) {
      return BoxDecoration(color: c.bgBottom);
    }
    return const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFEEF3FC),
          Color(0xFFF5F8FF),
          Color(0xFFEFF4FD),
        ],
      ),
    );
  }

  // Brand — sampled from the logo (assets/branding/ai-connect-africa-logo.png),
  // whose gradient runs cyan (top right) → blue → violet (bottom left). Every
  // blue in the app is one of these stops or a tint of one.
  static const Color primary = logoBlue;
  static const Color primaryLight = Color(0xFF4D93F5); // logoBlue, lighter
  static const Color accent = logoBlue;
  static const Color accentDeep = logoBlueDeep;
  static const Color secondary = brandViolet;

  /// The logo's stops.
  static const Color brandCyan = Color(0xFF009AEB);
  static const Color logoBlue = Color(0xFF0057E7);
  static const Color logoBlueDeep = Color(0xFF002DE1);
  static const Color brandViolet = Color(0xFF5A00F3);
  static const Color brandVioletDeep = Color(0xFF4100C8);
  static const Color navy = Color(0xFF0B1B4D);

  static Color get accentGlow => primary.withValues(alpha: 0.24);

  static Color glassFill(BuildContext context, {bool strong = false}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (strong) {
      return dark
          ? const Color(0xFF1A2750).withValues(alpha: 0.95)
          : const Color(0xFFFFFFFF);
    }
    return dark
        ? const Color(0xFF1A2750).withValues(alpha: 0.85)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.95);
  }

  static Color glassBorderHighlight(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Colors.white.withValues(alpha: 0.12)
          : Colors.white.withValues(alpha: 0.90);

  static Color glassBorderDim(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF26345E).withValues(alpha: 0.40)
          : const Color(0xFFE6EDFA);

  static const Color glassShadow = Color(0x140B1B4D);
  static const double glassBlurSigma = 12;
  static const double glassBlurSigmaHeavy = 16;

  static const Color gold = Color(0xFFEE7A2B);
  static const Color surfaceDark = Color(0xFF131E42);
  static const Color cardOverlay = Color(0x330B1B4D);

  /// The category-accent set. Everything that needs to tell one card apart
  /// from the next draws from these rather than inventing a hex. Blue, violet
  /// and cyan are the logo's three stops; teal/green/orange are kept only for
  /// meaning (ready/verified, success, streak fire, awards, warnings).
  static const Color accentBlue = logoBlue;
  static const Color accentViolet = brandViolet;
  static const Color accentCyan = brandCyan;
  static const Color accentTeal = Color(0xFF0FA37F);
  static const Color accentOrange = Color(0xFFEE7A2B);
  static const Color accentGreen = Color(0xFF12A06A);
  static const Color accentSlate = Color(0xFF8290AE);

  // Learning mode accents — one logo stop each.
  static const Color learnColor = accentViolet;
  static const Color practiceColor = accentBlue;
  static const Color createColor = accentCyan;

  /// Also carries "verified / ready" states across the app, so it stays green.
  static const Color teachColor = accentTeal;

  // Domain category colors
  static const Color technologyColor = accentBlue;
  static const Color businessColor = accentTeal;
  static const Color academicColor = Color(0xFF7C4DFF);
  static const Color agricultureColor = accentGreen;
  static const Color lifeSkillsColor = accentCyan;

  static const Color online = accentTeal;
  static const Color offline = accentSlate;

  /// Hero/card text wash over decorative PNG — brightness-aware.
  static List<Color> heroOverlayColors(BuildContext context) {
    if (of(context).isDark) {
      return [
        const Color(0xFF0A1330).withValues(alpha: 0.82),
        const Color(0xFF0A1330).withValues(alpha: 0.55),
        const Color(0xFF0A1330).withValues(alpha: 0.20),
        Colors.transparent,
      ];
    }
    return [
      Colors.white.withValues(alpha: 0.92),
      Colors.white.withValues(alpha: 0.72),
      Colors.white.withValues(alpha: 0.35),
      Colors.transparent,
    ];
  }

  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [accentBlue, brandViolet],
  );

  static const LinearGradient fabGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brandCyan, brandViolet],
  );

  /// The logo's signature emphasis gradient — headline accents, stage bars,
  /// and anything that should read as the brand rather than as a surface.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [brandCyan, logoBlue, brandViolet],
  );

  /// The student's own chat bubble: a soft wash of the logo's blue→violet
  /// with navy ink, rather than a solid brand fill that shouts over the reply.
  static LinearGradient userBubbleGradient(BuildContext context) =>
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: of(context).isDark
            ? const [Color(0xFF1B2B5C), Color(0xFF22215A)]
            : const [Color(0xFFEAF2FE), Color(0xFFF0EBFE)],
      );

  static Color userBubbleBorder(BuildContext context) =>
      of(context).isDark ? const Color(0xFF2C3B70) : const Color(0xFFD9E4FB);

  /// Dual-direction soft-3D shadow: crisp white top-left rim highlight paired
  /// with a cool blue-grey ambient drop shadow.
  List<BoxShadow> softShadow(bool isDark) => isDark
      ? const [
          BoxShadow(
            color: Color(0x40040816),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0xEBFFFFFF),
            blurRadius: 12,
            offset: Offset(-4, -4),
          ),
          BoxShadow(
            color: Color(0x1E1B3570),
            blurRadius: 20,
            offset: Offset(4, 9),
          ),
        ];

  /// Subtle colored glow under primary gradient buttons and active chips.
  static List<BoxShadow> glowShadow(Color color, {bool isDark = false}) => [
        BoxShadow(
          color: color.withValues(alpha: isDark ? 0.42 : 0.32),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];

  /// Sculpted soft-3D surface decoration for cards, pills, and icon wells.
  BoxDecoration sculptedSurface({
    double radius = 20,
    Color? tint,
    bool elevated = true,
  }) {
    final t = tint;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: t != null
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(surface, t, isDark ? 0.18 : 0.08)!,
                Color.lerp(surface, t, isDark ? 0.06 : 0.02)!,
              ],
            )
          : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF17244E), Color(0xFF111B3C)]
                  : const [Color(0xFFFFFFFF), Color(0xFFF3F7FF)],
            ),
      border: Border.all(
        color: t != null
            ? t.withValues(alpha: isDark ? 0.32 : 0.22)
            : (isDark
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.white.withValues(alpha: 0.92)),
        width: 1.2,
      ),
      boxShadow: elevated ? softShadow(isDark) : null,
    );
  }

  List<BoxShadow> navShadow(bool isDark) => isDark
      ? const [
          BoxShadow(
            color: Color(0x4D040816),
            blurRadius: 24,
            offset: Offset(0, -4),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x161B3570),
            blurRadius: 24,
            offset: Offset(0, -4),
          ),
        ];
}
