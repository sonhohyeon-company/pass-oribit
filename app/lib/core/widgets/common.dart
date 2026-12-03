import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'prose.dart';

/// 본문을 화면 가운데에 두고 태블릿에서 너무 넓어지지 않게 한다.
///
/// 높이는 내용만큼만 차지한다(하단 바·바텀시트 안에서 화면 전체로 늘어나지 않도록).
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpace.maxContentWidth),
        child: Padding(
          padding:
              padding ?? const EdgeInsets.symmetric(horizontal: AppSpace.page),
          child: child,
        ),
      ),
    );
  }
}

/// 탭 화면 공통 스크롤 뼈대: 큰 제목 + 세로로 쌓이는 섹션들.
class TabScaffold extends StatelessWidget {
  const TabScaffold({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
    this.titleWidget,
  });

  final String title;
  final Widget? titleWidget;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(top: AppSpace.xl, bottom: 40),
        children: [
          PageBody(
            child: Row(
              children: [
                Expanded(
                  child:
                      titleWidget ??
                      Text(title, style: context.text.headlineSmall),
                ),
                if (trailing != null)
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: trailing!,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          for (final child in children) PageBody(child: child),
        ],
      ),
    );
  }
}

/// 테두리 없는 카드. 바탕과의 명도 차이로 구분하고, [borderColor] 를 줄 때만 테두리를 그린다.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.xl),
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(AppSpace.radius);
    return Material(
      color: color ?? c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor!, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// 섹션 제목.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.xxl, bottom: AppSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.text.titleMedium!.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: context.text.bodySmall),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

enum PillTone { neutral, brand, success, danger, warning }

/// 작은 상태 표시 라벨.
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.tone = PillTone.neutral, this.icon});

  final String label;
  final PillTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      PillTone.neutral => (c.surfaceMuted, c.textSecondary),
      PillTone.brand => (c.brandSoft, c.onBrandSoft),
      PillTone.success => (c.successSoft, c.success),
      PillTone.danger => (c.dangerSoft, c.danger),
      PillTone.warning => (c.warningSoft, c.warning),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: context.text.labelSmall!.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// 안내·주의 문구 상자.
class NoticeBox extends StatelessWidget {
  const NoticeBox({
    super.key,
    required this.message,
    this.tone = PillTone.neutral,
    this.icon = Icons.info_outline_rounded,
  });

  final String message;
  final PillTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      PillTone.neutral => (c.surfaceMuted, c.textSecondary),
      PillTone.brand => (c.brandSoft, c.onBrandSoft),
      PillTone.success => (c.successSoft, c.success),
      PillTone.danger => (c.dangerSoft, c.danger),
      PillTone.warning => (c.warningSoft, c.warning),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: AppSpace.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: fg),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Prose(
              message,
              style: context.text.bodySmall!.copyWith(color: fg, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

/// 원형 진행률.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 96,
    this.strokeWidth = 9,
    this.color,
    this.child,
  });

  /// 0~1.
  final double progress;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: progress.clamp(0, 1).toDouble()),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(
            value,
            color ?? c.brand,
            c.surfaceMuted,
            strokeWidth,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress, this.color, this.track, this.strokeWidth);

  final double progress;
  final Color color;
  final Color track;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, base..color = track);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        base..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// 가로 막대 미터(0~1).
class Meter extends StatelessWidget {
  const Meter({super.key, required this.value, this.color, this.height = 8});

  /// null 이면 빈 막대.
  final double? value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: c.surfaceMuted),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (value ?? 0).clamp(0, 1).toDouble(),
              child: ColoredBox(color: color ?? c.brand),
            ),
          ],
        ),
      ),
    );
  }
}

/// 막대그래프의 한 칸.
class BarDatum {
  const BarDatum({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final num value;
  final bool highlight;
}

/// 간결한 세로 막대그래프. 값이 모두 0이어도 자리(트랙)는 보여 준다.
class MiniBarChart extends StatelessWidget {
  const MiniBarChart({
    super.key,
    required this.data,
    this.height = 96,
    this.showValues = true,
  });

  final List<BarDatum> data;
  final double height;
  final bool showValues;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final maxValue = data.fold<num>(0, (m, d) => math.max(m, d.value));
    return Semantics(
      label: '막대그래프. ${data.map((d) => '${d.label} ${d.value}').join(', ')}',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final d in data)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showValues)
                        Text(
                          d.value == 0 ? '' : '${d.value}',
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          softWrap: false,
                          style: context.text.labelSmall!.copyWith(
                            fontSize: 11,
                            color: d.highlight ? c.brand : c.textTertiary,
                          ),
                        ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: height,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: maxValue == 0
                                ? 0.04
                                : math.max(0.04, d.value / maxValue),
                            child: Container(
                              decoration: BoxDecoration(
                                color: d.value == 0
                                    ? c.surfaceMuted
                                    : (d.highlight
                                          ? c.brand
                                          : c.brand.withValues(alpha: 0.28)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        d.label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.clip,
                        style: context.text.labelSmall!.copyWith(
                          fontSize: 11,
                          color: d.highlight ? c.textPrimary : c.textTertiary,
                          fontWeight: d.highlight
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 숫자 + 라벨 타일.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.hint,
  });

  final String label;
  final String value;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.text.labelSmall),
        const SizedBox(height: 6),
        Text(
          value,
          style: context.text.titleLarge!.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (hint != null) ...[
          const SizedBox(height: 2),
          Text(hint!, style: context.text.labelSmall),
        ],
      ],
    );
  }
}

/// 데이터가 없을 때의 안내.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 36,
        horizontal: AppSpace.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: c.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: c.textTertiary, size: 26),
          ),
          const SizedBox(height: AppSpace.lg),
          Text(
            title,
            style: context.text.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Prose(
              message!,
              style: context.text.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[const SizedBox(height: AppSpace.lg), action!],
        ],
      ),
    );
  }
}

/// 오류 안내 + 다시 시도.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.error_outline_rounded,
      title: '문제가 생겼어요',
      message: message,
      action: onRetry == null
          ? null
          : OutlinedButton(onPressed: onRetry, child: const Text('다시 시도')),
    );
  }
}

/// [AsyncValue] 를 로딩·오류·데이터 상태로 그린다.
///
/// 데이터가 이미 있으면 새로 고치는 동안에도 이전 화면을 유지해 깜빡임을 없앤다.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.loadingHeight = 120,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final double loadingHeight;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      data: builder,
      error: (error, _) =>
          ErrorState(message: '데이터를 불러오지 못했어요.\n$error', onRetry: onRetry),
      loading: () => SizedBox(
        height: loadingHeight,
        child: const Center(
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      ),
    );
  }
}

/// 선택형 카드(라디오·체크 공용).
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.multi = false,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// true 면 체크박스, false 면 라디오 모양.
  final bool multi;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = enabled ? c.textPrimary : c.textTertiary;
    return Semantics(
      selected: selected,
      button: true,
      enabled: enabled,
      child: AppCard(
        onTap: enabled ? onTap : null,
        color: selected ? c.brandSoft : c.surface,
        borderColor: selected ? c.brand : c.surface,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.lg,
        ),
        child: Row(
          children: [
            Icon(
              multi
                  ? (selected
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded)
                  : (selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded),
              color: selected ? c.brand : c.textTertiary,
              size: 22,
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.text.titleMedium!.copyWith(color: fg),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Prose(subtitle!, style: context.text.bodySmall),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
