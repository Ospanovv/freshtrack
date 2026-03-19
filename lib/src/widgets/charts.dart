import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../theme/app_theme.dart';

class ForecastLineChart extends StatelessWidget {
  const ForecastLineChart({super.key, required this.points, this.height = 210});

  final List<ForecastPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return const SizedBox(height: 180);
    }

    return Column(
      children: <Widget>[
        SizedBox(
          height: height,
          child: CustomPaint(
            painter: _ForecastChartPainter(points),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: points
              .map(
                (ForecastPoint point) => Text(
                  _dayLabel(point.date),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppPalette.neutral500,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  String _dayLabel(DateTime date) {
    const List<String> days = <String>[
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    return days[date.weekday - 1];
  }
}

class _ForecastChartPainter extends CustomPainter {
  _ForecastChartPainter(this.points);

  final List<ForecastPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint gridPaint = Paint()
      ..color = const Color(0xFFE6ECE9)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final double y = (size.height / 4) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final double minValue = points
        .map((ForecastPoint p) => p.demand)
        .reduce(math.min);
    final double maxValue = points
        .map((ForecastPoint p) => p.demand)
        .reduce(math.max);
    final double range = math.max(1, maxValue - minValue);
    final double xStep = size.width / (points.length - 1);

    final Path linePath = Path();
    final Path fillPath = Path();

    for (int i = 0; i < points.length; i++) {
      final double normalized = (points[i].demand - minValue) / range;
      final double x = xStep * i;
      final double y = size.height - (normalized * (size.height - 18)) - 9;

      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }

      canvas.drawCircle(Offset(x, y), 3.6, Paint()..color = AppPalette.primary);
      canvas.drawCircle(
        Offset(x, y),
        7,
        Paint()..color = AppPalette.primary.withValues(alpha: 0.16),
      );
    }

    fillPath
      ..lineTo(size.width, size.height)
      ..close();

    final Paint fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color(0x77219A65), Color(0x10219A65)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final Paint linePaint = Paint()
      ..color = AppPalette.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SparklineChart extends StatelessWidget {
  const SparklineChart({
    super.key,
    required this.values,
    this.color = AppPalette.infoBlue,
    this.height = 48,
  });

  final List<double> values;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) {
      return SizedBox(height: height);
    }

    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: _SparklinePainter(values: values, color: color),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double minValue = values.reduce(math.min);
    final double maxValue = values.reduce(math.max);
    final double range = math.max(1, maxValue - minValue);
    final double xStep = size.width / (values.length - 1);

    final Path path = Path();
    for (int i = 0; i < values.length; i++) {
      final double normalized = (values[i] - minValue) / range;
      final double x = i * xStep;
      final double y = size.height - ((size.height - 4) * normalized) - 2;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.color != color;
  }
}

class ProductDemandBarChart extends StatelessWidget {
  const ProductDemandBarChart({super.key, required this.recommendations});

  final List<ForecastRecommendation> recommendations;

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) {
      return const SizedBox(height: 180);
    }

    final double maxDemand = recommendations
        .map((ForecastRecommendation item) => item.expectedDemand)
        .reduce(math.max);

    return SizedBox(
      height: 220,
      child: Column(
        children: recommendations
            .map(
              (ForecastRecommendation item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 90,
                      child: Text(
                        item.item,
                        style: Theme.of(context).textTheme.labelSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      child: Stack(
                        children: <Widget>[
                          Container(
                            height: 18,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE9EFEC),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: item.expectedDemand / maxDemand,
                            child: Container(
                              height: 18,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: <Color>[
                                    Color(0xFF2EA76F),
                                    Color(0xFF1C7B54),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      item.expectedDemand.toStringAsFixed(0),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class SalesWasteComparisonChart extends StatelessWidget {
  const SalesWasteComparisonChart({super.key, required this.points});

  final List<SalesWastePoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const SizedBox(height: 160);
    }

    return SizedBox(
      height: 220,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: points
            .map(
              (SalesWastePoint point) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      _DualBar(sales: point.sales, waste: point.waste),
                      const SizedBox(height: 8),
                      Text(
                        point.day,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _DualBar extends StatelessWidget {
  const _DualBar({required this.sales, required this.waste});

  final double sales;
  final double waste;

  @override
  Widget build(BuildContext context) {
    const double maxHeight = 150;
    final double salesHeight = (sales / 800) * maxHeight;
    final double wasteHeight = (waste / 100) * maxHeight;

    return SizedBox(
      height: maxHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Container(
            width: 11,
            height: salesHeight,
            decoration: BoxDecoration(
              color: AppPalette.primary,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 5),
          Container(
            width: 11,
            height: wasteHeight,
            decoration: BoxDecoration(
              color: AppPalette.accentOrange,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
    );
  }
}
