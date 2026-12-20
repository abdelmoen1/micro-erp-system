import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../l10n/app_localizations.dart';

/// How «حسيب» looks right now (the web sheet's four states).
enum HaseebMood { idle, bored, thinking, talking }

/// «حسيب», the assistant's character: the shop's notebook itself. A navy cover with his face on the
/// ivory label, a turquoise spine on the right (Arabic binding) with two stitches, a copper clasp,
/// and on the cover the double rule drawn under a final total; he floats over that rule too.
/// Flat colours, no gradients. Drawn on a 200×220 grid (the same drawing as the web component).
///
/// idle: calm smile, a blink every 4 s, a light float. bored: half-closed lids, looks aside, hand
/// under the label, slow sighs. thinking: eyes up, the clasp pulses. talking: smiling eyes, a
/// talking mouth, a wave. A change of mood moves the parts over half a second; with animations
/// turned off on the phone he just changes pose, without any loop.
class HaseebMascot extends StatefulWidget {
  const HaseebMascot({super.key, required this.mood, this.size = 120});

  final HaseebMood mood;

  /// Width; the height is 1.1 times it.
  final double size;

  @override
  State<HaseebMascot> createState() => _HaseebMascotState();
}

class _HaseebMascotState extends State<HaseebMascot> with TickerProviderStateMixin {
  late final AnimationController _morph = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
    value: 1,
  );
  late final Ticker _ticker = createTicker((elapsed) => _clock.value = elapsed.inMicroseconds / 1e6);
  final _clock = ValueNotifier<double>(0);
  late _Pose _from = _Pose.of(widget.mood);
  late _Pose _to = _from;
  bool _still = false;

  _Pose get _pose => _from.lerp(_to, Curves.easeOutQuint.transform(_morph.value));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_still) {
      _ticker.stop();
      _clock.value = 0;
      _morph.value = 1;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(HaseebMascot old) {
    super.didUpdateWidget(old);
    if (old.mood == widget.mood) return;
    _from = _pose;
    _to = _Pose.of(widget.mood);
    if (_still) {
      _morph.value = 1;
    } else {
      _morph.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _morph.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Semantics(
      image: true,
      label: switch (widget.mood) {
        HaseebMood.idle => t.haseebIdle,
        HaseebMood.bored => t.haseebBored,
        HaseebMood.thinking => t.haseebThinking,
        HaseebMood.talking => t.haseebTalking,
      },
      child: CustomPaint(
        size: Size(widget.size, widget.size * 1.1),
        painter: _HaseebPainter(this),
      ),
    );
  }
}

/// Where each moving part sits; a mood is a pose, and a change of mood moves between two poses.
/// The four weights say how much of each mood's own loop plays (so a loop fades in, never jumps).
class _Pose {
  const _Pose({
    this.lid = 0,
    this.gazeX = 0,
    this.gazeY = 0,
    this.head = 0,
    this.handX = 0,
    this.handY = 0,
    this.smile = 0,
    this.flat = 0,
    this.flatX = 0,
    this.flatY = 0,
    this.idle = 0,
    this.bored = 0,
    this.thinking = 0,
    this.talking = 0,
  });

  final double lid, gazeX, gazeY, head, handX, handY, smile, flat, flatX, flatY;
  final double idle, bored, thinking, talking;

  static _Pose of(HaseebMood mood) => switch (mood) {
    HaseebMood.idle => const _Pose(smile: 1, idle: 1),
    HaseebMood.bored => const _Pose(
      lid: 1,
      gazeX: 6,
      gazeY: 2,
      head: 5,
      handX: -36,
      handY: -32,
      flat: 1,
      flatX: 5,
      flatY: 1,
      bored: 1,
    ),
    HaseebMood.thinking => const _Pose(gazeX: 4, gazeY: -7, head: -4, flat: 1, flatX: 5, thinking: 1),
    HaseebMood.talking => const _Pose(talking: 1),
  };

  _Pose lerp(_Pose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return _Pose(
      lid: l(lid, b.lid),
      gazeX: l(gazeX, b.gazeX),
      gazeY: l(gazeY, b.gazeY),
      head: l(head, b.head),
      handX: l(handX, b.handX),
      handY: l(handY, b.handY),
      smile: l(smile, b.smile),
      flat: l(flat, b.flat),
      flatX: l(flatX, b.flatX),
      flatY: l(flatY, b.flatY),
      idle: l(idle, b.idle),
      bored: l(bored, b.bored),
      thinking: l(thinking, b.thinking),
      talking: l(talking, b.talking),
    );
  }
}

class _HaseebPainter extends CustomPainter {
  _HaseebPainter(this.state) : super(repaint: Listenable.merge([state._morph, state._clock]));

  final _HaseebMascotState state;

  static const navy = Color(0xFF0F172A);
  static const teal = Color(0xFF0D9488);
  static const copper = Color(0xFFB45309);
  static const ivory = Color(0xFFFAFAF7);

  /// 0 → 1 → 0 over one period, eased like CSS ease-in-out.
  static double _wave(double t, double period) => 0.5 - 0.5 * math.cos(2 * math.pi * t / period);

  static Paint _fill(Color c, [double a = 1]) => Paint()..color = c.withValues(alpha: a.clamp(0, 1));

  static Paint _stroke(Color c, double w, [double a = 1]) => Paint()
    ..color = c.withValues(alpha: a.clamp(0, 1))
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round;

  static void _rrect(Canvas c, double x, double y, double w, double h, double r, Paint p) =>
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)), p);

  @override
  void paint(Canvas canvas, Size size) {
    final pose = state._pose;
    final t = state._clock.value;
    canvas.save();
    canvas.scale(size.width / 200);

    // Loops, each weighted by how much of its mood is on.
    final float = -4 * _wave(t, 3.6) * pose.idle;
    final sighPhase = (t % 6) / 6;
    final sigh = sighPhase < 0.6
        ? 0.0
        : sighPhase < 0.75
        ? 3 * Curves.easeInOut.transform((sighPhase - 0.6) / 0.15)
        : 3 * (1 - Curves.easeInOut.transform((sighPhase - 0.75) / 0.25));
    final bob = -3 * _wave(t, 1.8) * pose.talking;
    final blinkPhase = (t % 4) / 4;
    final blink = blinkPhase < 0.93
        ? 1.0
        : blinkPhase < 0.955
        ? 1 - 0.9 * (blinkPhase - 0.93) / 0.025
        : 0.1 + 0.9 * (blinkPhase - 0.955) / 0.045;
    final eyeScale = 1 - (1 - blink) * pose.idle;
    final pulse = _wave(t, 1.2) * pose.thinking;
    final talk = 1 - 0.5 * _wave(t, 0.9);
    final wave = _wave(t, 1.8);

    // The double rule he floats over; it narrows as he rises.
    canvas.save();
    canvas.translate(100, 198);
    canvas.scale(1 - 0.08 * _wave(t, 3.6) * pose.idle, 1);
    canvas.translate(-100, -198);
    _rrect(canvas, 62, 198, 76, 6, 3, _fill(navy));
    _rrect(canvas, 78, 209, 44, 2.5, 1.25, _fill(navy));
    canvas.restore();

    canvas.save();
    canvas.translate(0, float + sigh * pose.bored + bob);

    _rrect(canvas, 68, 168, 18, 18, 8, _fill(navy));
    _rrect(canvas, 104, 168, 18, 18, 8, _fill(navy));

    // The notebook, tilting from the bottom middle.
    canvas.save();
    canvas.translate(100, 174);
    canvas.rotate(pose.head * math.pi / 180);
    canvas.translate(-100, -174);
    _rrect(canvas, 52, 38, 104, 136, 16, _fill(teal));
    _rrect(canvas, 147, 52, 4, 12, 2, _fill(ivory));
    _rrect(canvas, 147, 148, 4, 12, 2, _fill(ivory));
    _rrect(canvas, 44, 38, 98, 136, 16, _fill(navy));
    _rrect(canvas, 58, 54, 70, 62, 14, _fill(ivory));
    _face(canvas, pose, eyeScale, talk);
    _rrect(canvas, 66, 132, 54, 5, 2.5, _fill(ivory));
    _rrect(canvas, 78, 143, 30, 2.5, 1.25, _fill(ivory));

    // The copper clasp.
    canvas.save();
    canvas.translate(149, 106);
    canvas.scale(1 + 0.25 * pulse);
    canvas.drawCircle(Offset.zero, 7.5, _fill(copper, 1 - 0.3 * pulse));
    canvas.drawCircle(Offset.zero, 3.6, _stroke(ivory, 1.6, 1 - 0.3 * pulse));
    canvas.restore();
    canvas.restore();

    // Hands: one waves while he talks, the other goes under the label when he is bored.
    final handEdge = _stroke(ivory, 3);
    final start = const Offset(36, 150) + Offset(-4 + 3 * wave, -30 - 6 * wave) * pose.talking;
    final end = Offset(164 + pose.handX, 150 + pose.handY);
    for (final hand in [start, end]) {
      canvas.drawCircle(hand, 9, _fill(navy));
      canvas.drawCircle(hand, 9, handEdge);
    }

    canvas.restore();
    canvas.restore();
  }

  /// Eyes, lids and mouth, drawn around the label's middle (93, 80) at 0.85.
  void _face(Canvas canvas, _Pose pose, double eyeScale, double talk) {
    canvas.save();
    canvas.translate(93, 80);
    canvas.scale(0.85);

    canvas.save();
    canvas.translate(pose.gazeX, pose.gazeY);
    for (final dx in const [-18.0, 18.0]) {
      canvas.save();
      canvas.translate(dx, 0);
      canvas.save();
      canvas.scale(1, eyeScale);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 14, height: 19), _fill(teal, 1 - pose.talking));
      canvas.restore();
      canvas.drawPath(
        Path()
          ..moveTo(-8, 2)
          ..quadraticBezierTo(0, -8, 8, 2),
        _stroke(teal, 5, pose.talking),
      );
      if (pose.lid > 0) {
        canvas.translate(0, -6 * (1 - pose.lid));
        canvas.drawRect(const Rect.fromLTWH(-11, -14, 22, 13), _fill(ivory, pose.lid));
        canvas.drawLine(const Offset(-9.5, -1), const Offset(9.5, -1), _stroke(navy, 3, pose.lid));
      }
      canvas.restore();
    }
    canvas.restore();

    canvas.drawPath(
      Path()
        ..moveTo(-12, 19)
        ..quadraticBezierTo(0, 29, 12, 19),
      _stroke(navy, 4, pose.smile),
    );
    canvas.drawLine(
      Offset(-7 + pose.flatX, 23 + pose.flatY),
      Offset(7 + pose.flatX, 23 + pose.flatY),
      _stroke(navy, 4, pose.flat),
    );
    if (pose.talking > 0) {
      canvas.save();
      canvas.translate(0, 17);
      canvas.scale(1, talk);
      canvas.translate(0, -17);
      canvas.drawPath(
        Path()
          ..moveTo(-11, 17)
          ..lineTo(11, 17)
          ..quadraticBezierTo(10, 31, 0, 31)
          ..quadraticBezierTo(-10, 31, -11, 17)
          ..close(),
        _fill(navy, pose.talking),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HaseebPainter old) => old.state != state;
}
