import 'dart:math' as math;
import 'package:flutter/material.dart';

// ============================================
// DNA Helix Background Painter
// ============================================
class DNAHelixPainter extends CustomPainter {
  final double animValue;
  DNAHelixPainter(this.animValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = const Color(0xFF00E5A0).withOpacity(0.12)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    final paint2 = Paint()
      ..color = const Color(0xFF7B61FF).withOpacity(0.10)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    final nodePaint = Paint()
      ..color = const Color(0xFF00E5A0).withOpacity(0.25)
      ..style = PaintingStyle.fill;

    for (double y = -40; y < size.height + 40; y += 8) {
      final phase = (y * 0.015) + (animValue * math.pi * 2);
      final x1 = size.width * 0.5 + math.sin(phase) * 60;
      final x2 = size.width * 0.5 - math.sin(phase) * 60;

      canvas.drawCircle(Offset(x1, y), 1.2, paint1);
      canvas.drawCircle(Offset(x2, y), 1.2, paint2);

      if (y.toInt() % 40 == 0) {
        canvas.drawLine(Offset(x1, y), Offset(x2, y),
            Paint()
              ..color = const Color(0xFF00B4D8).withOpacity(0.06)
              ..strokeWidth = 0.8);
        canvas.drawCircle(
            Offset(x1, y), 3, nodePaint..color = const Color(0xFF00E5A0).withOpacity(0.15));
        canvas.drawCircle(
            Offset(x2, y), 3, nodePaint..color = const Color(0xFF7B61FF).withOpacity(0.15));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ============================================
// Pulse Ring Painter (for loading/splash)
// ============================================
class PulseRingPainter extends CustomPainter {
  final double animValue;
  PulseRingPainter(this.animValue);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (int i = 0; i < 4; i++) {
      final progress = (animValue + i * 0.25) % 1.0;
      final radius = 30 + progress * 120;
      final opacity = (1.0 - progress).clamp(0.0, 0.3);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = const Color(0xFF00E5A0).withOpacity(opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ============================================
// Neural Network Grid Painter
// ============================================
class NeuralNetPainter extends CustomPainter {
  final double animValue;
  NeuralNetPainter(this.animValue);

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final nodes = <Offset>[];

    for (int i = 0; i < 30; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final wobbleX = math.sin(animValue * math.pi * 2 + i * 0.5) * 4;
      final wobbleY = math.cos(animValue * math.pi * 2 + i * 0.7) * 4;
      nodes.add(Offset(x + wobbleX, y + wobbleY));
    }

    // Draw connections
    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        final dist = (nodes[i] - nodes[j]).distance;
        if (dist < 150) {
          final opacity = ((1.0 - dist / 150) * 0.08).clamp(0.0, 0.08);
          canvas.drawLine(
            nodes[i],
            nodes[j],
            Paint()
              ..color = const Color(0xFF00B4D8).withOpacity(opacity)
              ..strokeWidth = 0.6,
          );
        }
      }
    }

    // Draw nodes
    for (var node in nodes) {
      canvas.drawCircle(
        node,
        2.5,
        Paint()..color = const Color(0xFF00E5A0).withOpacity(0.15),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ============================================
// Molecular Grid Painter
// ============================================
class MolecularGridPainter extends CustomPainter {
  final double animValue;
  MolecularGridPainter(this.animValue);

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 50.0;
    final drift = animValue * spacing;

    for (double x = -spacing; x < size.width + spacing; x += spacing) {
      for (double y = -spacing; y < size.height + spacing; y += spacing) {
        final px = x + (y.toInt() % 2 == 0 ? drift % spacing : -drift % spacing);
        final py = y;
        final phase = math.sin(animValue * math.pi * 2 + px * 0.01 + py * 0.01);
        final r = 1.5 + phase * 0.8;

        canvas.drawCircle(
          Offset(px, py),
          r,
          Paint()..color = const Color(0xFF7B61FF).withOpacity(0.08 + phase.abs() * 0.06),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ============================================
// ECG Waveform Painter
// ============================================
class ECGWaveformPainter extends CustomPainter {
  final double animValue;
  ECGWaveformPainter(this.animValue);

  @override
  void paint(Canvas canvas, Size size) {
    for (int wave = 0; wave < 3; wave++) {
      final path = Path();
      final yCenter = size.height * (0.3 + wave * 0.2);
      final color = wave == 0
          ? const Color(0xFF00E5A0)
          : wave == 1
              ? const Color(0xFF00B4D8)
              : const Color(0xFF7B61FF);

      path.moveTo(0, yCenter);

      for (double x = 0; x <= size.width; x += 2) {
        final normalizedX = x / size.width;
        final phase = (normalizedX * 6 * math.pi) - (animValue * math.pi * 4) + wave * 1.2;

        double y = yCenter;
        // QRS complex-like spike
        final spikePhase = (phase % (2 * math.pi)) / (2 * math.pi);
        if (spikePhase > 0.4 && spikePhase < 0.45) {
          y = yCenter - 25 * (1 - ((spikePhase - 0.4) / 0.025 - 1).abs());
        } else if (spikePhase > 0.45 && spikePhase < 0.5) {
          y = yCenter + 10 * (1 - ((spikePhase - 0.45) / 0.025 - 1).abs());
        } else {
          y = yCenter + math.sin(phase * 3) * 2;
        }

        path.lineTo(x, y);
      }

      canvas.drawPath(
        path,
        Paint()
          ..color = color.withOpacity(0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ============================================
// Floating Particles Painter
// ============================================
class FloatingParticlesPainter extends CustomPainter {
  final double animValue;
  FloatingParticlesPainter(this.animValue);

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(99);
    for (int i = 0; i < 50; i++) {
      final baseX = rng.nextDouble() * size.width;
      final baseY = rng.nextDouble() * size.height;
      final speed = 0.3 + rng.nextDouble() * 0.7;
      final radius = 1.0 + rng.nextDouble() * 2.5;

      final x = baseX + math.sin(animValue * math.pi * 2 * speed + i) * 20;
      final y = (baseY - animValue * size.height * speed * 0.3) % size.height;

      final opacity = (0.05 + math.sin(animValue * math.pi * 2 + i) * 0.05).clamp(0.02, 0.15);

      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = const Color(0xFF00E5A0).withOpacity(opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
