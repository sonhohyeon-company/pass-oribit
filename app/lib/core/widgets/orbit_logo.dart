import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 합격궤도 심벌: 기울어진 궤도 위를 도는 작은 점과 가운데의 별(목표).
class OrbitLogo extends StatelessWidget {
  const OrbitLogo({super.key, this.size = 40, this.color, this.accent});

  final double size;
  final Color? color;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _OrbitPainter(color ?? c.brand, accent ?? c.brand),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.color, this.accent);

  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = size.center(Offset.zero);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-math.pi / 6);
    final orbit = Rect.fromCenter(
      center: Offset.zero,
      width: s * 0.94,
      height: s * 0.5,
    );
    canvas.drawOval(
      orbit,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.055
        ..color = color.withValues(alpha: 0.55),
    );
    // 궤도 위의 위성.
    const angle = -math.pi / 5;
    final satellite = Offset(
      orbit.width / 2 * math.cos(angle),
      orbit.height / 2 * math.sin(angle),
    );
    canvas.drawCircle(satellite, s * 0.085, Paint()..color = accent);
    canvas.restore();

    // 가운데의 목표.
    canvas.drawCircle(center, s * 0.17, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.color != color || old.accent != accent;
}

/// 심벌 + "합격궤도" 워드마크.
class OrbitWordmark extends StatelessWidget {
  const OrbitWordmark({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OrbitLogo(size: size * 1.25),
        SizedBox(width: size * 0.35),
        Text(
          '합격궤도',
          style: context.text.titleLarge!.copyWith(
            fontSize: size,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
