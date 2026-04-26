import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() => runApp(const PrismApp());

class PrismApp extends StatelessWidget {
  const PrismApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Prism Split',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.light(useMaterial3: true),
        home: const GamePage(),
      );
}

const _colors = [
  Color(0xFFE53935),
  Color(0xFFFB8C00),
  Color(0xFFFDD835),
  Color(0xFF43A047),
  Color(0xFF1E88E5),
];

class GamePage extends StatefulWidget {
  const GamePage({super.key});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final _sfx = AudioPlayer();
  final _rng = Random();
  double _rotation = 0;
  int _targetColor = 0;
  Offset _crystal = const Offset(0, 0);
  int _score = 0;
  int _best = 0;
  Size _size = Size.zero;
  Offset _prismCenter = const Offset(0, 0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_size == Size.zero) {
      _size = MediaQuery.of(context).size;
      _newRound();
    }
  }

  void _newRound() {
    final s = _size == Size.zero ? MediaQuery.of(context).size : _size;
    _size = s;
    _prismCenter = Offset(s.width * 0.45, s.height * 0.5);
    _targetColor = _rng.nextInt(5);
    final ang = -1.0 + _rng.nextDouble() * 2.0;
    final r = s.width * 0.4;
    _crystal = _prismCenter + Offset(cos(ang) * r * 0.9, sin(ang) * r * 0.7);
    _rotation = -1.0 + _rng.nextDouble() * 2.0;
    setState(() {});
  }

  void _checkHit() {
    // angle of target color emergent ray
    final spread = 0.2;
    final base = _rotation; // central rotation determines ray bundle direction
    final colorAng = base + (_targetColor - 2) * spread;
    final dir = Offset(cos(colorAng), sin(colorAng));
    final v = _crystal - _prismCenter;
    final unit = v / v.distance;
    final dot = dir.dx * unit.dx + dir.dy * unit.dy;
    if (dot > cos(0.06)) {
      _sfx.play(AssetSource('sfx.wav'));
      _score++;
      if (_score > _best) _best = _score;
      _newRound();
    }
  }

  @override
  void dispose() {
    _sfx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          onPanUpdate: (d) {
            setState(() => _rotation += d.delta.dx * 0.005);
            _checkHit();
          },
          child: Stack(children: [
            CustomPaint(
              size: Size.infinite,
              painter: _Painter(
                rotation: _rotation,
                targetColor: _targetColor,
                crystal: _crystal,
                prismCenter: _prismCenter,
              ),
            ),
            Positioned(
              top: 30, left: 0, right: 0,
              child: Column(children: [
                Text('LEVEL ${_score+1}',
                    style: const TextStyle(color: Colors.black54)),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('hit crystal with ',
                      style: TextStyle(color: Colors.black87)),
                  Container(width: 18, height: 18,
                      decoration: BoxDecoration(
                          color: _colors[_targetColor], shape: BoxShape.circle)),
                ]),
                Text('best $_best', style: const TextStyle(color: Colors.black38)),
              ]),
            ),
            const Positioned(
              bottom: 30, left: 0, right: 0,
              child: Center(
                child: Text('drag horizontally to rotate prism',
                    style: TextStyle(color: Colors.black38)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  final double rotation;
  final int targetColor;
  final Offset crystal, prismCenter;
  _Painter({required this.rotation, required this.targetColor,
            required this.crystal, required this.prismCenter});
  @override
  void paint(Canvas c, Size s) {
    // incoming white beam from left edge
    final beamPaint = Paint()
      ..color = Colors.black.withOpacity(0.4)
      ..strokeWidth = 6;
    c.drawLine(Offset(0, prismCenter.dy), prismCenter - const Offset(60, 0), beamPaint);
    // prism (triangle)
    final prismPath = Path()
      ..moveTo(prismCenter.dx - 50, prismCenter.dy - 70)
      ..lineTo(prismCenter.dx - 50, prismCenter.dy + 70)
      ..lineTo(prismCenter.dx + 80, prismCenter.dy)
      ..close();
    c.drawPath(prismPath,
        Paint()..color = const Color(0xFFEEEEEE)..style = PaintingStyle.fill);
    c.drawPath(prismPath,
        Paint()..color = Colors.black87..style = PaintingStyle.stroke..strokeWidth = 3);
    // emerging rays
    const spread = 0.2;
    for (int i = 0; i < 5; i++) {
      final ang = rotation + (i - 2) * spread;
      final dir = Offset(cos(ang), sin(ang));
      final start = prismCenter + Offset(80, 0);
      final end = start + dir * (s.width);
      final p = Paint()
        ..color = _colors[i].withOpacity(0.9)
        ..strokeWidth = i == targetColor ? 6 : 3;
      c.drawLine(start, end, p);
    }
    // crystal target
    final cp = Paint()
      ..color = _colors[targetColor]
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    final rect = Rect.fromCircle(center: crystal, radius: 26);
    c.drawRect(rect, cp);
    c.drawCircle(crystal, 8, Paint()..color = _colors[targetColor]);
  }

  @override
  bool shouldRepaint(covariant _Painter old) => true;
}
