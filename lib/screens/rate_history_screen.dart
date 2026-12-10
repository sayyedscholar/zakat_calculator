import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/rate_point.dart';
import '../providers/app_provider.dart';
import '../services/localization_service.dart';
import '../utils/formatting.dart';

class RateHistoryScreen extends StatefulWidget {
  const RateHistoryScreen({super.key});

  @override
  State<RateHistoryScreen> createState() => _RateHistoryScreenState();
}

class _RateHistoryScreenState extends State<RateHistoryScreen> {
  bool _showGold = true;

  @override
  Widget build(BuildContext context) {
    final history = Provider.of<AppProvider>(context).rateHistory;
    final points = history.length > 30
        ? history.sublist(history.length - 30)
        : history;

    return Scaffold(
      appBar: AppBar(
        title: Text('rate_history'.tr(context)),
        backgroundColor: Colors.teal,
      ),
      body: history.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.show_chart,
                        size: 64, color: Theme.of(context).disabledColor),
                    const SizedBox(height: 16),
                    Text('no_history'.tr(context),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () =>
                          Provider.of<AppProvider>(context, listen: false)
                              .updateMetalRates(),
                      icon: const Icon(Icons.refresh),
                      label: Text('update_rates'.tr(context)),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                        value: true, label: Text('gold'.tr(context))),
                    ButtonSegment(
                        value: false, label: Text('silver'.tr(context))),
                  ],
                  selected: {_showGold},
                  onSelectionChanged: (value) =>
                      setState(() => _showGold = value.first),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _showGold
                              ? '24K ${'gold'.tr(context)}'
                              : '999 ${'silver'.tr(context)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${points.length} ${'recent_rates'.tr(context)}',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 200,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _RateChartPainter(
                              points: points,
                              showGold: _showGold,
                              lineColor:
                                  _showGold ? Colors.amber[700]! : Colors.blueGrey,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${'min'.tr(context)}: ${_format(points, true)}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            Text(
                              '${'max'.tr(context)}: ${_format(points, false)}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('recent_rates'.tr(context),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                ...points.reversed.take(10).map((point) {
                  final value = _showGold ? point.gold : point.silver;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      dense: true,
                      leading: Icon(
                        _showGold ? Icons.star : Icons.circle,
                        color: _showGold ? Colors.amber : Colors.blueGrey,
                        size: 20,
                      ),
                      title: Text(formatShortDate(point.date)),
                      trailing: Text(
                        formatCurrency(context, value),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }

  String _format(List<RatePoint> points, bool minimum) {
    final values =
        points.map((p) => _showGold ? p.gold : p.silver).toList();
    values.sort();
    final value = minimum ? values.first : values.last;
    return formatCurrency(context, value);
  }
}

class _RateChartPainter extends CustomPainter {
  final List<RatePoint> points;
  final bool showGold;
  final Color lineColor;

  _RateChartPainter({
    required this.points,
    required this.showGold,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final values =
        points.map((p) => showGold ? p.gold : p.silver).toList();
    var min = values.reduce((a, b) => a < b ? a : b);
    var max = values.reduce((a, b) => a > b ? a : b);
    if (max == min) {
      max += 1;
      min -= 1;
    }

    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.2)
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final path = Path();
    final fillPath = Path();
    final stepX = points.length > 1 ? size.width / (points.length - 1) : 0.0;

    for (var i = 0; i < points.length; i++) {
      final normalized = (values[i] - min) / (max - min);
      final x = stepX * i;
      final y = size.height - normalized * (size.height - 12) - 6;
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [lineColor.withValues(alpha: 0.28), lineColor.withValues(alpha: 0.02)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fill);

    final line = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, line);

    final dot = Paint()..color = lineColor;
    for (var i = 0; i < points.length; i++) {
      final normalized = (values[i] - min) / (max - min);
      final x = stepX * i;
      final y = size.height - normalized * (size.height - 12) - 6;
      canvas.drawCircle(Offset(x, y), points.length > 20 ? 1.6 : 2.6, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _RateChartPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.showGold != showGold ||
      oldDelegate.lineColor != lineColor;
}
