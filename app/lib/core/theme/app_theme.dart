import 'package:material_ui/material_ui.dart';

/// 합격궤도 색상 토큰.
///
/// 차가운 회백색 바탕에 흰 카드를 올리고, 선명한 파랑 한 가지를 중심색으로 쓴다.
/// 카드는 테두리 없이 바탕과의 명도 차이로만 구분한다.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.brand,
    required this.onBrand,
    required this.brandSoft,
    required this.onBrandSoft,
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.warningSoft,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color outline;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color brand;
  final Color onBrand;
  final Color brandSoft;
  final Color onBrandSoft;
  final Color success;
  final Color successSoft;
  final Color danger;
  final Color dangerSoft;
  final Color warning;
  final Color warningSoft;

  static const light = AppColors(
    background: Color(0xFFF4F6FA),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEEF1F6),
    outline: Color(0xFFE4E8EF),
    textPrimary: Color(0xFF141A26),
    textSecondary: Color(0xFF566072),
    textTertiary: Color(0xFF7A8494),
    brand: Color(0xFF3355FF),
    onBrand: Color(0xFFFFFFFF),
    brandSoft: Color(0xFFE9EEFF),
    onBrandSoft: Color(0xFF1E3FC4),
    success: Color(0xFF0B8457),
    successSoft: Color(0xFFE1F5EC),
    danger: Color(0xFFD63A42),
    dangerSoft: Color(0xFFFDEBEC),
    warning: Color(0xFFA35F00),
    warningSoft: Color(0xFFFFF2D9),
  );

  static const dark = AppColors(
    background: Color(0xFF0D1016),
    surface: Color(0xFF171B24),
    surfaceMuted: Color(0xFF212733),
    outline: Color(0xFF2B3340),
    textPrimary: Color(0xFFEDF0F5),
    textSecondary: Color(0xFFA8B1C0),
    textTertiary: Color(0xFF7B8595),
    brand: Color(0xFF8AA2FF),
    onBrand: Color(0xFF0B1436),
    brandSoft: Color(0xFF1C2752),
    onBrandSoft: Color(0xFFD9E1FF),
    success: Color(0xFF4FCB9D),
    successSoft: Color(0xFF12312A),
    danger: Color(0xFFFF858C),
    dangerSoft: Color(0xFF3C1D22),
    warning: Color(0xFFF3B95A),
    warningSoft: Color(0xFF372A0F),
  );

  /// 홈의 "오늘의 학습" 카드 전용: 밤하늘 남색 바탕 위에 밝은 글자.
  /// 라이트·다크 어느 쪽에서도 같은 모습으로 쓴다.
  static const night = AppColors(
    background: Color(0xFF151B33),
    surface: Color(0xFF151B33),
    surfaceMuted: Color(0xFF2A3359),
    outline: Color(0xFF323B60),
    textPrimary: Color(0xFFF3F5FA),
    textSecondary: Color(0xFFB4BDD6),
    textTertiary: Color(0xFF8590AE),
    brand: Color(0xFF8AA2FF),
    onBrand: Color(0xFF0B1436),
    brandSoft: Color(0xFF28346A),
    onBrandSoft: Color(0xFFD9E1FF),
    success: Color(0xFF5AD6A8),
    successSoft: Color(0xFF17382F),
    danger: Color(0xFFFF858C),
    dangerSoft: Color(0xFF3C1D22),
    warning: Color(0xFFF3B95A),
    warningSoft: Color(0xFF3A2D12),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceMuted: mix(surfaceMuted, other.surfaceMuted),
      outline: mix(outline, other.outline),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textTertiary: mix(textTertiary, other.textTertiary),
      brand: mix(brand, other.brand),
      onBrand: mix(onBrand, other.onBrand),
      brandSoft: mix(brandSoft, other.brandSoft),
      onBrandSoft: mix(onBrandSoft, other.onBrandSoft),
      success: mix(success, other.success),
      successSoft: mix(successSoft, other.successSoft),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

/// 간격·모서리 토큰.
abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;

  /// 화면 좌우 여백.
  static const double page = 20;

  /// 태블릿에서 본문이 지나치게 넓어지지 않게 하는 최대 폭.
  static const double maxContentWidth = 640;

  static const double radius = 20;
  static const double radiusSmall = 14;
}

abstract final class AppTheme {
  static const fontFamily = 'Pretendard';

  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  /// 밤하늘 카드 안쪽에 적용하는 테마([AppColors.night]).
  static final ThemeData night = _build(AppColors.night, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.brand,
      onPrimary: c.onBrand,
      primaryContainer: c.brandSoft,
      onPrimaryContainer: c.onBrandSoft,
      secondary: c.brand,
      onSecondary: c.onBrand,
      secondaryContainer: c.brandSoft,
      onSecondaryContainer: c.onBrandSoft,
      tertiary: c.success,
      onTertiary: c.onBrand,
      error: c.danger,
      onError: c.onBrand,
      errorContainer: c.dangerSoft,
      onErrorContainer: c.danger,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceMuted,
      surfaceContainerHighest: c.surfaceMuted,
      outline: c.outline,
      outlineVariant: c.outline,
      surfaceTint: const Color(0x00000000),
    );

    final text = _textTheme(c);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: c.background,
      extensions: [c],
      splashFactory: InkRipple.splashFactory,
      splashColor: c.textPrimary.withValues(alpha: 0.05),
      highlightColor: c.textPrimary.withValues(alpha: 0.04),
      dividerTheme: DividerThemeData(color: c.outline, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpace.radius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 54),
          shape: shape,
          elevation: 0,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 54),
          shape: shape,
          backgroundColor: c.surface,
          side: BorderSide(color: c.outline),
          foregroundColor: c.textPrimary,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.brand, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        height: 64,
        // 선택 표시는 색과 굵기로만 한다(알약 모양 배경 없음).
        indicatorColor: const Color(0x00000000),
        overlayColor: const WidgetStatePropertyAll(Color(0x00000000)),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall!.copyWith(
            color: states.contains(WidgetState.selected)
                ? c.textPrimary
                : c.textTertiary,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 25,
            color: states.contains(WidgetState.selected)
                ? c.textPrimary
                : c.textTertiary,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.textPrimary,
        contentTextStyle: text.bodyMedium!.copyWith(color: c.background),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.brand,
        linearTrackColor: c.surfaceMuted,
        circularTrackColor: c.surfaceMuted,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textSecondary,
        titleTextStyle: text.bodyLarge,
        subtitleTextStyle: text.bodySmall,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          textStyle: text.labelMedium,
          side: BorderSide(color: c.outline),
          selectedBackgroundColor: c.brandSoft,
          selectedForegroundColor: c.onBrandSoft,
          foregroundColor: c.textSecondary,
        ),
      ),
    );
  }

  static TextTheme _textTheme(AppColors c) {
    TextStyle style(
      double size,
      FontWeight weight, {
      double height = 1.4,
      double spacing = -0.2,
      Color? color,
    }) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: spacing,
      color: color ?? c.textPrimary,
    );

    return TextTheme(
      displaySmall: style(36, FontWeight.w700, height: 1.15, spacing: -0.9),
      headlineMedium: style(28, FontWeight.w700, height: 1.25, spacing: -0.6),
      headlineSmall: style(24, FontWeight.w700, height: 1.3, spacing: -0.5),
      titleLarge: style(20, FontWeight.w700, height: 1.35, spacing: -0.4),
      titleMedium: style(17, FontWeight.w600, height: 1.4, spacing: -0.3),
      titleSmall: style(15, FontWeight.w600, spacing: -0.2),
      bodyLarge: style(16, FontWeight.w400, height: 1.6, spacing: -0.1),
      bodyMedium: style(15, FontWeight.w400, height: 1.55, spacing: -0.1),
      bodySmall: style(
        13.5,
        FontWeight.w400,
        height: 1.5,
        spacing: 0,
        color: c.textSecondary,
      ),
      labelLarge: style(16, FontWeight.w600, height: 1.2),
      labelMedium: style(14, FontWeight.w500, height: 1.2, spacing: 0),
      labelSmall: style(
        12.5,
        FontWeight.w500,
        height: 1.2,
        spacing: 0,
        color: c.textSecondary,
      ),
    );
  }
}
